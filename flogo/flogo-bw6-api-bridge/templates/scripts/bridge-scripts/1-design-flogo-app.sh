#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Designs the Flogo app with the Flogo design CLI (FDA).
#   role "bridge":  Flogo API -> calls the BW6 API -> replies with the BW6 reply (Flogo -> BW6 bridge)
#   role "service": Flogo API -> replies "Hello <user>" (called by the BW6 -> Flogo bridge)
ROLE="${1:-bridge}"
API_FILE="${2:-$DEFAULT_API_FILE}"
FLOGO_FILE="${3:-}"
FLOGO_PORT="${4:-9999}"
# BW6 app name (used in descriptions and schema names)
PEER_APP="${5:-BW}"
# role bridge: BW6 URL stored in the $FLOGO_BW_URL_PROPERTY app property
PEER_URL="${6:-http://localhost:8089/message}"
FLOW_LAYOUT="${7:-snake}"
FDA_CLI="${8:-${FDA_CLI:-$DEFAULT_FDA_CLI}}"
start_e2e=$(date +%s)

case "$ROLE" in
  bridge|service) ;;
  *) die "Invalid role: $ROLE (expected bridge or service)" ;;
esac
case "$FLOW_LAYOUT" in
  auto|snake|dagre|straight|straight-down|stairs) ;;
  *) die "Invalid flow layout: $FLOW_LAYOUT (expected auto, snake, dagre, straight, straight-down or stairs)" ;;
esac
API_FILE=$(abs_path "$API_FILE")
FDA_CLI=$(resolve_cli "$FDA_CLI")
validate_api "$API_FILE"
parse_api "$API_FILE"
[[ -n "$FLOGO_FILE" ]] || FLOGO_FILE="$BRIDGE_ROOT_DIR/generated/${API_NAME}Flogo.flogo"
FLOGO_FILE=$(abs_path "$FLOGO_FILE")
FLOGO_APP=$(basename "$FLOGO_FILE" .flogo)
SPEC_NAME="${API_NAME}Spec"
[[ $ROLE == bridge ]] || PEER_URL="- (the BW6 app calls this Flogo app)"

step_banner "Designing the Flogo $ROLE app: $FLOGO_APP"
settings_banner \
  "Role" "$ROLE" \
  "API definition" "$API_FILE" \
  "Flogo app" "$FLOGO_FILE" \
  "Resource path" "$RESOURCE_PATH" \
  "Operations" "$(api_operations_text)" \
  "Flogo port" "$FLOGO_PORT" \
  "BW6 app" "$PEER_APP" \
  "BW6 URL" "$PEER_URL" \
  "Flow layout" "$FLOW_LAYOUT" \
  "Flogo design CLI" "$FDA_CLI"

require_cli "FDA CLI" "$FDA_CLI"
require_positive_int "Flogo port" "$FLOGO_PORT"
if [[ -e "$FLOGO_FILE" ]]; then
  die "Flogo app already exists: $FLOGO_FILE (remove it or use another --output-dir)"
fi

mkdir -p "$(dirname "$FLOGO_FILE")"
if [[ $ROLE == bridge ]]; then
  DESCRIPTION="Flogo API bridge for $PEER_APP"
else
  DESCRIPTION="Flogo API service called by $PEER_APP"
fi
echo "Creating Flogo app: $FLOGO_APP"
"$FDA_CLI" -f "$FLOGO_FILE" create-project "$FLOGO_APP" "$DESCRIPTION" -T 2x
"$FDA_CLI" -f "$FLOGO_FILE" create-spec "$SPEC_NAME" --specFile "$API_FILE"
# One REST trigger handler and flow per operation of the API.
"$FDA_CLI" -f "$FLOGO_FILE" create-api-skeleton "$SPEC_NAME" none

FLOGO_TRIGGER=$(fda_trigger_id "$FLOGO_FILE")
[[ -n "$FLOGO_TRIGGER" ]] || die "create-api-skeleton did not create a REST trigger"
"$FDA_CLI" -f "$FLOGO_FILE" set-attribute trigger "$FLOGO_TRIGGER.settings.port" "$FLOGO_PORT" -C number

if [[ $ROLE == bridge ]]; then
  BW_REQUEST_SCHEMA="${PEER_APP}Request"
  BW_RESPONSE_SCHEMA="${PEER_APP}Response"
  "$FDA_CLI" -f "$FLOGO_FILE" create-app-property "$FLOGO_BW_URL_PROPERTY" string "$PEER_URL"
  "$FDA_CLI" -f "$FLOGO_FILE" create-schema "$BW_REQUEST_SCHEMA" \
    "{\"type\":\"object\",\"properties\":{\"$REQUEST_FIELD\":{\"type\":\"string\"}},\"required\":[\"$REQUEST_FIELD\"]}"
  "$FDA_CLI" -f "$FLOGO_FILE" create-schema "$BW_RESPONSE_SCHEMA" \
    "{\"type\":\"object\",\"properties\":{\"$REPLY_FIELD\":{\"type\":\"string\"}},\"required\":[\"$REPLY_FIELD\"]}"
  # REST Invoke query parameters: the runtime reads a JSON schema (value); the designer shows the
  # parameter list (fe_metadata).
  BW_QUERY_PARAMS="[{\"parameterName\":\"$REQUEST_FIELD\",\"type\":\"string\",\"repeating\":\"false\",\"required\":\"true\"}]"
  BW_QUERY_JSON_SCHEMA="{\"type\":\"object\",\"properties\":{\"$REQUEST_FIELD\":{\"type\":\"string\"}},\"required\":[\"$REQUEST_FIELD\"]}"
  BW_QUERY_SCHEMA=$(jq -cn --arg schema "$BW_QUERY_JSON_SCHEMA" --arg params "$BW_QUERY_PARAMS" \
    '{type: "json", value: $schema, fe_metadata: $params}')
