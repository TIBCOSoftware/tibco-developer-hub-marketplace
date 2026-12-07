#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Deploys the Flogo app to the TIBCO Platform with tibcop: imports the locally built platform zip
# (3-build-flogo-app.sh, target platform), deploys it as <release> (or upgrades that app) and
# makes it public when it is the entry app of the bridge.
profile="${1:-$DEFAULT_TIBCOP_PROFILE}"
dataplane="${2:-$DEFAULT_DATAPLANE}"
TP_ZIP="${3:-}"
RELEASE="${4:-}"
PORT="${5:-9999}"
SERVICE_PATH="${6:-/${RELEASE}}"
VISIBILITY="${7:-private}"
# JSON object with app property overrides, e.g. {"BW.MessageURL":"http://..."}
APP_PROPS="${8:-}"
[[ -n "$APP_PROPS" ]] || APP_PROPS='{}'
OUTPUT_FILE="${9:-}"
start_e2e=$(date +%s)

[[ -n "$profile" && -n "$dataplane" && -n "$TP_ZIP" && -n "$RELEASE" ]] ||
  die "Usage: $(basename "$0") <profile> <dataplane> <platform-zip> <release> [port] [service-path] [public|private] [app-props-json] [output-file]"
TP_ZIP=$(abs_path "$TP_ZIP")
[[ -z "$OUTPUT_FILE" ]] || OUTPUT_FILE=$(abs_path "$OUTPUT_FILE")
WORK_DIR="$(dirname "$TP_ZIP")/deploy"

step_banner "Deploying the Flogo app to the TIBCO Platform: $RELEASE"
settings_banner \
  "Profile" "$profile" \
  "Dataplane" "$dataplane" \
  "Platform zip" "$TP_ZIP" \
  "Release" "$RELEASE" \
  "Port" "$PORT" \
  "Visibility" "$VISIBILITY$( [[ $VISIBILITY == public ]] && echo " ($SERVICE_PATH)" )" \
  "App properties" "$APP_PROPS" \
  "Work dir" "$WORK_DIR"

case "$VISIBILITY" in
  public|private) ;;
  *) die "Invalid visibility: $VISIBILITY (expected public or private)" ;;
esac
require_positive_int "Port" "$PORT"
[[ -f "$TP_ZIP" ]] || die "Platform zip not found: $TP_ZIP (build it with target platform first)"
require_platform_tools
jq -e 'type == "object"' >/dev/null 2>&1 <<<"$APP_PROPS" || die "App properties must be a JSON object: $APP_PROPS"
tibcop refresh-token --profile "$profile" >/dev/null

# tibcop flogo:create-build needs a build pod on the dataplane; importing the local build avoids it.
echo "Importing the Flogo build $(basename "$TP_ZIP")"
import_output=$(tibcop flogo:import-build "$TP_ZIP" --profile "$profile" --dataplane-name "$dataplane" --json 2>/dev/null || true)
build_id=$(jq -r 'if type == "object" then .buildId // empty else empty end' <<<"$import_output" 2>/dev/null || true)
if [[ -n "$build_id" ]]; then
  echo "Imported build $build_id"
else
  # The build ID is derived from the zip, so importing the same zip again is rejected.
  build_id=$(sed -n "s/.*Build with id '\([0-9a-zA-Z-]*\)' already exists.*/\1/p" <<<"$import_output" | head -1 || true)
  [[ -n "$build_id" ]] || die "tibcop flogo:import-build returned no buildId: $import_output"
  echo "Build $build_id already exists on the dataplane; reusing it"
fi

export TP_APP_PROPS="$APP_PROPS"
tp_deploy_build flogo "$profile" "$dataplane" "$build_id" "$RELEASE" "$PORT" "$SERVICE_PATH" "$VISIBILITY" \
  "$WORK_DIR" "$OUTPUT_FILE" '
    .flogoapp.resources.requests.cpu = "100m" |
    .flogoapp.resources.requests.memory = "128Mi" |
    .flogoapp.resources.limits.cpu = "500m" |
    .flogoapp.resources.limits.memory = "1Gi" |
    .appProps = ((.appProps // {}) * env(TP_APP_PROPS))'

step_done "$start_e2e" "deploy the Flogo app to the TIBCO Platform..."
