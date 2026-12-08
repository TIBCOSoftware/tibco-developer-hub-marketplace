#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Builds the Flogo app with the Flogo app build CLI (flogobuild). -f works with 1.0.x and 1.1.x
# (-a is 1.1.x only).
#   target "local":    native executable <build-dir>/<App> (for the local test)
#   target "platform": TIBCO Platform deployment zip <build-dir>/platform/<App>/<App>.zip
#   target "all":      both
FLOGO_FILE="${1:-}"
BUILD_DIR="${2:-$BRIDGE_ROOT_DIR/build}"
TARGET="${3:-local}"
# Build name shown in the TIBCO Platform
TP_BUILD_NAME="${4:-}"
FLOGOBUILD_CLI="${5:-${FLOGOBUILD_CLI:-$DEFAULT_FLOGOBUILD_CLI}}"
start_e2e=$(date +%s)

[[ -n "$FLOGO_FILE" ]] || die "Usage: $(basename "$0") <flogo-file> [build-dir] [local|platform|all] [build-name] [flogobuild-cli]"
case "$TARGET" in
  local|platform|all) ;;
  *) die "Invalid build target: $TARGET (expected local, platform or all)" ;;
esac
FLOGO_FILE=$(abs_path "$FLOGO_FILE")
BUILD_DIR=$(abs_path "$BUILD_DIR")
FLOGOBUILD_CLI=$(resolve_cli "$FLOGOBUILD_CLI")
FLOGO_APP=$(basename "$FLOGO_FILE" .flogo)
[[ -n "$TP_BUILD_NAME" ]] || TP_BUILD_NAME=$(printf '%s' "$FLOGO_APP" | tr '[:upper:]' '[:lower:]')
FLOGO_EXE="$BUILD_DIR/$FLOGO_APP"
TP_DIR="$BUILD_DIR/platform/$FLOGO_APP"
TP_ZIP="$TP_DIR/$FLOGO_APP.zip"

step_banner "Building the Flogo app: $FLOGO_APP ($TARGET)"
settings_banner \
  "Flogo app" "$FLOGO_FILE" \
  "Build target" "$TARGET" \
  "Executable" "$( [[ $TARGET != platform ]] && echo "$FLOGO_EXE" || echo "-" )" \
  "Platform zip" "$( [[ $TARGET != local ]] && echo "$TP_ZIP" || echo "-" )" \
  "Platform build name" "$( [[ $TARGET != local ]] && echo "$TP_BUILD_NAME" || echo "-" )" \
  "flogobuild CLI" "$FLOGOBUILD_CLI"

[[ -f "$FLOGO_FILE" ]] || die "Flogo app not found: $FLOGO_FILE"
require_cli "flogobuild CLI" "$FLOGOBUILD_CLI"

if [[ $TARGET != platform ]]; then
  echo "Building the Flogo executable"
  mkdir -p "$BUILD_DIR"
  rm -f "$FLOGO_EXE"
  "$FLOGOBUILD_CLI" build-exe -f "$FLOGO_FILE" -o "$BUILD_DIR"
  [[ -f "$FLOGO_EXE" ]] || die "flogobuild did not create $FLOGO_EXE"
  chmod +x "$FLOGO_EXE"
  echo "-- Built $FLOGO_EXE"
fi

if [[ $TARGET != local ]]; then
  # The platform build (tibcop flogo:create-build) needs a build pod on the dataplane; building
  # the deployment zip locally and importing it (6-deploy-flogo-app.sh) avoids that.
  echo "Building the TIBCO Platform deployment zip"
  rm -rf "$TP_DIR"
  mkdir -p "$TP_DIR"
  "$FLOGOBUILD_CLI" build-tp-deployment -f "$FLOGO_FILE" -b "$TP_BUILD_NAME" -o "$TP_DIR" -z "$(basename "$TP_ZIP")"
  [[ -f "$TP_ZIP" ]] || die "flogobuild did not create $TP_ZIP"
  echo "-- Built $TP_ZIP"
fi

step_done "$start_e2e" "build the Flogo app..."
