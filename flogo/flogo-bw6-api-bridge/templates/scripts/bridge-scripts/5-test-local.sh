#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Tests the bridge locally: starts the Flogo executable, deploys the EAR to a local BW6 domain
# (deleted and recreated) and calls every bridged operation of the entry app end to end.
#   entry "flogo": Caller -> Flogo -> BW6 -> Flogo -> Caller
#   entry "bw":    Caller -> BW6 -> Flogo -> BW6 -> Caller
ENTRY="${1:-flogo}"
FLOGO_EXE="${2:-}"
FLOGO_PORT="${3:-9999}"
BW_EAR="${4:-}"
BW_PORT="${5:-8089}"
API_FILE="${6:-$DEFAULT_API_FILE}"
EXPECTED_REPLY="${7:-Hello}"
CALLER_USER="${8:-Caller}"
KEEP_RUNNING="${9:-false}"
BWDESIGN_CLI="${10:-${BWDESIGN_CLI:-$DEFAULT_BWDESIGN_CLI}}"
BW_TEST_DOMAIN="${11:-${BW_TEST_DOMAIN:-BridgeTest}}"
BW_APPNODE_PORT="${12:-${BW_APPNODE_PORT:-8095}}"
start_e2e=$(date +%s)

case "$ENTRY" in
  flogo|bw) ;;
  *) die "Invalid entry app: $ENTRY (expected flogo or bw)" ;;
esac
[[ -n "$FLOGO_EXE" && -n "$BW_EAR" ]] ||
  die "Usage: $(basename "$0") <flogo|bw> <flogo-exe> <flogo-port> <bw-ear> <bw-port> [api-file] [expected-reply] [caller-user] [keep-running] [bwdesign-cli] [domain] [appnode-port]"
API_FILE=$(abs_path "$API_FILE")
validate_api "$API_FILE"
bridge_load_api "$API_FILE"
FLOGO_EXE=$(abs_path "$FLOGO_EXE")
BW_EAR=$(abs_path "$BW_EAR")
BWDESIGN_CLI=$(resolve_cli "$BWDESIGN_CLI")
BW_TEST_APPSPACE=BridgeAppSpace
BW_TEST_APPNODE=BridgeAppNode
FLOGO_LOG="${FLOGO_EXE}.log"
FLOGO_URL="http://localhost:$FLOGO_PORT$API_ENTRY_PATH"
BW_URL="http://localhost:$BW_PORT$API_ENTRY_PATH"
if [[ $ENTRY == flogo ]]; then
  ENTRY_URL=$FLOGO_URL
  FLOW_TEXT="Caller -> Flogo :$FLOGO_PORT -> BW6 :$BW_PORT -> Flogo -> Caller"
else
  ENTRY_URL=$BW_URL
  FLOW_TEXT="Caller -> BW6 :$BW_PORT -> Flogo :$FLOGO_PORT -> BW6 -> Caller"
fi

step_banner "Testing the bridge locally: $FLOW_TEXT"
settings_banner \
  "Flogo executable" "$FLOGO_EXE" \
  "Flogo URL" "$FLOGO_URL" \
  "BW6 EAR" "$BW_EAR" \
  "BW6 URL" "$BW_URL" \
  "BW6 domain" "$BW_TEST_DOMAIN (AppNode port $BW_APPNODE_PORT)" \
  "Operations" "$(api_operations_text)" \
  "Request" "$(test_request_text "$CALLER_USER")" \
  "Expected reply" "$(test_reply_text "$EXPECTED_REPLY")" \
  "Keep running" "$KEEP_RUNNING"

require_cli "bwdesign CLI" "$BWDESIGN_CLI"
BW_BIN_DIR=$(bw_bin_dir "$BWDESIGN_CLI")
require_cli "bwadmin" "$BW_BIN_DIR/bwadmin"
command -v curl >/dev/null 2>&1 || die "The local test needs curl"
[[ -x "$FLOGO_EXE" ]] || die "Flogo executable not found: $FLOGO_EXE (build it first)"
[[ -f "$BW_EAR" ]] || die "BW6 EAR not found: $BW_EAR (build it first)"
for value in "$FLOGO_PORT" "$BW_PORT" "$BW_APPNODE_PORT" "$TEST_TIMEOUT"; do
  require_positive_int "Ports and TEST_TIMEOUT" "$value"
