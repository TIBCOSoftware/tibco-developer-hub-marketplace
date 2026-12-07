#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Deletes bridge apps and their builds from the TIBCO Platform.
# Apps are given as <FLOGO|BWCE>:<release>, e.g. BWCE:fbbt-messageapibw FLOGO:fbbt-messageapiflogo
profile="${1:-$DEFAULT_TIBCOP_PROFILE}"
dataplane="${2:-$DEFAULT_DATAPLANE}"
shift 2 || true
start_e2e=$(date +%s)

[[ $# -gt 0 && -n "$profile" && -n "$dataplane" ]] || die "Usage: $(basename "$0") <profile> <dataplane> <FLOGO|BWCE>:<release>..."
for app in "$@"; do
  case "$app" in
    FLOGO:?*|BWCE:?*) ;;
    *) die "Invalid app: $app (expected FLOGO:<release> or BWCE:<release>)" ;;
  esac
done

step_banner "Undeploying the bridge apps from the TIBCO Platform"
settings_banner \
  "Profile" "$profile" \
  "Dataplane" "$dataplane" \
  "Apps" "$*"

require_platform_tools
tibcop refresh-token --profile "$profile" >/dev/null
WORK_DIR=$(mktemp -d "${TMPDIR:-/tmp}/bridge-undeploy.XXXXXX")
trap 'rm -rf "$WORK_DIR"' EXIT

for app in "$@"; do
  capability=${app%%:*}
  release=${app#*:}
  kind=$(printf '%s' "$capability" | tr '[:upper:]' '[:lower:]')
  existing=$(tp_find_app "$profile" "$dataplane" "$release" "$capability")
  if [[ -z "$existing" ]]; then
    echo "-- $release ($capability) is not deployed"
    continue
  fi
  read -r app_id _ <<<"$existing"
  build_id=$(tp_app_build_id "$kind" "$profile" "$dataplane" "$app_id" "$WORK_DIR/$release")
  echo "Deleting $release ($capability, appId $app_id)"
  tp_json "$kind:delete-app" --app-id "$app_id" --profile "$profile" --dataplane-name "$dataplane" >/dev/null
  if [[ -n "$build_id" ]]; then
    echo "Deleting build $build_id"
    tp_json "$kind:delete-build" --build-id "$build_id" --profile "$profile" --dataplane-name "$dataplane" >/dev/null ||
      echo "Warning: could not delete build $build_id" >&2
  fi
  echo "-- Deleted $release"
done

step_done "$start_e2e" "undeploy the bridge apps..."
