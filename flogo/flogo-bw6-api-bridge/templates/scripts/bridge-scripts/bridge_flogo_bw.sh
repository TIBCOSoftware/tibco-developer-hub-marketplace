#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Flogo -> BW6 bridge: the Flogo app exposes the API and calls the same API on the BW6 app.
# Generic mode (any API): the BW6 app replies with the request body or a sample reply.
# Message mode: the BW6 app replies "Hello Flogo".  Run with --help for the options.
BRIDGE_SCRIPT=$(basename "$0")
BRIDGE_TITLE="Flogo to BW6 bridge"
BRIDGE_FLOW="Caller -> Flogo -> BW6 -> Flogo -> Caller"
BRIDGE_MESSAGE_FLOW="Caller -> Flogo -> BW6 -> \"Hello Flogo\" -> Flogo -> Caller"
ENTRY=flogo
FLOGO_PORT=9999
BW_PORT=8089
BW_TEST_DOMAIN=${BW_TEST_DOMAIN:-FlogoBridgeTest}
BW_APPNODE_PORT=${BW_APPNODE_PORT:-8095}
EXPECTED_REPLY="Hello Flogo"
CALLER_USER="Caller"
start_e2e=$(date +%s)

bridge_parse_options "$@"
FLOGO_APP="${API_NAME}Flogo"
BW_APP="${API_NAME}BW"
FLOGO_FILE="$OUTPUT_DIR/$FLOGO_APP.flogo"
FLOGO_EXE="$BUILD_DIR/$FLOGO_APP"
FLOGO_TP_ZIP="$BUILD_DIR/platform/$FLOGO_APP/$FLOGO_APP.zip"
BW_EAR="$BUILD_DIR/$BW_APP.application_1.0.0.ear"
FLOGO_RELEASE=$(release_name "$NAME_PREFIX" "$FLOGO_APP")
BW_RELEASE=$(release_name "$NAME_PREFIX" "$BW_APP")
ENTRY_SERVICE_PATH="/$NAME_PREFIX/${FLOGO_RELEASE#"$NAME_PREFIX"-}"
BW_SERVICE_PATH="/$NAME_PREFIX/${BW_RELEASE#"$NAME_PREFIX"-}"
README_FILE="$OUTPUT_DIR/README-bridge.md"
PLATFORM_URL=""
FLOGO_BUILD_TARGET=local
[[ $do_deploy == false ]] || FLOGO_BUILD_TARGET=all

bridge_configuration_banner "CONFIGURATION: $BRIDGE_TITLE"

if [ "$do_design" = true ]; then
  if [ "$do_bw" = true ]; then
    echo "Designing the BW6 service app"
    "$BRIDGE_SCRIPTS_DIR/2-design-bw-app.sh" service "$API_FILE" "$BW_WORKSPACE" "$BW_APP" "$BW_PORT" \
      "$EXPECTED_REPLY" "" "" "$BWDESIGN_CLI"
  fi
  if [ "$do_flogo" = true ]; then
    echo "Designing the Flogo bridge app"
    "$BRIDGE_SCRIPTS_DIR/1-design-flogo-app.sh" bridge "$API_FILE" "$FLOGO_FILE" "$FLOGO_PORT" "$BW_APP" \
      "http://localhost:$BW_PORT$API_ENTRY_PATH" "$FLOW_LAYOUT" "$FDA_CLI"
  fi
fi

if [ "$do_build" = true ]; then
  if [ "$do_bw" = true ]; then
    echo "Building the BW6 EAR"
    "$BRIDGE_SCRIPTS_DIR/4-build-bw-app.sh" "$BW_WORKSPACE" "$BW_APP" "$BUILD_DIR" "$BWDESIGN_CLI"
  fi
  if [ "$do_flogo" = true ]; then
    echo "Building the Flogo app"
    "$BRIDGE_SCRIPTS_DIR/3-build-flogo-app.sh" "$FLOGO_FILE" "$BUILD_DIR" "$FLOGO_BUILD_TARGET" \
      "$FLOGO_RELEASE" "$FLOGOBUILD_CLI"
  fi
fi

