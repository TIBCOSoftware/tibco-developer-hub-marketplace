#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Calls every bridged operation on the public endpoint of the entry app on the TIBCO Platform
# and checks the bridge replies.
URL="${1:-}"
API_FILE="${2:-$DEFAULT_API_FILE}"
EXPECTED_REPLY="${3:-Hello}"
CALLER_USER="${4:-Caller}"
TIMEOUT="${5:-$PLATFORM_TEST_TIMEOUT}"
FLOW_TEXT="${6:-Caller -> TIBCO Platform bridge}"
start_e2e=$(date +%s)

[[ -n "$URL" ]] || die "Usage: $(basename "$0") <url> [api-file] [expected-reply] [caller-user] [timeout-seconds] [label]"
command -v curl >/dev/null 2>&1 || die "The platform test needs curl"
require_positive_int "Timeout" "$TIMEOUT"
API_FILE=$(abs_path "$API_FILE")
validate_api "$API_FILE"
bridge_load_api "$API_FILE"

step_banner "Testing the bridge on the TIBCO Platform"
settings_banner \
  "URL" "$URL" \
  "Operations" "$(api_operations_text)" \
  "Request" "$(test_request_text "$CALLER_USER")" \
  "Expected reply" "$(test_reply_text "$EXPECTED_REPLY")" \
  "Timeout" "${TIMEOUT}s"

# The ingress route and the called app can need a moment after the deployment.
echo "Waiting for $URL to answer"
wait_for_api "$URL" "$CALLER_USER" "$TIMEOUT" || echo "Warning: $URL did not answer with HTTP 200 within ${TIMEOUT}s" >&2
check_operations "$FLOW_TEXT" "$URL" "$CALLER_USER" "$EXPECTED_REPLY"

step_done "$start_e2e" "test the bridge on the TIBCO Platform..."
