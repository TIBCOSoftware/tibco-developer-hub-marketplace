#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Builds the BW6 EAR with bwdesign. The EAR targets BW6 on premises (bwe) and in containers (bwcf), so the same
# EAR runs on a local AppNode and on the TIBCO Platform (it contains manifest-bwce.json).
BW_WORKSPACE="${1:-$BRIDGE_ROOT_DIR/generated/bw-workspace}"
BW_APP="${2:-}"
BUILD_DIR="${3:-$BRIDGE_ROOT_DIR/build}"
BWDESIGN_CLI="${4:-${BWDESIGN_CLI:-$DEFAULT_BWDESIGN_CLI}}"
start_e2e=$(date +%s)

[[ -n "$BW_APP" ]] || die "Usage: $(basename "$0") <bw-workspace> <bw-app> [build-dir] [bwdesign-cli]"
BW_WORKSPACE=$(abs_path "$BW_WORKSPACE")
BUILD_DIR=$(abs_path "$BUILD_DIR")
BWDESIGN_CLI=$(resolve_cli "$BWDESIGN_CLI")
BW_VERSION="1.0.0"
BW_EAR="$BUILD_DIR/$BW_APP.application_$BW_VERSION.ear"
BW_EDITIONS="bwe,bwcf"

step_banner "Building the BW6 EAR: $BW_APP"
settings_banner \
  "BW workspace" "$BW_WORKSPACE" \
  "BW6 app" "$BW_APP" \
  "Editions" "$BW_EDITIONS" \
  "EAR" "$BW_EAR" \
  "bwdesign CLI" "$BWDESIGN_CLI"

require_cli "bwdesign CLI" "$BWDESIGN_CLI"
[[ -d "$BW_WORKSPACE/$BW_APP" && -d "$BW_WORKSPACE/$BW_APP.application" ]] ||
  die "BW6 app not found in the workspace: $BW_WORKSPACE/$BW_APP"
BW_WORKSPACE=$(cd "$BW_WORKSPACE" && pwd -P)
BW_BIN_DIR=$(bw_bin_dir "$BWDESIGN_CLI")

# Without bwcf the EAR has no manifest-bwce.json and the TIBCO Platform BW6 build rejects it.
echo "Setting the deployment editions to $BW_EDITIONS"
run_bwdesign_checked "setedition -f -name $BW_APP,$BW_APP.application -t $BW_EDITIONS"

echo "Exporting the EAR"
mkdir -p "$BUILD_DIR"
rm -f "$BW_EAR"
# The output folder is positional; -path (as in the BW6 skill library docs) is rejected.
run_bwdesign_checked "system:export -ear $BW_APP.application \"$BUILD_DIR\""
[[ -f "$BW_EAR" ]] || die "bwdesign did not export $BW_EAR"
if command -v unzip >/dev/null 2>&1 && ! unzip -l "$BW_EAR" manifest-bwce.json >/dev/null 2>&1; then
  die "$BW_EAR has no manifest-bwce.json; it cannot be deployed to the TIBCO Platform"
fi

step_done "$start_e2e" "build the BW6 EAR..."
echo "-- Built $BW_EAR"
