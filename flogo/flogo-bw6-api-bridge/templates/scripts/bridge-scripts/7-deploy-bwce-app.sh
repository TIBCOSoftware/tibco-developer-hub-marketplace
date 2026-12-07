#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Deploys the BW6 EAR to the TIBCO Platform with tibcop: creates a BW6 build from the EAR
# (4-build-bw-app.sh), deploys it as <release> (or upgrades that app) and makes it public when it
# is the entry app of the bridge.
profile="${1:-$DEFAULT_TIBCOP_PROFILE}"
dataplane="${2:-$DEFAULT_DATAPLANE}"
BW_EAR="${3:-}"
RELEASE="${4:-}"
PORT="${5:-8089}"
SERVICE_PATH="${6:-/${RELEASE}}"
VISIBILITY="${7:-private}"
# Application profile used on the platform and JSON object with its property overrides
BW_PROFILE="${8:-default.substvar}"
APP_PROPS="${9:-}"
[[ -n "$APP_PROPS" ]] || APP_PROPS='{}'
OUTPUT_FILE="${10:-}"
start_e2e=$(date +%s)

[[ -n "$profile" && -n "$dataplane" && -n "$BW_EAR" && -n "$RELEASE" ]] ||
  die "Usage: $(basename "$0") <profile> <dataplane> <ear> <release> [port] [service-path] [public|private] [bw-profile] [app-props-json] [output-file]"
BW_EAR=$(abs_path "$BW_EAR")
[[ -z "$OUTPUT_FILE" ]] || OUTPUT_FILE=$(abs_path "$OUTPUT_FILE")
WORK_DIR="$(dirname "$BW_EAR")/platform/$(basename "$BW_EAR" .ear)/deploy"

step_banner "Deploying the BW6 app to the TIBCO Platform: $RELEASE"
settings_banner \
  "Profile" "$profile" \
  "Dataplane" "$dataplane" \
  "EAR" "$BW_EAR" \
  "Release" "$RELEASE" \
  "Port" "$PORT" \
  "Visibility" "$VISIBILITY$( [[ $VISIBILITY == public ]] && echo " ($SERVICE_PATH)" )" \
  "BW profile" "$BW_PROFILE" \
  "App properties" "$APP_PROPS" \
  "BWCE version" "$BWCE_VERSION ($BWCE_BASE_IMAGE_TAG)" \
  "Work dir" "$WORK_DIR"

case "$VISIBILITY" in
  public|private) ;;
  *) die "Invalid visibility: $VISIBILITY (expected public or private)" ;;
esac
require_positive_int "Port" "$PORT"
# On the TIBCO Platform the REST endpoint of a BW6 HTTP connector on port 8090 does not come up.
[[ "$PORT" != 8090 ]] || die "Port 8090 does not work for the BW6 HTTP connector on the TIBCO Platform; use another port"
[[ -f "$BW_EAR" ]] || die "EAR not found: $BW_EAR (build it first)"
require_platform_tools
jq -e 'type == "object"' >/dev/null 2>&1 <<<"$APP_PROPS" || die "App properties must be a JSON object: $APP_PROPS"
tibcop refresh-token --profile "$profile" >/dev/null
tp_ensure_bwce_version "$profile" "$dataplane" "$BWCE_VERSION" "$BWCE_BASE_IMAGE_TAG"

echo "Creating the BW6 build from $(basename "$BW_EAR")"
build_output=$(tibcop bwce:create-build "$BW_EAR" --bwce-version "$BWCE_VERSION" \
  --base-image-tag "$BWCE_BASE_IMAGE_TAG" --profile "$profile" --dataplane-name "$dataplane" --json 2>/dev/null || true)
build_id=$(jq -r 'if type == "object" then .buildId // empty else . end' <<<"$build_output" 2>/dev/null || true)
if [[ -z "$build_id" ]]; then
  # bwce:create-build exits 0 without output when the build fails; --debug shows the reason
  # (and the access token, which is left out).
  tibcop bwce:create-build "$BW_EAR" --bwce-version "$BWCE_VERSION" --base-image-tag "$BWCE_BASE_IMAGE_TAG" \
    --profile "$profile" --dataplane-name "$dataplane" --debug 2>&1 | grep -iv 'token' | tail -20 >&2 || true
  die "tibcop bwce:create-build returned no buildId"
fi
echo "Created build $build_id"

export TP_APP_PROPS="$APP_PROPS" TP_BW_PROFILE="$BW_PROFILE"
tp_deploy_build bwce "$profile" "$dataplane" "$build_id" "$RELEASE" "$PORT" "$SERVICE_PATH" "$VISIBILITY" \
  "$WORK_DIR" "$OUTPUT_FILE" '
    .bwapp.resources.requests.cpu = "100m" |
    .bwapp.resources.requests.memory = "512Mi" |
    .bwapp.resources.limits.cpu = "1" |
    .bwapp.resources.limits.memory = "1Gi" |
    .appConfig.bwProfile = strenv(TP_BW_PROFILE) |
    .appProps[strenv(TP_BW_PROFILE)] = ((.appProps[strenv(TP_BW_PROFILE)] // {}) * env(TP_APP_PROPS))'

step_done "$start_e2e" "deploy the BW6 app to the TIBCO Platform..."
