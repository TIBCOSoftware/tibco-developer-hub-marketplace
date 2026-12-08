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

# bwce_build_ids: prints the IDs of the BW6 builds on the dataplane, one per line.
bwce_build_ids() {
  tibcop bwce:list-builds --profile "$profile" --dataplane-name "$dataplane" --json 2>/dev/null |
    jq -r '(if type == "object" then .buildInfo else . end)[]? | .buildId // empty' 2>/dev/null || true
}

echo "Creating the BW6 build from $(basename "$BW_EAR")"
builds_before=$(bwce_build_ids)
build_log=$(mktemp "${TMPDIR:-/tmp}/bwce-create-build.XXXXXX")
trap 'rm -f "$build_log"' EXIT
# tibcop 1.22 prints no JSON and exits 1 even when bwce:create-build succeeds, and exits 0 on some
# failures, so the build ID comes from the "Build <id> Created successfully!" line on stderr (or from
# the JSON of other tibcop versions) and the exit status is ignored. The command is never repeated,
# as every run creates another build.
build_output=$(tibcop bwce:create-build "$BW_EAR" --bwce-version "$BWCE_VERSION" \
  --base-image-tag "$BWCE_BASE_IMAGE_TAG" --profile "$profile" --dataplane-name "$dataplane" --json \
  2>"$build_log" || true)
build_id=$(jq -r 'if type == "object" then .buildId // empty else empty end' <<<"$build_output" 2>/dev/null || true)
[[ -n "$build_id" ]] || build_id=$(sed $'s/\x1b\\[[0-9;]*[A-Za-z]//g' "$build_log" |
  sed -n 's/.*Build \([0-9A-Za-z-]*\) [Cc]reated successfully.*/\1/p' | tail -1)
if [[ -z "$build_id" ]]; then
  # Other output: use the build that is new on the dataplane, when there is exactly one.
  new_builds=$(comm -13 <(sort <<<"$builds_before") <(bwce_build_ids | sort) | grep -v '^$' || true)
  [[ -z "$new_builds" || "$new_builds" == *$'\n'* ]] || build_id="$new_builds"
fi
if [[ -z "$build_id" ]]; then
  echo "tibcop bwce:create-build output:" >&2
  { cat "$build_log"; printf '%s\n' "$build_output"; } | grep -iv 'token' | grep -v '^[[:space:]]*$' | tail -20 >&2 || true
  die "tibcop bwce:create-build reported no build ID (its output is above)"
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
