# Common functions for the Flogo <-> BW6 bridge scripts (source this file, do not run it).
#
# The step scripts (1-9) and the bridge orchestrators (bridge_flogo_bw.sh, bridge_bw_flogo.sh)
# source this file from their own directory, so they can be started from any working directory.

BRIDGE_SCRIPTS_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BRIDGE_ROOT_DIR=$(cd "$BRIDGE_SCRIPTS_DIR/.." && pwd)

#################################
# Default CLI locations (override with the environment variable or the orchestrator option)
#################################
case "$(uname -m)" in
  arm64|aarch64) FLOGOBUILD_ARCH=arm64 ;;
  *) FLOGOBUILD_ARCH=amd64 ;;
esac
FLOGOBUILD_OS=$(uname -s | tr '[:upper:]' '[:lower:]')

# newest_match <glob>...: the match with the highest version (empty when nothing matches).
newest_match() {
  ls -d "$@" 2>/dev/null | sort -V | tail -1 || true
}

# bwdesign: $TIBCO_HOME/bw/<newest version>/bin/bwdesign, otherwise bwdesign on the PATH
DEFAULT_BWDESIGN_CLI=bwdesign
if [[ -n "${TIBCO_HOME:-}" ]]; then
  DEFAULT_BWDESIGN_CLI=$(newest_match "$TIBCO_HOME"/bw/*/bin/bwdesign)
  [[ -n "$DEFAULT_BWDESIGN_CLI" ]] || DEFAULT_BWDESIGN_CLI=bwdesign
fi
# Flogo design CLI: shipped with the newest TIBCO Flogo VS Code extension, otherwise on the PATH
DEFAULT_FDA_CLI=$(newest_match "$HOME"/.vscode/extensions/tibco.flogo-*/bin/flogodesign-cli)
[[ -n "$DEFAULT_FDA_CLI" ]] || DEFAULT_FDA_CLI=flogodesign-cli
# Flogo app build CLI: newest version unpacked in software/, otherwise on the PATH
DEFAULT_FLOGOBUILD_CLI=$(newest_match \
  "$BRIDGE_ROOT_DIR"/software/TIB_flogo-app-build-cli_*/"${FLOGOBUILD_OS}_${FLOGOBUILD_ARCH}"/flogobuild)
[[ -n "$DEFAULT_FLOGOBUILD_CLI" ]] || DEFAULT_FLOGOBUILD_CLI=flogobuild

# API definition used when none is given: the first JSON file in api/
DEFAULT_API_FILE=$(ls "$BRIDGE_ROOT_DIR"/api/*.json 2>/dev/null | head -1 || true)

#################################
# TIBCO Platform defaults (no default profile or dataplane: --deploy and --undeploy need both)
#################################
DEFAULT_TIBCOP_PROFILE=${TIBCOP_PROFILE:-}
DEFAULT_DATAPLANE=${TIBCOP_DATAPLANE:-}
DEFAULT_NAME_PREFIX=${BRIDGE_NAME_PREFIX:-fbbt}
BWCE_VERSION=${BWCE_VERSION:-6.12.0-HF3}
BWCE_BASE_IMAGE_TAG=${BWCE_BASE_IMAGE_TAG:-284-6.12.0-V105-HF-003-al}

#################################
# Timeouts and retries
#################################
BWDESIGN_TIMEOUT=${BWDESIGN_TIMEOUT:-90}
BWDESIGN_ATTEMPTS=${BWDESIGN_ATTEMPTS:-3}
BWDESIGN_SETTLE=${BWDESIGN_SETTLE:-25}
TEST_TIMEOUT=${TEST_TIMEOUT:-120}
DEPLOY_TIMEOUT=${DEPLOY_TIMEOUT:-600}
PLATFORM_TEST_TIMEOUT=${PLATFORM_TEST_TIMEOUT:-300}

#################################
# Bridge contract shared by the design and deploy steps
#################################
# JSON fields of the request ({"user": ...}) and reply ({"message": ...})
REQUEST_FIELD=user
REPLY_FIELD=message
# Flogo app property with the BW6 URL (forward bridge); overridden per platform deployment
FLOGO_BW_URL_PROPERTY=BW.MessageURL
# BW6 module property with the Flogo host (reverse bridge). The docker.substvar profile maps it
# to the FLOGO_HOST environment variable (#FLOGO_HOST#), which the platform deployment sets.
BW_FLOGO_HOST_PROPERTY=FlogoHost
BW_FLOGO_HOST_TOKEN=FLOGO_HOST
BW_PLATFORM_PROFILE=docker.substvar

LINE="-------------------------------------------------------------------------"

convertsecs() {
 # Guard against an unset/invalid timer (would otherwise print epoch seconds)
 if ! [[ "${1}" =~ ^[0-9]+$ ]]; then
   printf "unknown duration (timer not started)\n"
   return 0
 fi
 h=$((${1}/3600))
 m=$(((${1}%3600)/60))
 s=$((${1}%60))
 printf "%02d Hour(s), %02d Minute(s) and %02d Second(s)\n" $h $m $s
}

# step_banner <title>
step_banner() {
  echo "$LINE"
  echo "---------- $1"
  echo "$LINE"
}

# settings_banner <name> <value> [<name> <value>]...
settings_banner() {
  echo "---- Settings: "
  echo "$LINE"
  while [[ $# -gt 1 ]]; do
    printf -- '---- %28s: %s\n' "$1" "$2"
    shift 2
  done
  echo "$LINE"
}

# step_done <start-epoch-seconds> <what was done>
step_done() {
  local runtime=$(($(date +%s) - $1))
  echo "$LINE"
  echo "-- It took $(convertsecs "$runtime") to $2"
  echo "$LINE"
}

die() {
  echo "ERROR: $*" >&2
  exit 1
}

# abs_path <path>: absolute path, relative paths are taken from the current directory.
abs_path() {
  case "$1" in
    /*) printf '%s' "$1" ;;
    *) printf '%s/%s' "$PWD" "$1" ;;
  esac
}

# resolve_cli <path-or-command>: absolute path of a CLI (empty when it cannot be found).
resolve_cli() {
  if [[ "$1" == */* ]]; then
    abs_path "$1"
  else
    command -v "$1" 2>/dev/null || true
  fi
}

# require_cli <label> <path>
# On Apple silicon, macOS stops a native program that is not code-signed when it starts ("Killed: 9").
require_cli() {
  [[ -n "$2" && -x "$2" ]] || die "$1 not found or not executable: ${2:-<empty>}"
  if [[ $(uname -s) == Darwin && $(uname -m) == arm64 ]] && command -v codesign >/dev/null 2>&1 &&
    file -bL "$2" 2>/dev/null | grep -q 'Mach-O.*arm64' &&
    codesign -d "$2" 2>&1 | grep -q 'not signed at all'; then
    die "$1 is not code-signed, so macOS stops it (Killed: 9): $2
Use a signed build (for the Flogo design CLI: the one of the TIBCO Flogo VS Code extension,
$HOME/.vscode/extensions/tibco.flogo-<version>/bin/flogodesign-cli), or sign this one ad hoc: codesign -s - \"$2\""
  fi
}

# require_positive_int <name> <value>
require_positive_int() {
  case "$2" in
    ""|*[!0-9]*|0*) die "$1 must be a positive integer (got: ${2:-<empty>})" ;;
  esac
}

# release_name <prefix> <app>: lowercase DNS name used for the platform app (helm release).
release_name() {
  printf '%s-%s' "$1" "$2" | tr '[:upper:]' '[:lower:]' |
    sed 's/[^a-z0-9-]/-/g; s/--*/-/g; s/^-//; s/-$//'
}

#################################
# API definition
#################################

# validate_api <api-file>
validate_api() {
  [[ -f "$1" ]] || die "API file not found: $1"
  command -v jq >/dev/null 2>&1 || die "jq is required to read the API definition"
  jq -e 'type == "object"' "$1" >/dev/null 2>&1 || die "API file is not a JSON object: $1"
  jq -e 'has("swagger") or has("openapi")' "$1" >/dev/null || die "API file does not appear to be Swagger or OpenAPI JSON: $1"
  jq -e '(.paths | type) == "object"' "$1" >/dev/null || die "API file must contain a JSON paths object: $1"
}

# api_names <api-file>: sets API_BASENAME (file name without extension) and API_NAME (CamelCase).
api_names() {
  API_BASENAME=$(basename "$1")
  API_BASENAME=${API_BASENAME%.*}
  API_NAME=$(printf '%s' "$API_BASENAME" |
    sed 's/[^A-Za-z0-9]/ /g' |
    sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
  API_NAME=$(printf '%s' "$API_NAME" |
    awk '{for (i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)}1' |
    tr -d ' ')
  [[ -n "$API_NAME" ]] || API_NAME=Bridge
}

# bridge_load_api <api-file>: reads the API in the bridge mode BRIDGE_MODE (default auto) and sets
# BRIDGE_MODE (message or generic), API_BASENAME, API_NAME, OPERATIONS, API_ENTRY_PATH (the path the
# test URLs add to the base URL) and FLOGO_BW_URL_PROPERTY.
#   message: the "Hello" demo of the message contract (see parse_api); auto picks it when every
#            operation of the API follows that contract
#   generic: any API; both apps implement the API of generic_api and the bridge app forwards every
#            operation to the same operation of the other app
bridge_load_api() {
  api_names "$1"
  BRIDGE_MODE=${BRIDGE_MODE:-auto}
  case "$BRIDGE_MODE" in
    auto)
      if bridge_is_message_api "$1"; then BRIDGE_MODE=message; else BRIDGE_MODE=generic; fi
      ;;
    message|generic) ;;
    *) die "Invalid bridge mode: $BRIDGE_MODE (expected auto, message or generic)" ;;
  esac
  if [[ $BRIDGE_MODE == message ]]; then
    parse_api "$1"
    API_ENTRY_PATH=$RESOURCE_PATH
    FLOGO_BW_URL_PROPERTY=BW.MessageURL
  else
    generic_api "$1"
    RESOURCE_PATH=""
    API_ENTRY_PATH=""
    FLOGO_BW_URL_PROPERTY=BW.BaseURL
  fi
}