done
for port in "$FLOGO_PORT" "$BW_PORT" "$BW_APPNODE_PORT"; do
  if port_in_use "$port"; then
    die "Port $port is already in use; the local test needs ports $FLOGO_PORT, $BW_PORT and $BW_APPNODE_PORT"
  fi
done
BW_APPNODE_LOG="$(cd "$BW_BIN_DIR/.." && pwd)/domains/$BW_TEST_DOMAIN/appnodes/$BW_TEST_APPSPACE/$BW_TEST_APPNODE/log/bwappnode.log"
FLOGO_PID=""

stop_local_test() {
  if [[ -n "$FLOGO_PID" ]]; then
    kill "$FLOGO_PID" 2>/dev/null || true
    wait "$FLOGO_PID" 2>/dev/null || true
    FLOGO_PID=""
  fi
  run_bwadmin "stop -d $BW_TEST_DOMAIN appspace $BW_TEST_APPSPACE" \
    "delete -c -r domain $BW_TEST_DOMAIN" >/dev/null
}

start_flogo() {
  echo "Starting the Flogo executable (log: $FLOGO_LOG)"
  "$FLOGO_EXE" >"$FLOGO_LOG" 2>&1 &
  FLOGO_PID=$!
  if ! wait_for_api "$FLOGO_URL" "$CALLER_USER" "$TEST_TIMEOUT" "$FLOGO_PID"; then
    tail -20 "$FLOGO_LOG" >&2
    die "Flogo app did not answer on $FLOGO_URL within ${TEST_TIMEOUT}s"
  fi
  echo "Flogo app is running on port $FLOGO_PORT"
}

start_bw() {
  echo "Deploying $(basename "$BW_EAR") to the BW6 domain $BW_TEST_DOMAIN"
  run_bwadmin \
    "create domain $BW_TEST_DOMAIN" \
    "create -d $BW_TEST_DOMAIN appspace $BW_TEST_APPSPACE" \
    "create -d $BW_TEST_DOMAIN -a $BW_TEST_APPSPACE -httpPort $BW_APPNODE_PORT appnode $BW_TEST_APPNODE" \
    "upload -d $BW_TEST_DOMAIN \"$BW_EAR\"" \
    "deploy -d $BW_TEST_DOMAIN -a $BW_TEST_APPSPACE -as $(basename "$BW_EAR")" \
    "start -d $BW_TEST_DOMAIN appspace $BW_TEST_APPSPACE"
  if ! wait_for_api "$BW_URL" "$CALLER_USER" "$TEST_TIMEOUT"; then
    run_bwadmin "show -d $BW_TEST_DOMAIN applications" >&2
    [[ ! -f "$BW_APPNODE_LOG" ]] || tail -20 "$BW_APPNODE_LOG" >&2
    die "BW6 app did not answer on $BW_URL within ${TEST_TIMEOUT}s"
  fi
  echo "BW6 app is running on port $BW_PORT"
}

stop_local_test
if [[ $KEEP_RUNNING != true ]]; then
  trap stop_local_test EXIT
  trap 'exit 130' INT TERM
fi

# Start the called app first.
if [[ $ENTRY == flogo ]]; then
  start_bw
  start_flogo
else
  start_flogo
  start_bw
fi

if ! check_operations "$FLOW_TEXT" "$ENTRY_URL" "$CALLER_USER" "$EXPECTED_REPLY"; then
  [[ ! -f "$BW_APPNODE_LOG" ]] || tail -20 "$BW_APPNODE_LOG" >&2
  tail -20 "$FLOGO_LOG" >&2
  exit 1
fi

if [[ $KEEP_RUNNING == true ]]; then
  echo
  echo "Left running (keep running): Flogo PID $FLOGO_PID and BW6 domain $BW_TEST_DOMAIN"
  echo "  Flogo log:        $FLOGO_LOG"
  echo "  BW6 AppNode log:  $BW_APPNODE_LOG"
  echo "Stop them with:"
  echo "  kill $FLOGO_PID"
  echo "  cd \"$BW_BIN_DIR\" && ./bwadmin stop -d $BW_TEST_DOMAIN appspace $BW_TEST_APPSPACE &&"
  echo "    ./bwadmin delete -c -r domain $BW_TEST_DOMAIN"
else
  echo "Stopping the local test apps"
  stop_local_test
  trap - EXIT INT TERM
fi

step_done "$start_e2e" "test the bridge locally..."
