#!/bin/bash
# Runs the Flogo <-> BW6 bridge configured in bridge.conf. Extra options are passed to the bridge script:
#   ./run-bridge.sh                  design and build the Flogo and the BW6 app
#   ./run-bridge.sh --test-local     ... and test the bridge locally
#   ./run-bridge.sh --deploy         ... and deploy the bridge to the TIBCO Platform and call it there
#   ./run-bridge.sh --undeploy       delete the apps and their builds from the TIBCO Platform
#   ./run-bridge.sh --help           all options
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
[[ -f "$ROOT_DIR/bridge.conf" ]] || { echo "ERROR: $ROOT_DIR/bridge.conf not found" >&2; exit 1; }
# shellcheck disable=SC1091
source "$ROOT_DIR/bridge.conf"

BRIDGE_SCRIPT=${BRIDGE_SCRIPT:?BRIDGE_SCRIPT is not set in bridge.conf}
API_FILE=${API_FILE:?API_FILE is not set in bridge.conf}
BRIDGE="$ROOT_DIR/bridge-scripts/$BRIDGE_SCRIPT"
[[ -f "$BRIDGE" ]] || { echo "ERROR: bridge script not found: $BRIDGE" >&2; exit 1; }

# The orchestrators call the step scripts directly; restore the executable bit if a checkout lost it.
chmod +x "$ROOT_DIR"/bridge-scripts/*.sh

case "$API_FILE" in
  /*) api="$API_FILE" ;;
  *) api="$ROOT_DIR/$API_FILE" ;;
esac
[[ -f "$api" ]] || { echo "ERROR: API definition not found: $api" >&2; exit 1; }

# The bridge scripts read JSON; convert a YAML definition next to it (same name, so the same app names).
case "$api" in
  *.yaml|*.yml)
    command -v yq >/dev/null 2>&1 || { echo "ERROR: yq (v4) is required to convert $api to JSON" >&2; exit 1; }
    json="${api%.*}.json"
    yq -o=json '.' "$api" >"$json"
    echo "Converted $api to $json"
    api=$json
    ;;
esac

# Optional CLI locations from bridge.conf (otherwise the bridge scripts detect them)
[[ -z "${BWDESIGN_CLI:-}" ]] || export BWDESIGN_CLI
[[ -z "${FDA_CLI:-}" ]] || export FDA_CLI
[[ -z "${FLOGOBUILD_CLI:-}" ]] || export FLOGOBUILD_CLI

options=()
[[ -z "${BRIDGE_MODE:-}" ]] || options+=(--mode "$BRIDGE_MODE")
[[ -z "${TIBCOP_PROFILE:-}" ]] || options+=(--profile "$TIBCOP_PROFILE")
[[ -z "${TIBCOP_DATAPLANE:-}" ]] || options+=(--dataplane "$TIBCOP_DATAPLANE")
[[ -z "${NAME_PREFIX:-}" ]] || options+=(--prefix "$NAME_PREFIX")

# "${options[@]+...}" keeps an empty array working with set -u on bash 3.2 (macOS).
exec "$BRIDGE" "$api" ${options[@]+"${options[@]}"} "$@"