# bridge_is_message_api <api-file>: whether every operation of the API follows the message contract.
bridge_is_message_api() {
  (
    BRIDGE_API_REPORTED=1
    parse_api "$1"
    total=$(jq '[.paths[]? | objects | keys[] | select(test("^(get|put|post|delete|options|head|patch|trace)$"))] | length' "$1")
    [[ ${#OPERATIONS[@]} -eq $total ]] || exit 1
    require_bw_contract service "$1"
    require_bw_contract bridge "$1"
  ) >/dev/null 2>&1
}

# generic_api <api-file>: sets BRIDGE_SPEC_JSON, the Swagger 2.0 API both apps implement (bridge_api in
# api-bridge.jq), BRIDGE_MODEL_JSON, its operations with a sample request and the expected reply
# (bridge_model), and OPERATIONS, one "<METHOD>|<operationId>|<path>" entry per operation.
# Skipped operations are reported once (the orchestrator sets BRIDGE_API_REPORTED for the steps).
generic_api() {
  local api method op_id path
  api=$(jq -c -L "$BRIDGE_SCRIPTS_DIR" 'include "api-bridge"; bridge_api' "$1") ||
    die "Could not read the operations of the API definition: $1"
  if [[ -z "${BRIDGE_API_REPORTED:-}" ]]; then
    jq -r '.skipped[] | "Warning: skipping \(.method) \(.path): \(.reason)"' <<<"$api" >&2
    jq -r '.notes[] | "Note: \(.)"' <<<"$api" >&2
  fi
  BRIDGE_SPEC_JSON=$(jq -c '.spec' <<<"$api")
  BRIDGE_MODEL_JSON=$(jq -c -L "$BRIDGE_SCRIPTS_DIR" 'include "api-bridge"; bridge_model' <<<"$BRIDGE_SPEC_JSON") ||
    die "Could not read the operations of the API definition: $1"
  OPERATIONS=()
  while IFS='|' read -r method op_id path; do
    [[ -z "$method" ]] || OPERATIONS+=("$method|$op_id|$path")
  done < <(jq -r '.[] | "\(.method)|\(.operationId)|\(.path)"' <<<"$BRIDGE_MODEL_JSON")
  [[ ${#OPERATIONS[@]} -gt 0 ]] || die "The API has no operation the bridges can forward: $1"
}

# generic_spec_file <file>: writes BRIDGE_SPEC_JSON (pretty-printed) to <file>.
generic_spec_file() {
  jq . <<<"$BRIDGE_SPEC_JSON" >"$1" || die "Could not write the API definition to $1"
}

# parse_api <api-file>: message mode; sets RESOURCE_PATH and OPERATIONS.
# The bridges cover one resource path: the first path without path parameters that has a bridged
# operation. Every GET, POST, PUT, PATCH and DELETE operation on it is bridged when it carries the
# request field ($REQUEST_FIELD): in the JSON body (POST, PUT, PATCH) or as a query parameter.
# OPERATIONS holds one "<METHOD>|<operationId>|<body|query>" entry per bridged operation, in spec order.
# Skipped operations are reported once (the orchestrator sets BRIDGE_API_REPORTED for the steps).
parse_api() {
  local api_ops path method op_id user_in
  api_names "$1"

  # One "<path>|<METHOD>|<operationId>|<body|query|none|unsupported>" line per operation.
  api_ops=$(jq -r --arg field "$REQUEST_FIELD" '
    . as $root
    | def deref:
        if type == "object" and (.["$ref"] | type) == "string" and (.["$ref"] | startswith("#/"))
        then . as $p | (($root | getpath($p["$ref"] | ltrimstr("#/") | split("/"))) // $p)
        else . end;
    .paths | to_entries[] | .key as $path | (.value // {}) as $item
    | [($item.parameters // [])[] | deref] as $path_params
    | $item | to_entries[]
    | select(.key | test("^(get|put|post|delete|options|head|patch|trace)$"))
    | .key as $method | (.value // {}) as $op
    | ($path_params + [($op.parameters // [])[] | deref]) as $params
    | (if ($method | test("^(head|options|trace)$")) then "unsupported"
       elif ($method | test("^(post|put|patch)$"))
         and ($op.requestBody != null or any($params[]; .in? == "body")) then "body"
       elif any($params[]; .in? == "query" and .name? == $field) then "query"
       else "none" end) as $user_in
    | [$path, ($method | ascii_upcase), ($op.operationId // ""), $user_in] | join("|")
  ' "$1") || die "Could not read the operations of the API definition: $1"

  RESOURCE_PATH=$(awk -F'|' '$1 !~ /\{/ && ($4 == "body" || $4 == "query") { print $1; exit }' <<<"$api_ops")
  [[ -n "$RESOURCE_PATH" ]] ||
    die "No path without path parameters has a GET, POST, PUT, PATCH or DELETE operation with \"$REQUEST_FIELD\" in a JSON body or a query parameter: $1"
  OPERATIONS=()
  while IFS='|' read -r path method op_id user_in; do
    [[ "$path" == "$RESOURCE_PATH" ]] || continue
    case "$user_in" in
      body|query) OPERATIONS+=("$method|$op_id|$user_in") ;;
      unsupported)
        [[ -n "${BRIDGE_API_REPORTED:-}" ]] ||
          echo "Warning: skipping $method $path: the bridges cover GET, POST, PUT, PATCH and DELETE" >&2
        ;;
      *)
        [[ -n "${BRIDGE_API_REPORTED:-}" ]] ||
          echo "Warning: skipping $method $path: \"$REQUEST_FIELD\" is neither in a JSON body (POST, PUT, PATCH) nor a query parameter" >&2
        ;;
    esac
  done <<<"$api_ops"
  if [[ -z "${BRIDGE_API_REPORTED:-}" ]] && [[ $(awk -F'|' '{ print $1 }' <<<"$api_ops" | sort -u | wc -l) -gt 1 ]]; then
    echo "Note: only $RESOURCE_PATH is bridged; the other paths of the API keep the generated skeleton" >&2
  fi
  case "$RESOURCE_PATH" in
    /*) ;;
    *) RESOURCE_PATH="/$RESOURCE_PATH" ;;
  esac
}

# api_operations_text: the bridged operations, e.g. "GET (user in query), POST (user in body)" or, in
# generic mode, "GET /pets, POST /pets".
api_operations_text() {
  local entry method op_id user_in text=""
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id user_in <<<"$entry"
    if [[ ${BRIDGE_MODE:-message} == generic ]]; then
      text="${text:+$text, }$method $user_in"
    else
      text="${text:+$text, }$method ($REQUEST_FIELD in $user_in)"
    fi
  done
  printf '%s' "$text"
}

# api_bridged_text: what the bridges cover, for the banners.
api_bridged_text() {
  if [[ ${BRIDGE_MODE:-message} == generic ]]; then
    printf 'generic mode, %s operation(s): %s' "${#OPERATIONS[@]}" "$(api_operations_text)"
  else
    printf 'message mode, %s: %s' "$RESOURCE_PATH" "$(api_operations_text)"
  fi
}

# require_bw_contract <service|bridge> <api-file>: stops before bwdesign runs when the BW6 app cannot be
# designed, because bwdesign fails late ("Node [...] not found in Target Model!") on a field the schema lacks.
# The BW6 service app writes "message" into the reply; the BW6 bridge app writes "user" into the request.
require_bw_contract() {
  local entry method op_id user_in problem problems=""
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id user_in <<<"$entry"
    problem=$(jq -r --arg path "${RESOURCE_PATH#/}" --arg method "$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')" \
      --arg role "$1" --arg user_in "$user_in" --arg request "$REQUEST_FIELD" --arg reply "$REPLY_FIELD" '
      . as $root
      | def deref:
          if type == "object" and (.["$ref"] | type) == "string" and (.["$ref"] | startswith("#/"))
          then . as $p | (($root | getpath($p["$ref"] | ltrimstr("#/") | split("/"))) // $p)
          else . end;
        def has_field($f):
          deref | (((.properties // {}) | has($f)) or any((.allOf // [])[]; has_field($f)));
        def json_schema:
          deref | if .schema != null then .schema
          else [(.content // {}) | to_entries[] | select(.key | test("json")) | .value.schema] | first end;
      (.paths | to_entries[] | select((.key | ltrimstr("/")) == $path) | .value) as $item
      | $item[$method] as $op
      | ([($item.parameters // [])[] | deref] + [($op.parameters // [])[] | deref]) as $params
      | ([$params[] | select(.in? == "body") | json_schema] + [($op.requestBody // empty) | json_schema]
         | map(select(. != null))) as $bodies
      | ([($op.responses // {}) | to_entries[] | select(.key | test("^2")) | .value | json_schema]
         | map(select(. != null))) as $replies
      | [ (if $role == "bridge" and $user_in == "body" and (any($bodies[]; has_field($request)) | not)
           then "the request body has no \"\($request)\" field" else empty end),
          (if $role == "service" and (any($replies[]; has_field($reply)) | not)
           then "the reply has no \"\($reply)\" field" else empty end) ]
      | join(", ")
    ' "$2") || die "Could not read the operations of the API definition: $2"
    [[ -z "$problem" ]] || problems+=$'\n'"  $method $RESOURCE_PATH: $problem"
  done
  [[ -z "$problems" ]] && return 0
  if [[ $1 == service ]]; then
    problem="The BW6 app replies {\"$REPLY_FIELD\": \"...\"}"
  else
    problem="The BW6 app sends {\"$REQUEST_FIELD\": \"...\"} to the Flogo app"
  fi
  die "The API does not follow the bridge contract, so the BW6 app cannot be designed:$problems
$problem, and the API has no such field. To design only the Flogo app, run with --only flogo."
}

# op_word <METHOD>: capitalized method name (GET -> Get), used in activity names.
op_word() {
  printf '%s%s' "$(printf '%s' "${1:0:1}" | tr '[:lower:]' '[:upper:]')" \
    "$(printf '%s' "${1:1}" | tr '[:upper:]' '[:lower:]')"
}

#################################
# Flogo design (FDA)
#################################

# fda_trigger_id <flogo-file>: id of the first trigger.
fda_trigger_id() {
  awk '
    /"triggers"[[:space:]]*:/ { in_triggers=1 }
    in_triggers && /"id"[[:space:]]*:/ {
      sub(/.*"id"[[:space:]]*:[[:space:]]*"/, "")
      sub(/".*/, "")
      print
      exit
    }
  ' "$1"
}

# fda_flow_name <flogo-file> <METHOD> <path>: flow of the REST trigger handler for that operation.
fda_flow_name() {
  jq -r --arg method "$2" --arg path "$3" '
    [.triggers[]?.handlers[]?
      | select(((.settings.Method // "") | ascii_upcase) == $method and .settings.Path == $path)
      | .action.settings.flowURI // empty][0] // empty | sub("^res://flow:"; "")' "$1"
}

# fda_query_input <fda> <flogo-file> <trigger> <flow> <query-parameter>
# Fixes the query parameters of the handler (fda_handler_query_schema). create-api-skeleton also gives
# the flow of an operation without a body no input, although the handler maps the query parameters to
# it; declare them as $flow.queryParams.<name>.
fda_query_input() {
  fda_handler_query_schema "$@"
  "$1" -f "$2" set-mapping-schema "$4.input" --json-schema \
    "$(jq -cn --argjson handler "$FDA_QUERY_SCHEMA" '{type: "object", properties: {queryParams: ($handler.value | fromjson)}}')"
}

# fda_handler_query_schema <fda> <flogo-file> <trigger> <flow> [query-parameter]
# create-api-skeleton writes the query parameter list of the handler as its schema value, which the
# REST trigger cannot read, so $.queryParams stays empty: the designer keeps the list in fe_metadata
# and a JSON schema in value. Rebuilds the schema (adding the parameter when it is missing) and sets
# FDA_QUERY_SCHEMA to it.
fda_handler_query_schema() {
  local fda=$1 file=$2 trigger=$3 flow=$4 param=${5:-} handler params handler_schema
  handler=$(jq -r --arg uri "res://flow:$flow" \
    '[.triggers[]?.handlers[]? | select(.action.settings.flowURI == $uri) | .name // empty][0] // empty' "$file")
  [[ -n "$handler" ]] || die "No REST trigger handler for the flow $flow in $file"
  params=$(jq -r --arg handler "$handler" \
    '[.triggers[]?.handlers[]? | select(.name == $handler) | .schemas.output.queryParams.fe_metadata // empty][0] // empty' "$file")
  handler_schema=$(jq -cn --arg params "$params" --arg param "$param" '
    ((try ($params | fromjson) catch []) | if type == "array" then . else [] end) as $list
    | (if $param == "" or any($list[]; .parameterName? == $param) then $list
       else $list + [{parameterName: $param, type: "string", repeating: "false", required: "true"}] end) as $list
    | {type: "json",
       value: ({type: "object",
                properties: ($list | map({key: .parameterName,
                  value: (if .repeating == "true" then {type: "array", items: {type: .type}} else {type: .type} end)})
                  | from_entries),
                required: [$list[] | select(.required == "true") | .parameterName]} | tojson),
       fe_metadata: ($list | tojson)}')
  "$fda" -f "$file" set-attribute handler "$trigger.$handler.schemas.output.queryParams" "" --force \
    --jsonValue "$handler_schema"
  FDA_QUERY_SCHEMA=$handler_schema
}

# fda_order_and_format <fda> <flogo-file> <flow> <layout> "<creation order>" "<link order>"
# create-activity appends and links after the last activity, so the skeleton's
# ConfigureHTTPResponse/Return come first; relink the activities in link order and format the flow.
fda_order_and_format() {
  local fda=$1 file=$2 flow=$3 layout=$4 i
  local -a creation link
  read -r -a creation <<<"$5"
  read -r -a link <<<"$6"
  for ((i = 1; i < ${#creation[@]}; i++)); do
    "$fda" -f "$file" remove-link "$flow" "${creation[$((i - 1))]}" "${creation[$i]}"
  done
  for ((i = 1; i < ${#link[@]}; i++)); do
    "$fda" -f "$file" create-link "$flow" "${link[$((i - 1))]}" "${link[$i]}"
  done

  "$fda" -f "$file" format-flow "$flow" "$layout"
  # FDA places activities in creation order for every layout except dagre.
  # Hand the computed slots (base64 flow fe_metadata) to the activities in link order.
  if [[ $layout != dagre ]]; then
    local layout_json positions="" xy
    layout_json=$(jq -r --arg id "flow:$flow" \
      '[.resources[]? | select(.id == $id) | .data.fe_metadata // empty][0] // empty' "$file" 2>/dev/null || true)
    layout_json=$(printf '%s' "$layout_json" | base64 -d 2>/dev/null ||
      printf '%s' "$layout_json" | base64 -D 2>/dev/null || true)
    for ((i = 0; i < ${#creation[@]}; i++)); do
      xy=$(printf '%s' "$layout_json" | sed -nE 's/.*"'"${creation[$i]}"'":[[:space:]]*\{[[:space:]]*"x":[[:space:]]*(-?[0-9.]+)[[:space:]]*,[[:space:]]*"y":[[:space:]]*(-?[0-9.]+)[[:space:]]*\}.*/"x":\1,"y":\2/p')
      if [[ -z "$xy" ]]; then
        positions=""
        break
      fi
      positions="$positions${positions:+,}\"${link[$i]}\":{$xy}"
    done
    if [[ -n "$positions" ]]; then
      "$fda" -f "$file" set-attribute flow "$flow.fe_metadata" \
        "$(printf '{%s}' "$positions" | base64 | tr -d '\n')"
    else
      echo "Warning: could not read the $layout layout; activities keep FDA's creation-order positions" >&2
    fi
  fi
}

# fda_http_reply <fda> <flogo-file> <flow> <trigger> <reply-field> <mapping-expression>
# Maps the HTTP 200 reply body (same schema the designer derives from the trigger's 200 response).
fda_http_reply() {
  local fda=$1 file=$2 flow=$3 trigger=$4 field=$5 expr=$6 schema
  schema="{\"type\":\"object\",\"properties\":{\"body\":{\"type\":\"object\",\"properties\":{\"$field\":{\"type\":\"string\"}},\"required\":[\"$field\"]}}}"
  "$fda" -f "$file" set-attribute activity "$flow.ConfigureHTTPResponse.input.trigger" "$trigger"
  "$fda" -f "$file" set-attribute activity "$flow.ConfigureHTTPResponse.input.responsecode" "200"
  "$fda" -f "$file" set-mapping-schema "$flow.ConfigureHTTPResponse.input" --field input --json-schema "$schema"
  "$fda" -f "$file" set-mapping-schema "$flow.ConfigureHTTPResponse.output" --field response --json-schema "$schema"
  "$fda" -f "$file" make-mapping "$flow.ConfigureHTTPResponse.input.input.mapping.body.$field" "$expr"
}

# generic_operation <index> <jq-filter> [jq-options]: the filter applied to an operation of BRIDGE_MODEL_JSON.
generic_operation() {
  local i=$1 filter=$2
  shift 2
  jq -c --argjson i "$i" "$@" ".[\$i] | $filter" <<<"$BRIDGE_MODEL_JSON"
}

# fda_generic_input <fda> <flogo-file> <trigger> <flow> <index>
# Declares the flow input of a generic operation: $flow.body, $flow.pathParams and $flow.queryParams
# (create-api-skeleton leaves parts of it out, e.g. the body of an operation with path parameters).
fda_generic_input() {
  local fda=$1 file=$2 trigger=$3 flow=$4 query_schema=null input
  if [[ $(generic_operation "$5" 'any(.params[]; .in == "query")') == true ]]; then
    fda_handler_query_schema "$fda" "$file" "$trigger" "$flow"
    query_schema=$FDA_QUERY_SCHEMA
  fi
  input=$(jq -cn --argjson op "$(generic_operation "$5" .)" --argjson query "$query_schema" '
    [$op.params[] | select(.in == "path")] as $path
    | {type: "object",
       properties: ({}
         + (if $op.body != null then {body: $op.body.inline} else {} end)
         + (if ($path | length) > 0 then
              {pathParams: {type: "object",
                            properties: ($path | map({key: .name, value: {type: "string"}}) | from_entries),
                            required: [$path[].name]}}
            else {} end)
         + (if $query != null then {queryParams: ($query.value | fromjson)} else {} end))}')
  if [[ $(jq '.properties | length' <<<"$input") -gt 0 ]]; then
    "$fda" -f "$file" set-mapping-schema "$flow.input" --json-schema "$input"
  fi
}

# generic_log_expression <index> <text>: mapping expression that logs <text> and the request.
generic_log_expression() {
  generic_operation "$1" '
    [($text | tojson)]
    + (if any(.params[]; .in == "path") then ["\" pathParams: \"", "coerce.toString($flow.pathParams)"] else [] end)
    + (if any(.params[]; .in == "query") then ["\" queryParams: \"", "coerce.toString($flow.queryParams)"] else [] end)
    + (if .body != null then ["\" body: \"", "coerce.toString($flow.body)"] else [] end)
    | if length == 1 then "=\(.[0])" else "=string.concat(\(join(", ")))" end' --arg text "$2" | jq -r .
}

# generic_path_params_schema <index>: the pathParams schema of a REST Invoke for the operation, as the
# designer derives it from the API spec: a JSON schema (value) and the parameter list (fe_metadata).
generic_path_params_schema() {
  generic_operation "$1" '
    [.params[] | select(.in == "path")
     | {parameterName: .name,
        type: (if (.type | IN("integer", "long", "number")) then "number" elif .type == "boolean" then "boolean" else "string" end),
        required: true}] as $list
    | {type: "json",
       value: ({type: "object", properties: ($list | map({key: .parameterName, value: {type}}) | from_entries),
                required: [$list[].parameterName]} | tojson),
       fe_metadata: ($list | tojson)}'
}

# fda_generic_reply <fda> <flogo-file> <flow> <trigger> <reply-schema|null> [make-mapping value and flags]
# HTTP 200 reply of a generic operation: the body is mapped with the remaining arguments, or empty
# when the operation has no reply schema.
fda_generic_reply() {
  local fda=$1 file=$2 flow=$3 trigger=$4 schema=$5
  shift 5
  "$fda" -f "$file" set-attribute activity "$flow.ConfigureHTTPResponse.input.trigger" "$trigger"
  "$fda" -f "$file" set-attribute activity "$flow.ConfigureHTTPResponse.input.responsecode" "200"
  if [[ "$schema" == null ]]; then
    # Without a body the trigger answers {}, which a BW6 REST reference rejects for an operation
    # without a reply schema (it expects no body); an empty string sends no body.
    schema='{"type":"string"}'
    set -- '=""'
  fi
  schema=$(jq -cn --argjson body "$schema" '{type: "object", properties: {body: $body}}')
  "$fda" -f "$file" set-mapping-schema "$flow.ConfigureHTTPResponse.input" --field input --json-schema "$schema"
  "$fda" -f "$file" set-mapping-schema "$flow.ConfigureHTTPResponse.output" --field response --json-schema "$schema"
  "$fda" -f "$file" make-mapping "$flow.ConfigureHTTPResponse.input.input.mapping.body" "$@"
}

#################################
# BW6 design (bwdesign) - needs BW_BIN_DIR and BW_WORKSPACE
#################################

# bw_bin_dir <bwdesign-cli>
bw_bin_dir() {
  (cd "$(dirname "$1")" && pwd)
}

kill_tree() {
  local child
  for child in $(pgrep -P "$1" 2>/dev/null); do
    kill_tree "$child"
  done
  kill -9 "$1" 2>/dev/null || true
}

# run_bwdesign <command> [delay-seconds]
# Each bwdesign session can deadlock (EMF transaction vs. Eclipse auto-build job, which
# bwdesign always re-enables), so hung sessions are killed and retried. A retry holds the
# command back for BWDESIGN_SETTLE seconds so the startup build finishes first; pass a
# delay for commands that always deadlock.
run_bwdesign() {
  local cmd_file log_file pid elapsed limit delay=${2:-0} attempt=1
  cmd_file=$(mktemp "${TMPDIR:-/tmp}/bwdesign-cmd.XXXXXX")
  log_file=$(mktemp "${TMPDIR:-/tmp}/bwdesign-log.XXXXXX")
  printf '%s\nexit\n' "$1" >"$cmd_file"
  while :; do
    # bwdesign must run from its bin directory.
    { sleep "$delay"; cat "$cmd_file"; } |
      (cd "$BW_BIN_DIR" && exec ./bwdesign -data "$BW_WORKSPACE" -silent) >"$log_file" 2>&1 &
    pid=$!
    elapsed=0
    limit=$((BWDESIGN_TIMEOUT + delay))
    while kill -0 "$pid" 2>/dev/null && [[ $elapsed -lt $limit ]]; do
      sleep 1
      elapsed=$((elapsed + 1))
    done
    if ! kill -0 "$pid" 2>/dev/null; then
      wait "$pid" 2>/dev/null || true
      break
    fi
    kill_tree "$pid"
    wait "$pid" 2>/dev/null || true
    if [[ $attempt -ge $BWDESIGN_ATTEMPTS ]]; then
      rm -f "$cmd_file" "$log_file"
      echo "bwdesign did not finish within ${limit}s after $attempt attempts: $1" >&2
      return 1
    fi
    attempt=$((attempt + 1))
    delay=$BWDESIGN_SETTLE
    echo "bwdesign hung for ${limit}s; retrying after a ${delay}s settle (attempt $attempt/$BWDESIGN_ATTEMPTS): $1" >&2
  done
  sed 's/\x1b\[[0-9;]*m//g' "$log_file"
  rm -f "$cmd_file" "$log_file"
}

# bw_pick_operations <bwp>: the operation of every onMessage branch of the pick, in document order
# (the diagram refers to branch K as @messages.K).
bw_pick_operations() {
  awk '
    /<bpws:onMessage([[:space:]>]|$)/ { tag = ""; in_tag = 1 }
    in_tag {
      tag = tag " " $0
      if ($0 ~ />/) {
        in_tag = 0
        op = ""
        if (match(tag, /[[:space:]]operation="[^"]*"/)) {
          op = substr(tag, RSTART, RLENGTH)
          sub(/^[[:space:]]operation="/, "", op)
          sub(/"$/, "", op)
        }
        print op
      }
    }
  ' "$1"
}

# bw_branch_activities <bwp> <K>: "<kind> <name>" of every activity in the flow of onMessage branch K
# (0-based, see bw_pick_operations), in document order (the diagram refers to them by position).
# kind: start, end, reply, invoke or other.
bw_branch_activities() {
  awk -v k="$2" '
    function attr(t, a,   v) {
      if (!match(t, "[[:space:]]" a "=\"[^\"]*\"")) return ""
      v = substr(t, RSTART, RLENGTH)
      sub(/^[[:space:]][^=]*="/, "", v)
      sub(/"$/, "", v)
      return v
    }
    !branch && /<bpws:onMessage([[:space:]>]|$)/ { in_mtag = 1 }
    in_mtag {
      if ($0 ~ />/) {
        in_mtag = 0
        if (n++ == k) branch = 1
      }
      next
    }
    branch && !in_flow && /<bpws:flow([[:space:]>]|$)/ { in_flow = 1; next }
    in_flow && /<\/bpws:flow>/ { exit }
    in_flow && /<bpws:(empty|reply|invoke|extensionActivity|assign|throw|scope|flow|pick|if|while|forEach|repeatUntil|sequence)([[:space:]>]|$)/ {
      tag = ""; in_tag = 1
    }
    in_flow && in_tag {
      tag = tag " " $0
      if ($0 ~ />/) {
        in_tag = 0
        kind = "other"
        if (tag ~ /<bpws:reply/) kind = "reply"
        else if (tag ~ /<bpws:invoke/) kind = "invoke"
        else if (attr(tag, "tibex:constructor") == "onMessageStart") kind = "start"
        else if (attr(tag, "tibex:constructor") == "onMessageEnd") kind = "end"
        name = attr(tag, "name")
        print kind, (name == "" ? "?" : name)
      }
    }
  ' "$1"
}

# bw_api_copy <api-file> <destination>: the API definition without the operations of
# RESOURCE_PATH that are not bridged. createSwaggerOperation -s only supports -all, and a
# branch nobody wires would never reply.
bw_api_copy() {
  local entry method op_id user_in keep=""
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id user_in <<<"$entry"
    keep="$keep${keep:+,}\"$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')\""
  done
  jq --arg path "$RESOURCE_PATH" --argjson keep "[$keep]" '
    (.paths | keys[] | select(. == $path or ("/" + .) == $path)) as $key
    | .paths[$key] |= with_entries(select(
        (.key | test("^(get|put|post|delete|options|head|patch|trace)$") | not)
        or (.key as $m | $keep | index($m))))
  ' "$1" >"$2" || die "Could not copy the API definition to $2"
}

# bw_invokes <bwp>: "<operation> <name>" of every invoke activity, in document order.
bw_invokes() {
  awk '
    function attr(t, a,   v) {
      if (!match(t, "[[:space:]]" a "=\"[^\"]*\"")) return ""
      v = substr(t, RSTART, RLENGTH)
      sub(/^[[:space:]][^=]*="/, "", v)
      sub(/"$/, "", v)
      return v
    }
    /<bpws:invoke([[:space:]>]|$)/ { tag = ""; in_tag = 1 }
    in_tag {
      tag = tag " " $0
      if ($0 ~ />/) { in_tag = 0; print attr(tag, "operation"), attr(tag, "name") }
    }
  ' "$1"
}

# bw_check_workspace_lock <bwdesign output>
bw_check_workspace_lock() {
  if grep -q "Workspace .* is currently in use by another application" <<<"$1"; then
    die "BW workspace is locked. Close Business Studio or use the BW Studio MCP server."
  fi
}

# run_bwdesign_checked <command> [delay-seconds]: fails on [ERROR] output.
run_bwdesign_checked() {
  local output
  output=$(run_bwdesign "$@")
  printf '%s\n' "$output"
  bw_check_workspace_lock "$output"
  if grep -q '\[ERROR\]' <<<"$output"; then
    if [[ "$1" == *$'\n'* ]]; then
      die "bwdesign session failed (see the [ERROR] above) running: $(printf '%s' "$1" | tr '\n' ';' | sed 's/;/; /g')"
    fi
    die "bwdesign command failed: $1"
  fi
}

# bw_validate_module <module>
bw_validate_module() {
  local output
  echo "Validating BW6 module $1"
  output=$(run_bwdesign "system:validate $1")
  [[ -z "$output" ]] || echo "$output"
  bw_check_workspace_lock "$output"
  if grep -Eq 'TIBCO-BW-[A-Z-]*VALIDATION-|\[ERROR\]' <<<"$output"; then
    die "BW6 validation failed. The BW project was generated, but is not yet a valid runnable bridge."
  fi
  echo "BW6 validation passed"
}

# bw_require_capabilities <MANIFEST.MF> <capability>...
# bwdesign never runs Business Studio's ManifestBuilder, so the module lacks the capabilities
# it uses and the AppNode fails with TIBCO-BW-FRWK-600041 "Promoted service [...] interface
# is null". Declare them like Business Studio does.
bw_require_capabilities() {
  local manifest=$1 i
  shift
  local -a capabilities=("$@")
  grep -q '^Require-Capability:' "$manifest" && return 0
  [[ -z "$(tail -c1 "$manifest")" ]] || echo >>"$manifest"
  for ((i = 0; i < ${#capabilities[@]}; i++)); do
    if [[ $i -eq 0 ]]; then
      printf 'Require-Capability: %s' "${capabilities[$i]}" >>"$manifest"
    else
      printf ',\n %s' "${capabilities[$i]}" >>"$manifest"
    fi
  done
  echo >>"$manifest"
}

# detect_bw_studio <bw-bin-dir>: Business Studio launcher (empty when not found).
detect_bw_studio() {
  local studio_home candidate
  studio_home=$(sed -n 's/^tibco\.env\.STUDIO_HOME=//p' "$1/bwdesign.tra" 2>/dev/null |
    tr -d '\r' | head -1 || true)
  [[ -n "$studio_home" ]] || return 0
  for candidate in "$studio_home/../MacOS/TIBCOBusinessStudio" "$studio_home/TIBCOBusinessStudio"; do
    if [[ -f "$candidate" && -x "$candidate" ]]; then
      printf '%s/%s' "$(cd "$(dirname "$candidate")" && pwd)" "$(basename "$candidate")"
      return 0
    fi
  done
}

#################################
# Local test (bwadmin, curl) - run_bwadmin needs BW_BIN_DIR
#################################

run_bwadmin() {
  local cmd_file output
  cmd_file=$(mktemp "${TMPDIR:-/tmp}/bwadmin-cmd.XXXXXX")
  printf '%s\n' "$@" >"$cmd_file"
  output=$(cd "$BW_BIN_DIR" && ./bwadmin -f "$cmd_file" 2>&1 |
    sed 's/\x1b\[[0-9;]*m//g' | grep -v '^[[:space:]]*$' |
    grep -v '^TIBCO ActiveMatrix BusinessWorks version' || true)
  rm -f "$cmd_file"
  printf '%s\n' "$output"
}

port_in_use() {
  (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null
}

# bridge_request_url <body|query> <url> <user>: the URL, with ?<request-field>=<user> for a query operation.
bridge_request_url() {
  if [[ $1 == query ]]; then
    printf '%s?%s=%s' "$2" "$REQUEST_FIELD" "$(jq -rn --arg v "$3" '$v | @uri')"
  else
    printf '%s' "$2"
  fi
}

# bridge_request_body <user>: the JSON request body {"<request-field>": "<user>"}.
bridge_request_body() {
  jq -cn --arg field "$REQUEST_FIELD" --arg user "$1" '{($field): $user}'
}

# bridge_curl_command <METHOD> <body|query> <url> <user>: the curl command line of a bridge call.
bridge_curl_command() {
  local url
  url=$(bridge_request_url "$2" "$3" "$4")
  if [[ $2 == body ]]; then
    printf "curl -s -X %s '%s' -H 'Content-Type: application/json' -d '%s'" "$1" "$url" "$(bridge_request_body "$4")"
  else
    printf "curl -s -X %s '%s'" "$1" "$url"
  fi
}

# bridge_call <METHOD> <body|query> <url> <user> <max-seconds>: prints the reply and, on its own last
# line, the HTTP status.
bridge_call() {
  local url
  url=$(bridge_request_url "$2" "$3" "$4")
  if [[ $2 == body ]]; then
    curl -s -m "$5" -w '\n%{http_code}' -X "$1" "$url" -H 'Content-Type: application/json' \
      -d "$(bridge_request_body "$4")" || true
  else
    curl -s -m "$5" -w '\n%{http_code}' -X "$1" "$url" || true
  fi
}

# wait_for_reply <METHOD> <body|query> <url> <user> <timeout-seconds> [pid]
# Calls the operation until HTTP 200; gives up after the timeout or when the optional PID exits.
wait_for_reply() {
  local elapsed=0 response
  while [[ $elapsed -lt $5 ]]; do
    if [[ -n "${6:-}" ]] && ! kill -0 "$6" 2>/dev/null; then
      return 1
    fi
    response=$(bridge_call "$1" "$2" "$3" "$4" 10)
    [[ "${response##*$'\n'}" == 200 ]] && return 0
    sleep 2
    elapsed=$((elapsed + 2))
  done
  return 1
}

# wait_for_api <url> <user> <timeout-seconds> [pid]: wait_for_reply for the first bridged operation.
# In generic mode <url> is the base URL and <user> is not used.
wait_for_api() {
  local method op_id user_in elapsed=0 response
  if [[ ${BRIDGE_MODE:-message} == generic ]]; then
    while [[ $elapsed -lt $3 ]]; do
      if [[ -n "${4:-}" ]] && ! kill -0 "$4" 2>/dev/null; then
        return 1
      fi
      response=$(generic_call 0 "$1" 10)
      [[ "${response##*$'\n'}" == 200 ]] && return 0
      sleep 2
      elapsed=$((elapsed + 2))
    done
    return 1
  fi
  IFS='|' read -r method op_id user_in <<<"${OPERATIONS[0]}"
  wait_for_reply "$method" "$user_in" "$1" "$2" "$3" "${4:-}"
}

# generic_request <index>: method, URL path and JSON body (empty without a body) of a generic
# operation, one per line.
generic_request() {
  jq -r --argjson i "$1" '.[$i] | .method, .url,
    (if .body == null then ""
     elif .body.sample == null then (if .body.inline.type == "array" then [] else {} end) | tojson
     else .body.sample | tojson end)' \
    <<<"$BRIDGE_MODEL_JSON"
}

# generic_call <index> <base-url> <max-seconds>: prints the reply and, on its own last line, the HTTP status.
generic_call() {
  local method path body
  { read -r method; read -r path; read -r body; } < <(generic_request "$1")
  if [[ -n "$body" ]]; then
    curl -s -m "$3" -w '\n%{http_code}' -X "$method" "$2$path" -H 'Content-Type: application/json' -d "$body" || true
  else
    curl -s -m "$3" -w '\n%{http_code}' -X "$method" "$2$path" || true
  fi
}

# generic_curl_command <index> <base-url>: the curl command line of a generic operation.
generic_curl_command() {
  local method path body
  { read -r method; read -r path; read -r body; } < <(generic_request "$1")
  if [[ -n "$body" ]]; then
    printf "curl -s -X %s '%s' -H 'Content-Type: application/json' -d '%s'" "$method" "$2$path" \
      "$(printf '%s' "$body" | sed "s/'/'\\\\''/g")"
  else
    printf "curl -s -X %s '%s'" "$method" "$2$path"
  fi
}

# generic_check <label> <index> <base-url>: one call of a generic operation; HTTP 200 and, when the
# operation has a reply schema, a reply that contains the expected reply (the request body for an echo,
# otherwise the sample reply of the called app).
generic_check() {
  local response code reply expected
  response=$(generic_call "$2" "$3" 30)
  code=${response##*$'\n'}
  reply=${response%$'\n'*}
  expected=$(jq -c --argjson i "$2" '.[$i].expected' <<<"$BRIDGE_MODEL_JSON")
  echo
  echo "$1"
  echo "  $(generic_curl_command "$2" "$3")"
  echo "  HTTP $code $reply"
  if [[ "$code" != 200 ]]; then
    echo "End-to-end test failed: expected HTTP 200" >&2
    return 1
  fi
  if [[ "$expected" != null ]] &&
    ! jq -R -s -e --argjson expected "$expected" '(try fromjson catch .) | contains($expected)' \
      <<<"$reply" >/dev/null 2>&1; then
    echo "End-to-end test failed: expected a reply with $expected" >&2
    return 1
  fi
  echo "End-to-end test passed"
}

# call_and_check <label> <METHOD> <body|query> <url> <user> <expected-text>
# One call; prints and checks the reply.
call_and_check() {
  local response code reply
  response=$(bridge_call "$2" "$3" "$4" "$5" 30)
  code=${response##*$'\n'}
  reply=${response%$'\n'*}
  echo
  echo "$1"
  echo "  $(bridge_curl_command "$2" "$3" "$4" "$5")"
  echo "  HTTP $code $reply"
  if [[ "$code" != 200 || "$reply" != *"$6"* ]]; then
    echo "End-to-end test failed: expected HTTP 200 with \"$6\"" >&2
    return 1
  fi
  echo "End-to-end test passed"
}

# test_request_text <user> / test_reply_text <expected-text>: what the tests send and expect, for the banners.
test_request_text() {
  if [[ ${BRIDGE_MODE:-message} == generic ]]; then
    echo "a sample request per operation (parameters and body from the API)"
  else
    echo "$REQUEST_FIELD=$1"
  fi
}

test_reply_text() {
  if [[ ${BRIDGE_MODE:-message} == generic ]]; then
    echo "HTTP 200 with the request body (echo) or the sample reply of the called app"
  else
    echo "$1"
  fi
}

# check_operations <label> <url> <user> <expected-text>: call_and_check for every bridged operation.
# In generic mode <url> is the base URL, and generic_check checks each operation.
check_operations() {
  local entry method op_id user_in failed=0 i=0
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id user_in <<<"$entry"
    if [[ ${BRIDGE_MODE:-message} == generic ]]; then
      generic_check "$1 [$method $user_in]" "$i" "$2" || failed=$((failed + 1))
    else
      call_and_check "$1 [$method $RESOURCE_PATH]" "$method" "$user_in" "$2" "$3" "$4" || failed=$((failed + 1))
    fi
    i=$((i + 1))
  done
  echo
  if [[ $failed -gt 0 ]]; then
    echo "$failed of ${#OPERATIONS[@]} operation(s) failed" >&2
    return 1
  fi
  echo "All ${#OPERATIONS[@]} operation(s) passed: $(api_operations_text)"
}

#################################
# TIBCO Platform (tibcop, jq, yq)
#################################

require_platform_tools() {
  local tool
  for tool in tibcop jq yq curl; do
    command -v "$tool" >/dev/null 2>&1 || die "$tool is required for the TIBCO Platform steps"
  done
}

# tp_json <tibcop command and flags>: prints the --json output; fails on an error status.
tp_json() {
  local output
  if ! output=$(tibcop "$@" --json 2>/dev/null); then
    echo "tibcop $1 failed: $output" >&2
    return 1
  fi
  if jq -e 'type == "object" and .status == "error"' >/dev/null 2>&1 <<<"$output"; then
    echo "tibcop $1 failed: $output" >&2
    return 1
  fi
  printf '%s\n' "$output"
}

# tp_find_app <profile> <dataplane> <release-name> <FLOGO|BWCE>: prints "<appId> <namespace>".
tp_find_app() {
  local apps
  apps=$(tp_json tplatform:list-apps --profile "$1" --dataplane-name "$2") || return 1
  jq -r --arg name "$3" --arg cap "$4" \
    '[.response[]? | select(.app_name == $name and .capability_id == $cap)][0] // empty
      | "\(.app_id) \(.app_namespace)"' <<<"$apps"
}

# tp_ingress <profile> <dataplane> <FLOGO|BWCE>: prints "<fqdn> <ingress-class> <ingress-controller>".
tp_ingress() {
  local instances
  instances=$(tp_json tplatform:list-resource-instances --profile "$1" --dataplane-name "$2") || return 1
  jq -r --arg cap "$3" '[.[] | select(.type == "INGRESS_CONTROLLER")
      | select(any(."linked-capabilities"[]?; .capability == $cap))][0] // empty
      | ."instance-details" | "\(.fqdn) \(."ingress-class-name") \(."ingress-controller")"' <<<"$instances"
}

# tp_ensure_bwce_version <profile> <dataplane> <bwce-version> <base-image-tag>
# A new dataplane has no BW6 runtime version, and bwce:create-build then fails with "base deployment
# '<version>' not found"; provision the version when it is missing.
tp_ensure_bwce_version() {
  local versions
  versions=$(tibcop bwce:list-bwceversions --profile "$1" --dataplane-name "$2" --json 2>/dev/null || true)
  if ! jq -e --arg version "$3" 'any(.buildtypeCatalog[]?; .buildtypeTag == $version)' >/dev/null 2>&1 <<<"$versions"; then
    echo "BW6 runtime $3 is not provisioned on $2; provisioning it"
    tp_json bwce:provision-bwceversion --version "$3" --profile "$1" --dataplane-name "$2" >/dev/null || return 1
    versions=$(tibcop bwce:list-bwceversions --profile "$1" --dataplane-name "$2" --json 2>/dev/null || true)
  fi
  jq -e --arg version "$3" --arg tag "$4" \
    'any(.buildtypeCatalog[]?; .buildtypeTag == $version and any(.baseImages[]?; .imageTag == $tag))' \
    >/dev/null 2>&1 <<<"$versions" ||
    die "BW6 runtime $3 with base image $4 is not available on $2: $(jq -c '[.buildtypeCatalog[]? | {version: .buildtypeTag, baseImages: [.baseImages[]?.imageTag]}]' <<<"$versions" 2>/dev/null || echo none)"
}

# tp_instance_names <flogo|bwce> <profile> <dataplane> <app-id>
tp_instance_names() {
  tp_json "$1:list-app-instances" --app-id "$4" --profile "$2" --dataplane-name "$3" 2>/dev/null |
    jq -r '.[]?.instanceName' 2>/dev/null | tr '\n' ' ' || true
}

# tp_wait_for_app <flogo|bwce> <profile> <dataplane> <app-id> <replicas> [old instance names]
# Waits until the app runs the expected number of ready instances, none of them old ones.
tp_wait_for_app() {
  local counter=0 max_retry=$((DEPLOY_TIMEOUT / 10)) instances=""
  until instances=$(tp_json "$1:list-app-instances" --app-id "$4" --profile "$2" --dataplane-name "$3" 2>/dev/null) &&
    jq -e --argjson replicas "$5" --arg old " ${6:-} " \
      'length == $replicas and all(.[]; .ready == true and .status == "Running"
        and (.instanceName as $name | $old | contains(" " + $name + " ") | not))' >/dev/null 2>&1 <<<"$instances"; do
    sleep 10
    if [[ $counter -eq $max_retry ]]; then
      echo "Failed! The app did not become ready within ${DEPLOY_TIMEOUT}s: $instances" >&2
      return 1
    fi
    echo "Waiting for the app instances to be ready. Try #$counter: $(jq -c '[.[]? | {instanceName, status, ready}]' <<<"$instances" 2>/dev/null || true)"
    ((counter++)) || true
  done
  echo "App instances are ready: $(jq -c '[.[] | .instanceName]' <<<"$instances")"
}

# tp_make_public <flogo|bwce> <profile> <dataplane> <app-id> <port> <service-path> <payload-file>
# Sets TP_PUBLIC_BASE_URL.
tp_make_public() {
  local ingress fqdn class controller capability
  capability=$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')
  ingress=$(tp_ingress "$2" "$3" "$capability") || return 1
  read -r fqdn class controller <<<"$ingress"
  [[ -n "$fqdn" && "$fqdn" != null ]] || die "No ingress resource with an FQDN is linked to the $capability capability"
  jq -n --arg fqdn "$fqdn" --arg class "$class" --arg controller "$controller" \
    --argjson port "$5" --arg path "$6" \
    '{ingressClassName: $class, ingressControllerName: $controller, ingressHostName: $fqdn,
      portServicePathMappings: [{port: $port, servicePath: $path, isPublic: true, isServiceDiscoveryEnabled: false}]}' \
    >"$7"
  tp_json "$1:update-app-release-endpoint-visibility" --app-id "$4" --visibility public \
    --json-payload "$7" --profile "$2" --dataplane-name "$3" >/dev/null || return 1
  TP_PUBLIC_BASE_URL="https://$fqdn$6"
}

# tp_app_build_id <flogo|bwce> <profile> <dataplane> <app-id> <work-dir>: build ID of a deployed app.
tp_app_build_id() {
  rm -rf "$5"
  mkdir -p "$5"
  tp_json "$1:get-app-release-values" --app-id "$4" --output-dir "$5" \
    --profile "$2" --dataplane-name "$3" >/dev/null 2>&1 || return 0
  [[ ! -f "$5/values.yaml" ]] || yq -r '.appConfig.buildId // ""' "$5/values.yaml"
}

# tp_deploy_build <flogo|bwce> <profile> <dataplane> <build-id> <release> <port> <service-path>
#                 <public|private> <work-dir> <output-file> [yq expression for app specific values]
# Deploys a platform build as <release> (upgrades the app with that name if it exists), waits for
# it, exposes it on the ingress when public and writes the result with write_deploy_output.
# The optional yq expression can use env(TP_APP_PROPS) (JSON object of app properties).
tp_deploy_build() {
  local kind=$1 profile=$2 dp=$3 build_id=$4 release=$5 port=$6 service_path=$7 visibility=$8
  local work_dir=$9 output_file=${10} extra_yq=${11:-} capability existing app_id="" namespace=""
  local old_instances="" old_build="" values output public_base="" counter=0
  capability=$(printf '%s' "$kind" | tr '[:lower:]' '[:upper:]')
  mkdir -p "$work_dir"
  values="$work_dir/values/values.yaml"

  existing=$(tp_find_app "$profile" "$dp" "$release" "$capability") || return 1
  if [[ -n "$existing" ]]; then
    read -r app_id namespace <<<"$existing"
    old_instances=$(tp_instance_names "$kind" "$profile" "$dp" "$app_id")
    old_build=$(tp_app_build_id "$kind" "$profile" "$dp" "$app_id" "$work_dir/current-values")
    echo "Upgrading the existing app $release (appId $app_id, build ${old_build:-unknown})"
  else
    echo "Deploying the new app $release"
  fi

  echo "Generating the helm values from build $build_id"
  rm -rf "$work_dir/values"
  mkdir -p "$work_dir/values"
  tp_json "$kind:generate-values-from-build" --build-id "$build_id" --output-dir "$work_dir/values" \
    --profile "$profile" --dataplane-name "$dp" >/dev/null || return 1
  [[ -f "$values" ]] || die "tibcop did not generate $values"
  TP_RELEASE=$release TP_APP_ID=$app_id TP_PORT=$port yq -i '
    .fullnameOverride = strenv(TP_RELEASE) |
    .appConfig.originalAppName = strenv(TP_RELEASE) |
    .appConfig.appId = strenv(TP_APP_ID) |
    .replicaCount = 1 |
    .service.ports = [{"port": strenv(TP_PORT), "targetPort": strenv(TP_PORT)}]' "$values"
  if [[ -n "$extra_yq" ]]; then
    yq -i "$extra_yq" "$values"
  fi

  echo "Deploying the helm release ($values)"
  output=$(tp_json "$kind:deploy-app-release" "$values" --eula --profile "$profile" --dataplane-name "$dp") || return 1
  app_id=$(jq -r 'if type == "object" then .appId // empty else . end' <<<"$output" 2>/dev/null || true)
  [[ -n "$app_id" ]] || die "tibcop $kind:deploy-app-release returned no appId: $output"
  echo "Deployed appId $app_id"
  # Without a license the BW engine exits at start (CrashLoopBackOff). The platform adds the license
  # (cp-license-file-secret mount or an activation server URL) to the release values at deploy time.
  if [[ $kind == bwce ]] && rm -rf "$work_dir/deployed-values" && mkdir -p "$work_dir/deployed-values" &&
    tp_json bwce:get-app-release-values --app-id "$app_id" \
      --output-dir "$work_dir/deployed-values" --profile "$profile" --dataplane-name "$dp" >/dev/null 2>&1 &&
    [[ -f "$work_dir/deployed-values/values.yaml" ]] &&
    ! yq -e '(.dpConfig.licenseSecretName // "") != "" or
      ((.dpConfig.activationServiceUrl // "") | test("^https?://"))' "$work_dir/deployed-values/values.yaml" >/dev/null 2>&1; then
    die "The BW6 app $release (appId $app_id) was deployed without a license (no cp-license-file-secret and no activation server in its release values), so the BW engine will not start. Apply the TIBCO Platform license to the dataplane $dp, then deploy again or undeploy."
  fi
  tp_wait_for_app "$kind" "$profile" "$dp" "$app_id" 1 "$old_instances" || return 1

  until [[ -n "$namespace" ]]; do
    namespace=$(tp_find_app "$profile" "$dp" "$release" "$capability" | awk '{print $2}') || true
    [[ -z "$namespace" ]] || break
    [[ $counter -lt 12 ]] || die "Could not find the namespace of $release"
    ((counter++)) || true
    sleep 5
  done

  # Values generated from a build have no ingress section, so an upgrade drops the public endpoint.
  if [[ $visibility == public ]]; then
    echo "Making port $port public on $service_path"
    tp_make_public "$kind" "$profile" "$dp" "$app_id" "$port" "$service_path" "$work_dir/visibility.json" || return 1
    public_base=$TP_PUBLIC_BASE_URL
  fi

  if [[ -n "$old_build" && "$old_build" != "$build_id" && "${DELETE_REPLACED_BUILD:-true}" == true ]]; then
    echo "Deleting the replaced build $old_build"
    tp_json "$kind:delete-build" --build-id "$old_build" --profile "$profile" --dataplane-name "$dp" >/dev/null ||
      echo "Warning: could not delete the replaced build $old_build" >&2
  fi

  write_deploy_output "$output_file" \
    "APP_ID=$app_id" "BUILD_ID=$build_id" "RELEASE=$release" "NAMESPACE=$namespace" \
    "INTERNAL_HOST=$release.$namespace.svc.cluster.local" \
    "INTERNAL_BASE_URL=http://$release.$namespace.svc.cluster.local:$port" \
    "PUBLIC_BASE_URL=$public_base"
  echo "-- $release: appId $app_id, internal http://$release.$namespace.svc.cluster.local:$port${public_base:+, public $public_base}"
}

# write_deploy_output <file> <name=value>...: shell-sourceable result of a deploy step.
write_deploy_output() {
  local file=$1 pair
  shift
  [[ -n "$file" ]] || return 0
  : >"$file"
  for pair in "$@"; do
    printf '%s=%q\n' "${pair%%=*}" "${pair#*=}" >>"$file"
  done
}

#################################
# Bridge orchestrators (bridge_flogo_bw.sh, bridge_bw_flogo.sh)
#################################
# Before bridge_parse_options the orchestrator sets BRIDGE_SCRIPT, BRIDGE_TITLE, BRIDGE_FLOW (generic mode),
# BRIDGE_MESSAGE_FLOW (message mode), ENTRY (flogo|bw, the app the caller calls), FLOGO_PORT, BW_PORT,
# BW_TEST_DOMAIN and BW_APPNODE_PORT.

# bridge_entry_label: display name of the app the caller calls.
bridge_entry_label() {
  if [[ $ENTRY == flogo ]]; then echo Flogo; else echo BW6; fi
}

bridge_usage() {
  cat <<USAGE
$BRIDGE_TITLE: $BRIDGE_FLOW

Usage:
  $BRIDGE_SCRIPT <api-file> [bwdesign-cli] [fda-cli] [options]

Bridge modes (--mode, default auto):
  generic   Any API: both apps implement every GET, POST, PUT, PATCH and DELETE operation of the API,
            and the $(bridge_entry_label) app forwards each call (path and query parameters, JSON body) to the
            same operation of the other app. The called app replies with the request body when the
            reply has the schema of the request body, otherwise with a sample of the reply schema.
  message   The "Hello" demo of the message contract: every GET, POST, PUT, PATCH and DELETE
            operation of the first path without path parameters that carries "$REQUEST_FIELD" in its JSON
            body or as a query parameter; the reply has a "message" field.
  auto      message when every operation of the API follows the message contract, otherwise generic
Operations the bridges cannot forward (HEAD, OPTIONS, TRACE, form data and files, non-JSON bodies, free-form
maps, recursive schemas) are skipped with a warning; header parameters are not forwarded.

Steps (design and build run by default):
  --skip-design               Do not design the apps; build, test or deploy the existing ones
  --skip-build                Do not build the apps
  --test-local                Test the bridge locally: start the Flogo executable, deploy the EAR to a
                              local BW6 domain and call the $(bridge_entry_label) app (needs both apps)
  --keep-running              With --test-local, leave the Flogo app and the BW6 domain running
  --deploy                    Build for and deploy to the TIBCO Platform (the called app first, private;
                              the $(bridge_entry_label) app public) and test the bridge on the platform
  --skip-platform-test        With --deploy, do not call the deployed bridge
  --undeploy                  Only delete the apps and their builds from the TIBCO Platform

Apps:
  --mode <auto|generic|message>  Bridge mode (default: \$BRIDGE_MODE or auto)
  --only <flogo|bw>           Only the Flogo app or only the BW6 app (default: both)
  --output-dir <directory>    Flogo app and README directory (default: generated)
  --bw-workspace <directory>  Isolated BW Eclipse workspace (default: generated/bw-workspace)
  --build-dir <directory>     Build artifacts directory (default: build)
  --flogo-port <port>         Flogo REST port (default: $FLOGO_PORT)
  --bw-port <port>            BW6 REST port (default: $BW_PORT; 8090 does not work on the TIBCO Platform)
  --flow-layout <type>        Flogo flow layout: snake, dagre, straight, straight-down, stairs, auto
                              (default: snake)

CLIs:
  --bwdesign <path>           bwdesign CLI (default: \$BWDESIGN_CLI or $DEFAULT_BWDESIGN_CLI)
  --fda <path>                Flogo design CLI (default: \$FDA_CLI or $DEFAULT_FDA_CLI)
  --flogobuild <path>         Flogo app build CLI (default: \$FLOGOBUILD_CLI or $DEFAULT_FLOGOBUILD_CLI)

TIBCO Platform (tibcop, jq, yq):
  --profile <name>            tibcop profile (default: ${DEFAULT_TIBCOP_PROFILE:-\$TIBCOP_PROFILE, required for --deploy and --undeploy})
  --dataplane <name>          Dataplane name (default: ${DEFAULT_DATAPLANE:-\$TIBCOP_DATAPLANE, required for --deploy and --undeploy})
  --prefix <prefix>           App name prefix: <prefix>-<app> on /<prefix>/<app> (default: $DEFAULT_NAME_PREFIX)
  -h, --help                  Show this help

Environment:
  BW_STUDIO                   Business Studio launcher used in the "open" hint
  BWDESIGN_TIMEOUT            Seconds before a hung bwdesign session is killed (default: 90)
  BWDESIGN_ATTEMPTS           Attempts per bwdesign command (default: 3)
  BW_TEST_DOMAIN              Local BW6 domain for --test-local, deleted and recreated (default: $BW_TEST_DOMAIN)
  BW_APPNODE_PORT             AppNode HTTP management port for --test-local (default: $BW_APPNODE_PORT)
  TEST_TIMEOUT                Seconds to wait for each local app (default: 120)
  BWCE_VERSION                BW6 runtime version of the platform build (default: $BWCE_VERSION)
  BWCE_BASE_IMAGE_TAG         BW6 base image tag of the platform build (default: $BWCE_BASE_IMAGE_TAG)
  DEPLOY_TIMEOUT              Seconds to wait for a platform app (default: 600)
  PLATFORM_TEST_TIMEOUT       Seconds to wait for the platform bridge to answer (default: 300)
  DELETE_REPLACED_BUILD       Delete the previous platform build after an upgrade (default: true)
USAGE
}

# bridge_parse_options "$@"
bridge_parse_options() {
  local arg_name
  if [[ "${1:-}" == -h || "${1:-}" == --help ]]; then
    bridge_usage
    exit 0
  fi
  if [[ $# -lt 1 || "$1" == -* ]]; then
    bridge_usage >&2
    exit 2
  fi
  API_FILE=$(abs_path "$1")
  shift
  BWDESIGN_CLI=${BWDESIGN_CLI:-$DEFAULT_BWDESIGN_CLI}
  FDA_CLI=${FDA_CLI:-$DEFAULT_FDA_CLI}
  FLOGOBUILD_CLI=${FLOGOBUILD_CLI:-$DEFAULT_FLOGOBUILD_CLI}
  if [[ $# -gt 0 && "$1" != -* ]]; then
    BWDESIGN_CLI=$1
    shift
  fi
  if [[ $# -gt 0 && "$1" != -* ]]; then
    FDA_CLI=$1
    shift
  fi
  OUTPUT_DIR="$BRIDGE_ROOT_DIR/generated"
  BW_WORKSPACE="$BRIDGE_ROOT_DIR/generated/bw-workspace"
  BUILD_DIR="$BRIDGE_ROOT_DIR/build"
  FLOW_LAYOUT=snake
  ONLY=""
  TP_PROFILE=$DEFAULT_TIBCOP_PROFILE
  TP_DATAPLANE=$DEFAULT_DATAPLANE
  NAME_PREFIX=$DEFAULT_NAME_PREFIX
  do_design=true
  do_build=true
  do_test_local=false
  KEEP_RUNNING=false
  do_deploy=false
  do_test_platform=true
  do_undeploy=false

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --bwdesign|--fda|--flogobuild|--bw-workspace|--output-dir|--build-dir|--flogo-port|--bw-port|\
      --mode|--only|--flow-layout|--profile|--dataplane|--prefix)
        [[ $# -ge 2 ]] || die "Missing value for $1"
        arg_name=$1
        case "$arg_name" in
          --bwdesign) BWDESIGN_CLI=$2 ;;
          --fda) FDA_CLI=$2 ;;
          --flogobuild) FLOGOBUILD_CLI=$2 ;;
          --bw-workspace) BW_WORKSPACE=$(abs_path "$2") ;;
          --output-dir) OUTPUT_DIR=$(abs_path "$2") ;;
          --build-dir) BUILD_DIR=$(abs_path "$2") ;;
          --flogo-port) FLOGO_PORT=$2 ;;
          --bw-port) BW_PORT=$2 ;;
          --mode) BRIDGE_MODE=$2 ;;
          --only) ONLY=$2 ;;
          --flow-layout) FLOW_LAYOUT=$2 ;;
          --profile) TP_PROFILE=$2 ;;
          --dataplane) TP_DATAPLANE=$2 ;;
          --prefix) NAME_PREFIX=$2 ;;
        esac
        shift 2
        ;;
      --skip-design) do_design=false; shift ;;
      --build) do_build=true; shift ;;
      --skip-build) do_build=false; shift ;;
      --test-local) do_test_local=true; shift ;;
      --keep-running) KEEP_RUNNING=true; shift ;;
      --deploy) do_deploy=true; shift ;;
      --skip-platform-test) do_test_platform=false; shift ;;
      --undeploy) do_undeploy=true; shift ;;
      -h|--help) bridge_usage; exit 0 ;;
      *) bridge_usage >&2; die "Unknown option: $1" ;;
    esac
  done

  case "$ONLY" in
    "") do_flogo=true; do_bw=true ;;
    flogo) do_flogo=true; do_bw=false ;;
    bw) do_flogo=false; do_bw=true ;;
    *) die "Invalid --only value: $ONLY (expected flogo or bw)" ;;
  esac
  require_positive_int "Flogo port" "$FLOGO_PORT"
  require_positive_int "BW6 port" "$BW_PORT"
  [[ "$FLOGO_PORT" != "$BW_PORT" ]] || die "Flogo and BW6 ports must differ"
  [[ $do_test_local == false || -z "$ONLY" ]] || die "--test-local needs both apps; remove --only"
  [[ $KEEP_RUNNING == false || $do_test_local == true ]] || die "--keep-running needs --test-local"
  [[ $do_deploy == false || $BW_PORT != 8090 || $do_bw == false ]] ||
    die "BW6 port 8090 does not work for BW6 apps on the TIBCO Platform; use --bw-port with another port"
  [[ "$NAME_PREFIX" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ||
    die "--prefix must be lowercase letters, digits and dashes (got: ${NAME_PREFIX:-<empty>})"
  if [[ $do_deploy == true || $do_undeploy == true ]]; then
    [[ -n "$TP_PROFILE" ]] || die "--deploy and --undeploy need a tibcop profile: --profile <name> (or TIBCOP_PROFILE)"
    [[ -n "$TP_DATAPLANE" ]] || die "--deploy and --undeploy need a dataplane: --dataplane <name> (or TIBCOP_DATAPLANE)"
  fi
  if [[ $do_undeploy == true ]]; then
    do_design=false
    do_build=false
    do_test_local=false
    do_deploy=false
    do_test_platform=false
  fi
  [[ $do_deploy == true ]] || do_test_platform=false
  BWDESIGN_CLI=$(resolve_cli "$BWDESIGN_CLI")
  FDA_CLI=$(resolve_cli "$FDA_CLI")
  FLOGOBUILD_CLI=$(resolve_cli "$FLOGOBUILD_CLI")
  validate_api "$API_FILE"
  bridge_load_api "$API_FILE"
  if [[ $BRIDGE_MODE == message && $do_design == true && $do_bw == true ]]; then
    if [[ $ENTRY == flogo ]]; then require_bw_contract service "$API_FILE"; else require_bw_contract bridge "$API_FILE"; fi
  fi
  [[ $BRIDGE_MODE == generic ]] || BRIDGE_FLOW=$BRIDGE_MESSAGE_FLOW
  # The step scripts read the API again in the same mode; bridge_load_api reported the skipped
  # operations already.
  export BRIDGE_MODE BRIDGE_API_REPORTED=1
}

# bridge_configuration_banner <title>
bridge_configuration_banner() {
  echo "$LINE"
  echo "---------- $1"
  echo "$LINE"
  printf -- '---- %28s: %s\n' \
    "API definition" "$API_FILE" \
    "Bridged operations" "$(api_bridged_text)" \
    "Apps" "${ONLY:-flogo and bw}" \
    "do_design" "$do_design" \
    "do_build" "$do_build" \
    "do_test_local" "$do_test_local$( [[ $KEEP_RUNNING == true ]] && echo " (keep running)" )" \
    "do_deploy" "$do_deploy$( [[ $do_deploy == true || $do_undeploy == true ]] && echo " ($TP_PROFILE / $TP_DATAPLANE, prefix $NAME_PREFIX)" )" \
    "do_test_platform" "$do_test_platform" \
    "do_undeploy" "$do_undeploy"
  echo "$LINE"
}

# deploy_output_value <file> <variable>: one value from a write_deploy_output file.
deploy_output_value() {
  [[ -f "$1" ]] || die "Deploy output not found: $1"
  (
    # shellcheck disable=SC1090
    source "$1"
    printf '%s' "${!2:-}"
  )
}

# tp_app_public_url <flogo|bwce> <release> <service-path>: public base URL of a deployed app.
tp_app_public_url() {
  local capability ingress fqdn
  capability=$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')
  [[ -n "$(tp_find_app "$TP_PROFILE" "$TP_DATAPLANE" "$2" "$capability")" ]] || return 0
  ingress=$(tp_ingress "$TP_PROFILE" "$TP_DATAPLANE" "$capability") || return 0
  fqdn=${ingress%% *}
  [[ -z "$fqdn" || "$fqdn" == null ]] || printf 'https://%s%s' "$fqdn" "$3"
}

# bridge_curl_lines <url> <user> <indent>: one curl command per bridged operation (generic mode: <url>
# is the base URL and <user> is not used).
bridge_curl_lines() {
  local entry method op_id user_in i=0
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id user_in <<<"$entry"
    if [[ ${BRIDGE_MODE:-message} == generic ]]; then
      printf '%s%s\n' "$3" "$(generic_curl_command "$i" "$1")"
    else
      printf '%s%s\n' "$3" "$(bridge_curl_command "$method" "$user_in" "$1" "$2")"
    fi
    i=$((i + 1))
  done
}

# bridge_finish: writes $README_FILE and prints the results and the "open" hints.
# Needs the orchestrator variables (README_FILE, FLOGO_*, BW_*, do_*, PLATFORM_URL).
bridge_finish() {
  local open_flogo open_bw studio lock_note apps="" open="" build="" platform="" flogo_line bw_line
  local entry_port entry_url
  studio=${BW_STUDIO:-}
  if [[ -z "$studio" && -n "$BWDESIGN_CLI" && -x "$BWDESIGN_CLI" ]]; then
    studio=$(detect_bw_studio "$(bw_bin_dir "$BWDESIGN_CLI")")
  fi
  open_flogo="code \"$OUTPUT_DIR\" \"$FLOGO_FILE\""
  open_bw="\"${studio:-<TIBCO_HOME>/studio/<version>/MacOS/TIBCOBusinessStudio}\" -data \"$BW_WORKSPACE\" >/dev/null 2>&1 &"
  lock_note="Business Studio locks the BW workspace; close it before running bwdesign against it again."
  flogo_line="- Flogo app: \`$FLOGO_FILE\` (port \`$FLOGO_PORT\`)"
  bw_line="- BW6 app: \`$BW_APP\` in workspace \`$BW_WORKSPACE\` (port \`$BW_PORT\`)"
  if [[ $ENTRY == flogo ]]; then
    apps="$flogo_line"$'\n'"$bw_line"
  else
    apps="$bw_line"$'\n'"$flogo_line"
  fi
  [[ $do_flogo == true ]] && open="- Flogo (VS Code): \`$open_flogo\`"
  [[ $do_bw == true ]] && open="${open:+$open$'\n'}- BW6 (Business Studio): \`$open_bw\`"$'\n\n'"$lock_note"
  build="Build artifacts (\`$BRIDGE_SCRIPT <api-file> --skip-design\` rebuilds them):"$'\n'
  [[ $do_flogo == true ]] && build="$build"$'\n'"- Flogo executable: \`$FLOGO_EXE\` (run it directly)"
  [[ $do_flogo == true ]] && build="$build"$'\n'"- Flogo TIBCO Platform zip: \`$FLOGO_TP_ZIP\` (built with \`--deploy\`)"
  [[ $do_bw == true ]] && build="$build"$'\n'"- BW6 EAR (on premises and containers): \`$BW_EAR\`"
  platform="\`$BRIDGE_SCRIPT <api-file> --deploy\` deploys the apps to the TIBCO Platform dataplane
\`$TP_DATAPLANE\` (tibcop profile \`$TP_PROFILE\`): the called app privately, the $(bridge_entry_label) app publicly.

- Flogo app: \`$FLOGO_RELEASE\`
- BW6 app: \`$BW_RELEASE\`
- Public endpoint: \`${PLATFORM_URL:-https://<ingress-host>$ENTRY_SERVICE_PATH$API_ENTRY_PATH}\`

\`\`\`bash
$(bridge_curl_lines "${PLATFORM_URL:-https://<ingress-host>$ENTRY_SERVICE_PATH$API_ENTRY_PATH}" Caller "")
\`\`\`

\`$BRIDGE_SCRIPT <api-file> --undeploy\` deletes them and their builds."
  if [[ $ENTRY == flogo ]]; then entry_port=$FLOGO_PORT; else entry_port=$BW_PORT; fi
  entry_url="http://localhost:$entry_port$API_ENTRY_PATH"

  mkdir -p "$(dirname "$README_FILE")"
  cat >"$README_FILE" <<README
# $BRIDGE_TITLE

Generated by \`bridge-scripts/$BRIDGE_SCRIPT\`.

- API definition: \`$API_FILE\`
$apps

Flow:
\`$BRIDGE_FLOW\`

Bridged operations: $(api_bridged_text)

Open the generated apps:

$open

$build

Local test: \`$BRIDGE_SCRIPT <api-file> --test-local\` (both apps) calls every bridged operation; with
\`--keep-running\` the apps stay up for:

\`\`\`bash
$(bridge_curl_lines "$entry_url" Caller "")
\`\`\`

## TIBCO Platform

$platform
README

  echo
  echo "README: $README_FILE"
  if [[ $do_flogo == true ]]; then
    [[ ! -f "$FLOGO_FILE" ]] || echo "Flogo app:   $FLOGO_FILE"
    [[ ! -f "$FLOGO_EXE" ]] || echo "Flogo exe:   $FLOGO_EXE"
  fi
  if [[ $do_bw == true ]]; then
    [[ ! -d "$BW_WORKSPACE/$BW_APP" ]] || echo "BW6 app:     $BW_APP in $BW_WORKSPACE"
    [[ ! -f "$BW_EAR" ]] || echo "BW6 EAR:     $BW_EAR"
  fi
  if [[ -n "${PLATFORM_URL:-}" ]]; then
    echo "Platform:    $PLATFORM_URL"
    bridge_curl_lines "$PLATFORM_URL" Caller "  "
  fi
  echo
  echo "Open the generated apps:"
  if [[ $do_flogo == true ]]; then
    echo "  Flogo (VS Code):        $open_flogo"
    command -v code >/dev/null 2>&1 ||
      echo "  ('code' is not on PATH: in VS Code run \"Shell Command: Install 'code' command in PATH\")"
  fi
  if [[ $do_bw == true ]]; then
    echo "  BW6 (Business Studio):  $open_bw"
    echo "$lock_note"
  fi
}