if [ "$do_test_local" = true ]; then
  echo "Testing the bridge locally"
  BW_TEST_DOMAIN=$BW_TEST_DOMAIN BW_APPNODE_PORT=$BW_APPNODE_PORT \
    "$BRIDGE_SCRIPTS_DIR/5-test-local.sh" flogo "$FLOGO_EXE" "$FLOGO_PORT" "$BW_EAR" "$BW_PORT" \
    "$API_FILE" "$EXPECTED_REPLY" "$CALLER_USER" "$KEEP_RUNNING" "$BWDESIGN_CLI" \
    "$BW_TEST_DOMAIN" "$BW_APPNODE_PORT"
fi

if [ "$do_deploy" = true ]; then
  require_platform_tools
  DEPLOY_DIR="$BUILD_DIR/platform"
  mkdir -p "$DEPLOY_DIR"
  if [ "$do_bw" = true ]; then
    echo "Deploying the BW6 service app (private)"
    "$BRIDGE_SCRIPTS_DIR/7-deploy-bwce-app.sh" "$TP_PROFILE" "$TP_DATAPLANE" "$BW_EAR" "$BW_RELEASE" \
      "$BW_PORT" "$BW_SERVICE_PATH" private default.substvar '{}' "$DEPLOY_DIR/$BW_RELEASE.env"
    BW_INTERNAL_BASE_URL=$(deploy_output_value "$DEPLOY_DIR/$BW_RELEASE.env" INTERNAL_BASE_URL)
  else
    bw_existing=$(tp_find_app "$TP_PROFILE" "$TP_DATAPLANE" "$BW_RELEASE" BWCE)
    [[ -n "$bw_existing" ]] || die "The BW6 app $BW_RELEASE is not deployed; deploy it first (--only bw --deploy)"
    BW_INTERNAL_BASE_URL="http://$BW_RELEASE.${bw_existing#* }.svc.cluster.local:$BW_PORT"
  fi
  if [ "$do_flogo" = true ]; then
    echo "Deploying the Flogo bridge app (public)"
    FLOGO_PROPS=$(jq -cn --arg name "$FLOGO_BW_URL_PROPERTY" --arg url "$BW_INTERNAL_BASE_URL$API_ENTRY_PATH" '{($name): $url}')
    "$BRIDGE_SCRIPTS_DIR/6-deploy-flogo-app.sh" "$TP_PROFILE" "$TP_DATAPLANE" "$FLOGO_TP_ZIP" "$FLOGO_RELEASE" \
      "$FLOGO_PORT" "$ENTRY_SERVICE_PATH" public "$FLOGO_PROPS" "$DEPLOY_DIR/$FLOGO_RELEASE.env"
    PLATFORM_URL="$(deploy_output_value "$DEPLOY_DIR/$FLOGO_RELEASE.env" PUBLIC_BASE_URL)$API_ENTRY_PATH"
  else
    platform_base=$(tp_app_public_url flogo "$FLOGO_RELEASE" "$ENTRY_SERVICE_PATH")
    [[ -z "$platform_base" ]] || PLATFORM_URL="$platform_base$API_ENTRY_PATH"
  fi
fi

if [ "$do_test_platform" = true ]; then
  if [[ -n "$PLATFORM_URL" ]]; then
    echo "Testing the bridge on the TIBCO Platform"
    "$BRIDGE_SCRIPTS_DIR/8-test-platform.sh" "$PLATFORM_URL" "$API_FILE" "$EXPECTED_REPLY" "$CALLER_USER" \
      "$PLATFORM_TEST_TIMEOUT" "Caller -> Flogo ($FLOGO_RELEASE) -> BW6 ($BW_RELEASE) -> Flogo -> Caller"
  else
    echo "Skipping the platform test: the Flogo app $FLOGO_RELEASE is not deployed"
  fi
fi

if [ "$do_undeploy" = true ]; then
  undeploy_apps=()
  [[ $do_flogo == false ]] || undeploy_apps+=("FLOGO:$FLOGO_RELEASE")
  [[ $do_bw == false ]] || undeploy_apps+=("BWCE:$BW_RELEASE")
  "$BRIDGE_SCRIPTS_DIR/9-undeploy-apps.sh" "$TP_PROFILE" "$TP_DATAPLANE" "${undeploy_apps[@]}"
else
  bridge_finish
fi

echo
bridge_configuration_banner "END TO END $BRIDGE_TITLE SUCCESSFUL !!"
step_done "$start_e2e" "run the $BRIDGE_TITLE..."