fi

FLOWS=()
for operation in "${OPERATIONS[@]}"; do
  IFS='|' read -r METHOD OPERATION_ID USER_IN <<<"$operation"
  FLOW=$(fda_flow_name "$FLOGO_FILE" "$METHOD" "$RESOURCE_PATH")
  [[ -n "$FLOW" ]] || die "create-api-skeleton did not create a flow for $METHOD $RESOURCE_PATH"
  FLOWS+=("$FLOW")
  echo
  echo "Designing flow $FLOW: $METHOD $RESOURCE_PATH ($REQUEST_FIELD in the $USER_IN)"
  if [[ $USER_IN == query ]]; then
    fda_query_input "$FDA_CLI" "$FLOGO_FILE" "$FLOGO_TRIGGER" "$FLOW" "$REQUEST_FIELD"
    USER_EXPR="\$flow.queryParams.$REQUEST_FIELD"
    REQUEST_EXPR='coerce.toString($flow.queryParams)'
  else
    USER_EXPR="\$flow.body.$REQUEST_FIELD"
    REQUEST_EXPR='coerce.toString($flow.body)'
  fi

  if [[ $ROLE == bridge ]]; then
    echo "Adding Flogo REST-to-BW call ($METHOD)"
    "$FDA_CLI" -f "$FLOGO_FILE" create-activity "$FLOW" LogRequest act_general_log "Log the Flogo request"
    "$FDA_CLI" -f "$FLOGO_FILE" make-mapping "$FLOW.LogRequest.input.message" \
      "=string.concat(\"Flogo received $METHOD request: \", $REQUEST_EXPR)"
    "$FDA_CLI" -f "$FLOGO_FILE" create-activity "$FLOW" CallBW act_general_rest "Call the BW6 API ($METHOD)"
    "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.input.Method" "$METHOD"
    "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.input.Uri" "=\$property[\"$FLOGO_BW_URL_PROPERTY\"]"
    # The designer writes this output block for a JSON REST invoke; FDA leaves it out.
    "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.output" "" --force \
      --jsonValue '{"configureResponseCodes":false,"throwError":false,"responseType":"application/json","responseOutput":"JSON Object"}'
    "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.schemas.output.responseBody" \
      "$BW_RESPONSE_SCHEMA" -C schema --force
    if [[ $USER_IN == query ]]; then
      "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.schemas.input.queryParams" "" --force \
        --jsonValue "$BW_QUERY_SCHEMA"
      "$FDA_CLI" -f "$FLOGO_FILE" make-mapping "$FLOW.CallBW.input.queryParams.mapping.$REQUEST_FIELD" "=$USER_EXPR"
    else
      "$FDA_CLI" -f "$FLOGO_FILE" set-attribute activity "$FLOW.CallBW.schemas.input.body" \
        "$BW_REQUEST_SCHEMA" -C schema --force
      "$FDA_CLI" -f "$FLOGO_FILE" make-mapping "$FLOW.CallBW.input.body.mapping.$REQUEST_FIELD" "=$USER_EXPR"
    fi

    echo "Adding Flogo result log"
    "$FDA_CLI" -f "$FLOGO_FILE" create-activity "$FLOW" LogBWResponse act_general_log "Log the BW6 response"
    "$FDA_CLI" -f "$FLOGO_FILE" make-mapping "$FLOW.LogBWResponse.input.message" \
      '=string.concat("BW6 response: ", coerce.toString($activity[CallBW].responseBody))'

    echo "Mapping the BW6 reply to the Flogo HTTP response"
    fda_http_reply "$FDA_CLI" "$FLOGO_FILE" "$FLOW" "$FLOGO_TRIGGER" "$REPLY_FIELD" \
      "=\$activity[CallBW].responseBody.$REPLY_FIELD"

    fda_order_and_format "$FDA_CLI" "$FLOGO_FILE" "$FLOW" "$FLOW_LAYOUT" \
      "StartActivity ConfigureHTTPResponse Return LogRequest CallBW LogBWResponse" \
      "StartActivity LogRequest CallBW LogBWResponse ConfigureHTTPResponse Return"
  else
    echo "Adding Flogo request log"
    "$FDA_CLI" -f "$FLOGO_FILE" create-activity "$FLOW" LogRequest act_general_log "Log the request from BW6"
    "$FDA_CLI" -f "$FLOGO_FILE" make-mapping "$FLOW.LogRequest.input.message" \
      "=string.concat(\"Flogo received $METHOD request from: \", $USER_EXPR)"

    echo "Mapping the greeting to the Flogo HTTP response"
    fda_http_reply "$FDA_CLI" "$FLOGO_FILE" "$FLOW" "$FLOGO_TRIGGER" "$REPLY_FIELD" \
      "=string.concat(\"Hello \", $USER_EXPR)"

    fda_order_and_format "$FDA_CLI" "$FLOGO_FILE" "$FLOW" "$FLOW_LAYOUT" \
      "StartActivity ConfigureHTTPResponse Return LogRequest" \
      "StartActivity LogRequest ConfigureHTTPResponse Return"
  fi
  "$FDA_CLI" -f "$FLOGO_FILE" check-mappings "$FLOW"
done

step_done "$start_e2e" "design the Flogo $ROLE app..."
echo "-- Created $FLOGO_FILE (flows: ${FLOWS[*]})"
