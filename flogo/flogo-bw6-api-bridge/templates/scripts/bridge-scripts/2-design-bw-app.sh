#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Designs the BW6 app with bwdesign in an isolated Eclipse workspace.
# One process with an onMessage branch per bridged operation (see bridge_load_api).
# Message mode (the "Hello" demo of the message contract, see parse_api):
#   role "service": BW6 API -> replies {"message": "<reply>"} (called by the Flogo -> BW6 bridge)
#   role "bridge":  BW6 API -> calls the same operation of the Flogo API, mapping the caller's user
#                   (JSON body or query parameter) -> replies with the Flogo reply (BW6 -> Flogo bridge).
# Generic mode (any API, see generic_api):
#   role "service": BW6 API -> replies the request body when the reply has the same schema, else a
#                   sample of the reply schema (HTTP 200 without a body when the reply has none)
#   role "bridge":  BW6 API -> calls the same operation of the Flogo API with the caller's path and
#                   query parameters and body -> replies with the Flogo reply.
# The bridge reaches Flogo through the module property FlogoHost (default.substvar: localhost,
# docker.substvar: #FLOGO_HOST#), used by one HTTP Client per operation.
ROLE="${1:-service}"
API_FILE="${2:-$DEFAULT_API_FILE}"
BW_WORKSPACE="${3:-$BRIDGE_ROOT_DIR/generated/bw-workspace}"
BW_APP="${4:-}"
BW_PORT="${5:-8089}"
# message mode, role service: reply text; otherwise unused
BW_REPLY_TEXT="${6:-}"
FLOGO_PORT="${7:-9998}"
FLOGO_HOST="${8:-localhost}"
BWDESIGN_CLI="${9:-${BWDESIGN_CLI:-$DEFAULT_BWDESIGN_CLI}}"
start_e2e=$(date +%s)

case "$ROLE" in
  service) BW_REPLY_TEXT=${BW_REPLY_TEXT:-Hello Flogo} ;;
  bridge) BW_REPLY_TEXT="" ;;
  *) die "Invalid role: $ROLE (expected service or bridge)" ;;
esac
API_FILE=$(abs_path "$API_FILE")
BWDESIGN_CLI=$(resolve_cli "$BWDESIGN_CLI")
validate_api "$API_FILE"
bridge_load_api "$API_FILE"
[[ $BRIDGE_MODE == generic ]] || require_bw_contract "$ROLE" "$API_FILE"
[[ -n "$BW_APP" ]] || BW_APP="${API_NAME}BW"
BW_VERSION="1.0.0"
BW_PACKAGE=$(printf '%s' "$BW_APP" | tr '[:upper:]' '[:lower:]')
BW_PROCESS="${BW_PACKAGE}.${BW_APP}"
BW_CALL_PREFIX="CallFlogo"
# The REST reference invoke requires a dynamicConfigurations element; a timeout is
# the one child that keeps the HTTP Client resource in charge of host and port.
BW_CALL_TIMEOUT_MS=60000
BW_SWAGGER_FILE="${API_BASENAME}.json"
BW_GENERIC_TOOL="$BRIDGE_SCRIPTS_DIR/bw-generic-bindings.pl"
# message mode: the operations (methods) of RESOURCE_PATH; generic mode: the paths of the API
BW_OPS=""
BW_PATHS=()
for entry in "${OPERATIONS[@]}"; do
  IFS='|' read -r method op_id path <<<"$entry"
  BW_OPS="$BW_OPS${BW_OPS:+ }$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')"
  if [[ $BRIDGE_MODE == generic && " ${BW_PATHS[*]-} " != *" $path "* ]]; then
    BW_PATHS+=("$path")
  fi
done
if [[ $BRIDGE_MODE == generic ]]; then
  BW_OPS_TEXT="${#OPERATIONS[@]} operation(s)"
  BW_SERVICE_REPLY="the request body when the reply has the same schema, else a sample of the reply schema"
  BW_BRIDGE_REQUEST="the caller's request (path and query parameters, body) to the same operation"
else
  BW_OPS_TEXT=$BW_OPS
  BW_SERVICE_REPLY="{\"$REPLY_FIELD\":\"$BW_REPLY_TEXT\"}"
  BW_BRIDGE_REQUEST="the caller's $REQUEST_FIELD (same method, body or query as the API)"
fi

step_banner "Designing the BW6 $ROLE app: $BW_APP"
if [[ $ROLE == service ]]; then
  settings_banner \
    "Role" "$ROLE" \
    "API definition" "$API_FILE" \
    "BW workspace" "$BW_WORKSPACE" \
    "BW6 app" "$BW_APP" \
    "Process" "$BW_PROCESS" \
    "Operations" "$(api_bridged_text)" \
    "BW6 port" "$BW_PORT" \
    "Reply" "$BW_SERVICE_REPLY" \
    "bwdesign CLI" "$BWDESIGN_CLI"
else
  settings_banner \
    "Role" "$ROLE" \
    "API definition" "$API_FILE" \
    "BW workspace" "$BW_WORKSPACE" \
    "BW6 app" "$BW_APP" \
    "Process" "$BW_PROCESS" \
    "Operations" "$(api_bridged_text)" \
    "BW6 port" "$BW_PORT" \
    "Request sent to Flogo" "$BW_BRIDGE_REQUEST" \
    "Flogo host ($BW_FLOGO_HOST_PROPERTY)" "$FLOGO_HOST" \
    "Flogo port" "$FLOGO_PORT" \
    "Platform profile" "$BW_PLATFORM_PROFILE ($BW_FLOGO_HOST_PROPERTY=#$BW_FLOGO_HOST_TOKEN#)" \
    "bwdesign CLI" "$BWDESIGN_CLI"
fi

require_cli "bwdesign CLI" "$BWDESIGN_CLI"
[[ $BRIDGE_MODE == message ]] || command -v perl >/dev/null 2>&1 || die "perl is required to design the BW6 app"
require_positive_int "BW6 port" "$BW_PORT"
require_positive_int "Flogo port" "$FLOGO_PORT"
require_positive_int "BWDESIGN_TIMEOUT" "$BWDESIGN_TIMEOUT"
require_positive_int "BWDESIGN_ATTEMPTS" "$BWDESIGN_ATTEMPTS"
require_positive_int "BWDESIGN_SETTLE" "$BWDESIGN_SETTLE"
BW_WORKSPACE=$(abs_path "$BW_WORKSPACE")
if [[ -e "$BW_WORKSPACE/$BW_APP" ]]; then
  die "BW6 app already exists: $BW_WORKSPACE/$BW_APP (remove it and the workspace .metadata, or use another --bw-workspace)"
fi
mkdir -p "$BW_WORKSPACE"
# bwdesign has reported "Invalid Module Name" for workspaces passed through a
# symlinked path (e.g. /tmp on macOS), so give it the physical path.
BW_WORKSPACE=$(cd "$BW_WORKSPACE" && pwd -P)
BW_BIN_DIR=$(bw_bin_dir "$BWDESIGN_CLI")

# bw_branch <operation>: message mode; bw_branch_at for the branch of <operation>.
bw_branch() {
  local op k=0 branch_k=""
  for op in $(bw_pick_operations "$BW_PROCESS_FILE"); do
    [[ "$op" != "$1" ]] || branch_k=$k
    k=$((k + 1))
  done
  [[ -n "$branch_k" ]] || die "No onMessage branch for operation $1 in $BW_PROCESS_FILE"
  bw_branch_at "$branch_k"
}

# bw_branch_at <K>: sets BRANCH_K (onMessage position), BRANCH_START, BRANCH_END and BRANCH_REPLY,
# plus BRANCH_INDEX_<kind> positions for the reply and invoke when present.
bw_branch_at() {
  local kind name position=0
  BRANCH_K=$1; BRANCH_START=""; BRANCH_END=""; BRANCH_REPLY=""; BRANCH_INVOKE=""
  BRANCH_INDEX_reply=""; BRANCH_INDEX_invoke=""
  while read -r kind name; do
    case "$kind" in
      start) BRANCH_START=$name ;;
      end) BRANCH_END=$name ;;
      reply) BRANCH_REPLY=$name; BRANCH_INDEX_reply=$position ;;
      invoke) BRANCH_INVOKE=$name; BRANCH_INDEX_invoke=$position ;;
    esac
    position=$((position + 1))
  done < <(bw_branch_activities "$BW_PROCESS_FILE" "$1")
  if [[ -z "$BRANCH_START" || -z "$BRANCH_END" || -z "$BRANCH_REPLY" ]]; then
    die "Unexpected onMessage branch $1 in $BW_PROCESS_FILE: $(bw_branch_activities "$BW_PROCESS_FILE" "$1" | tr '\n' ' ')"
  fi
}

# bw_generic_match <listing> <what>: generic mode; sets BW_MATCH (one entry per operation of
# OPERATIONS) to the first column of the "<id>\t<api path>\t<operation>" line of the operation.
bw_generic_match() {
  local entry method op_id path id
  BW_MATCH=()
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id path <<<"$entry"
    id=$(awk -F '\t' -v path="$path" -v op="$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')" \
      '$2 == path && $3 == op { print $1; exit }' <<<"$1")
    [[ -n "$id" ]] || die "bwdesign did not create the $2 for $method $path in $BW_PROCESS_FILE"
    BW_MATCH+=("$id")
  done
}

# bw_generic_bind <service|bridge>: generic mode; writes the mappings of every reply (and invoke) with
# bw-generic-bindings.pl, from the sample replies of BRIDGE_MODEL_JSON.
bw_generic_bind() {
  local plan i ks="" calls=""
  for i in "${!OPERATIONS[@]}"; do
    ks+="${ks:+,}${BW_BRANCH[$i]}"
    calls+="${calls:+,}\"${BW_CALL[$i]:-}\""
  done
  plan=$(mktemp "${TMPDIR:-/tmp}/bw-plan.XXXXXX")
  jq --argjson ks "[$ks]" --argjson calls "[$calls]" '
    [to_entries[] | {k: $ks[.key], call: $calls[.key], echo: .value.echo, sample: .value.reply.sample}]
  ' <<<"$BRIDGE_MODEL_JSON" >"$plan" || die "Could not write the BW6 mapping plan"
  if ! perl "$BW_GENERIC_TOOL" bind "$BW_PROCESS_FILE" "$BW_WORKSPACE/$BW_APP/Schemas" "$1" "$plan"; then
    rm -f "$plan"
    die "Could not map the operations in $BW_PROCESS_FILE"
  fi
  rm -f "$plan"
}

# bw_call_name <operationId> <used names>: CallFlogo<OperationId>, unique among the used names.
bw_call_name() {
  local word name n=2
  word=$(printf '%s' "$1" | tr -c 'A-Za-z0-9_' '_' | sed 's/__*/_/g;s/^_//;s/_$//')
  [[ -n "$word" ]] || word=Operation
  name="$BW_CALL_PREFIX$(printf '%s' "${word:0:1}" | tr '[:lower:]' '[:upper:]')${word:1}"
  local candidate=$name
  while [[ " $2 " == *" $candidate "* ]]; do
    candidate="$name$n"
    n=$((n + 1))
  done
  printf '%s' "$candidate"
}

echo "Creating BW6 app: $BW_APP"
run_bwdesign_checked "system:createBWApplicationModule $BW_APP $BW_APP $BW_VERSION"
BW_PROCESS_FILE="$BW_WORKSPACE/$BW_APP/Processes/$BW_PACKAGE/$BW_APP.bwp"
BW_RESOURCES="$BW_WORKSPACE/$BW_APP/Resources/$BW_PACKAGE"

# createSwaggerOperation resolves the spec relative to the module's
# "Service Descriptors" folder (not the workspace, as its help claims).
if [[ $BRIDGE_MODE == generic ]]; then
  # The API both apps implement: only the bridged operations, one base path (generic_api).
  generic_spec_file "$BW_WORKSPACE/$BW_APP/Service Descriptors/$BW_SWAGGER_FILE"
  echo "Adding the BW6 REST service (${#OPERATIONS[@]} operation(s) on ${#BW_PATHS[@]} path(s))"
  BW_COMMANDS=""
  for path in "${BW_PATHS[@]}"; do
    BW_COMMANDS+="${BW_COMMANDS:+$'\n'}createSwaggerOperation -s -all $BW_PROCESS $BW_APP $BW_SWAGGER_FILE $path"
  done
  run_bwdesign_checked "$BW_COMMANDS"
else
  bw_api_copy "$API_FILE" "$BW_WORKSPACE/$BW_APP/Service Descriptors/$BW_SWAGGER_FILE"
  echo "Adding the BW6 REST service ($BW_OPS on $RESOURCE_PATH)"
  run_bwdesign_checked "createSwaggerOperation -s -all $BW_PROCESS $BW_APP $BW_SWAGGER_FILE $RESOURCE_PATH"
fi
# A read-only session lets the auto-build of the generated artifacts finish;
# otherwise the next editing command usually deadlocks with that build.
run_bwdesign "system:validate $BW_APP" >/dev/null

BW_CONNECTOR=$(ls "$BW_RESOURCES/" 2>/dev/null | sed -n 's/\.httpConnResource$//p' | head -1 || true)
[[ -n "$BW_CONNECTOR" ]] || die "createSwaggerOperation did not create an HTTP connector"
# BW_BRANCH: the onMessage branch (K) of every operation of OPERATIONS
BW_BRANCH=()
BW_CALL=()
if [[ $BRIDGE_MODE == generic ]]; then
  bw_generic_match "$(perl "$BW_GENERIC_TOOL" branches "$BW_PROCESS_FILE")" "onMessage branch"
  BW_BRANCH=("${BW_MATCH[@]}")
else
  for op in $BW_OPS; do
    bw_branch "$op"
    BW_BRANCH+=("$BRANCH_K")
  done
fi
for k in "${BW_BRANCH[@]}"; do
  bw_branch_at "$k"
done

if [[ $ROLE == service && $BRIDGE_MODE == generic ]]; then
  echo "Wiring the BW6 process: OnMessageStart -> <op>Out -> OnMessageEnd for ${#OPERATIONS[@]} operation(s)"
  BW_COMMANDS="system:configureSharedResource -n $BW_APP $BW_PACKAGE $BW_CONNECTOR port $BW_PORT"
  for k in "${BW_BRANCH[@]}"; do
    bw_branch_at "$k"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_START $BRANCH_REPLY"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_REPLY $BRANCH_END"
  done
  run_bwdesign_checked "$BW_COMMANDS"
  echo "Mapping the replies (echo of the request body or a sample of the reply schema)"
  bw_generic_bind service
  bw_validate_module "$BW_APP"
  bw_require_capabilities "$BW_WORKSPACE/$BW_APP/META-INF/MANIFEST.MF" \
    'com.tibco.bw.model; filter:="(name=bwext)"' \
    'com.tibco.bw.sharedresource.model; filter:="(name=bw.httpconnector)"' \
    'com.tibco.bw.binding.model; filter:="(name=bw.rest)"'
  step_done "$start_e2e" "design the BW6 $ROLE app..."
  echo "-- Created BW6 module $BW_APP in $BW_WORKSPACE ($BW_OPS_TEXT)"
  exit 0
fi

if [[ $ROLE == service ]]; then
  echo "Wiring the BW6 process: OnMessageStart -> <op>Out -> OnMessageEnd for $BW_OPS"
  BW_COMMANDS="system:configureSharedResource -n $BW_APP $BW_PACKAGE $BW_CONNECTOR port $BW_PORT"
  for op in $BW_OPS; do
    bw_branch "$op"
    BW_COMMANDS+=$'\n'"system:configureActivity -nv $BW_APP $BW_PROCESS $BRANCH_REPLY $REPLY_FIELD \"$BW_REPLY_TEXT\""
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_START $BRANCH_REPLY"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_REPLY $BRANCH_END"
  done
  run_bwdesign_checked "$BW_COMMANDS"
  bw_validate_module "$BW_APP"
  bw_require_capabilities "$BW_WORKSPACE/$BW_APP/META-INF/MANIFEST.MF" \
    'com.tibco.bw.model; filter:="(name=bwext)"' \
    'com.tibco.bw.sharedresource.model; filter:="(name=bw.httpconnector)"' \
    'com.tibco.bw.binding.model; filter:="(name=bw.rest)"'
  step_done "$start_e2e" "design the BW6 $ROLE app..."
  echo "-- Created BW6 module $BW_APP in $BW_WORKSPACE (operations: $BW_OPS_TEXT)"
  exit 0
fi

# Each createSwaggerOperation -r adds one REST reference: an HTTP Client resource, a partner
# link and an invoke named after the operation.
echo "Adding the BW6 REST references to Flogo ($BW_OPS_TEXT)"
BW_COMMANDS=""
for entry in "${OPERATIONS[@]}"; do
  IFS='|' read -r method op_id path <<<"$entry"
  op=$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')
  [[ $BRIDGE_MODE == generic ]] || path=$RESOURCE_PATH
  BW_COMMANDS+="${BW_COMMANDS:+$'\n'}createSwaggerOperation -r -$op $BW_PROCESS $BW_APP $BW_SWAGGER_FILE $path"
done
run_bwdesign_checked "$BW_COMMANDS"
run_bwdesign "system:validate $BW_APP" >/dev/null

BW_CLIENTS=$(ls "$BW_RESOURCES/" 2>/dev/null | sed -n 's/\.httpClientResource$//p' || true)
[[ -n "$BW_CLIENTS" ]] || die "createSwaggerOperation -r did not create an HTTP Client resource"
# BW_INVOKE / BW_CALL: the invoke bwdesign added for every operation of OPERATIONS and its new name
BW_INVOKE=()
if [[ $BRIDGE_MODE == generic ]]; then
  bw_generic_match "$(perl "$BW_GENERIC_TOOL" invokes "$BW_PROCESS_FILE")" "REST reference invoke"
  BW_INVOKE=("${BW_MATCH[@]}")
  for entry in "${OPERATIONS[@]}"; do
    IFS='|' read -r method op_id path <<<"$entry"
    BW_CALL+=("$(bw_call_name "$op_id" "${BW_CALL[*]-}")")
  done
else
  BW_INVOKES=$(bw_invokes "$BW_PROCESS_FILE")
  for op in $BW_OPS; do
    invoke=$(awk -v op="$op" '$1 == op { print $2; exit }' <<<"$BW_INVOKES")
    [[ -n "$invoke" ]] || die "createSwaggerOperation -r -$op did not add an invoke activity to $BW_PROCESS_FILE"
    BW_INVOKE+=("$invoke")
    BW_CALL+=("$BW_CALL_PREFIX$(op_word "$op")")
  done
fi

echo "Configuring the ports, binding every HTTP Client host to the module property $BW_FLOGO_HOST_PROPERTY and naming the invokes $BW_CALL_PREFIX<Operation>"
BW_COMMANDS="system:configureSharedResource -n $BW_APP $BW_PACKAGE $BW_CONNECTOR port $BW_PORT"
for client in $BW_CLIENTS; do
  BW_COMMANDS+=$'\n'"system:configureSharedResource -n $BW_APP $BW_PACKAGE $client port $FLOGO_PORT"
done
BW_COMMANDS+=$'\n'"system:moduleProperty -c $BW_APP string 1"
BW_COMMANDS+=$'\n'"system:moduleProperty -u -n $BW_APP/newModuleProperty $BW_FLOGO_HOST_PROPERTY"
BW_COMMANDS+=$'\n'"system:moduleProperty -u -v $BW_APP/$BW_FLOGO_HOST_PROPERTY $FLOGO_HOST"
# The property is the bare name ("m" = module property), not <Module>/<name> as in the help example.
for client in $BW_CLIENTS; do
  BW_COMMANDS+=$'\n'"system:configureSharedResource -e $BW_APP $BW_PACKAGE $client host m $BW_FLOGO_HOST_PROPERTY"
done
for i in "${!OPERATIONS[@]}"; do
  [[ "${BW_INVOKE[$i]}" == "${BW_CALL[$i]}" ]] ||
    BW_COMMANDS+=$'\n'"system:renameActivity $BW_APP $BW_PROCESS ${BW_INVOKE[$i]} ${BW_CALL[$i]}"
done
# These edits deadlock with the startup build every time, so they wait from the start.
run_bwdesign_checked "$BW_COMMANDS" "$BWDESIGN_SETTLE"
for client in $BW_CLIENTS; do
  if ! grep -q "propName=\"$BW_FLOGO_HOST_PROPERTY\"" "$BW_RESOURCES/$client.httpClientResource"; then
    die "The host of $client is not bound to $BW_FLOGO_HOST_PROPERTY"
  fi
done
BW_INVOKES=$(bw_invokes "$BW_PROCESS_FILE")
for i in "${!OPERATIONS[@]}"; do
  IFS='|' read -r method op_id path <<<"${OPERATIONS[$i]}"
  op=$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')
  grep -qx "$op ${BW_CALL[$i]}" <<<"$BW_INVOKES" ||
    die "Invoke ${BW_CALL[$i]} (operation $op) not found in $BW_PROCESS_FILE"
done

# bw_move_invoke <name> <K>
# createSwaggerOperation -r appends the invoke to the process-level flow (after the pick,
# outside the onMessage scopes) and gives it no diagram node, and no bwdesign command can
# move an activity. Move it to the end of the flow of onMessage branch K, the innermost
# flow and so the first one to close after the onMessage tag.
bw_move_invoke() {
  local status
  set +e
  awk -v name="$1" -v k="$2" '
    NR == FNR {
      lines[FNR] = $0
      if (!msg_line && $0 ~ /<bpws:onMessage([[:space:]>]|$)/) { in_mtag = 1; mstart = FNR }
      if (in_mtag) {
        if ($0 ~ />/) { in_mtag = 0; if (n++ == k) msg_line = mstart }
      }
      if (msg_line && !flow_end && $0 ~ /<\/bpws:flow>/) flow_end = FNR
      if (!in_invoke && $0 ~ /<bpws:invoke([[:space:]>]|$)/) { in_invoke = 1; start = FNR; block = "" }
      if (in_invoke) {
        block = block "\n" $0
        if ($0 ~ /<\/bpws:invoke>/) {
          in_invoke = 0
          if (block ~ ("[[:space:]]name=\"" name "\"")) { from = start; to = FNR; found++ }
        }
      }
      next
    }
    FNR == 1 && found != 1 { print "expected one " name " invoke, found " found + 0 > "/dev/stderr"; exit 1 }
    FNR == 1 && !flow_end { print "no flow in onMessage branch " k > "/dev/stderr"; exit 1 }
    FNR == 1 && from > msg_line && from < flow_end { exit 3 }
    FNR == flow_end { for (i = from; i <= to; i++) print lines[i] }
    FNR >= from && FNR <= to { next }
    { print }
  ' "$BW_PROCESS_FILE" "$BW_PROCESS_FILE" >"$BW_PROCESS_FILE.tmp"
  status=$?
  set -e
  case "$status" in
    0) mv "$BW_PROCESS_FILE.tmp" "$BW_PROCESS_FILE" ;;
    3) rm -f "$BW_PROCESS_FILE.tmp" ;;
    *)
      rm -f "$BW_PROCESS_FILE.tmp"
      die "Could not move $1 into the flow of onMessage branch $2 in $BW_PROCESS_FILE"
      ;;
  esac
}

# bw_clone_diagram_node <src-href-suffix> <dst-href-suffix> <x> <activity>
# Diagram nodes point to activities by position in their flow. Clone the reply's node for
# the invoke, left of the reply like Business Studio.
bw_clone_diagram_node() {
  local status
  set +e
  awk -v src="$1" -v dst="$2" -v x="$3" '
    NR == FNR {
      lines[FNR] = $0
      if ($0 ~ /<children([[:space:]>]|$)/ && $0 !~ /\/>[[:space:]]*$/) {
        depth++; start[depth] = FNR; type[depth] = $0; element[depth] = ""
      } else if ($0 ~ /<element href=/ && depth > 0) {
        element[depth] = $0
      } else if ($0 ~ /<\/children>/ && depth > 0) {
        if (type[depth] ~ /type="4002"/ && index(element[depth], src "\"")) { from = start[depth]; to = FNR; found++ }
        if (index(element[depth], dst "\"")) exists++
        depth--
      }
      next
    }
    FNR == 1 && exists { exit 3 }
    FNR == 1 && found != 1 { print "expected one diagram node for " src ", found " found + 0 > "/dev/stderr"; exit 1 }
    { print }
    FNR == to {
      for (i = from; i <= to; i++) {
        line = lines[i]
        k = index(line, src "\"")
        if (k) line = substr(line, 1, k - 1) dst substr(line, k + length(src))
        out[i] = line
      }
      # The node'\''s own layoutConstraint is the last one before its closing tag
      # and can span several lines.
      for (i = to; i > from && out[i] !~ /<layoutConstraint/; i--) ;
      for (j = i; j < to; j++) gsub(/(^|[[:space:]])x="-?[0-9]+"/, " ", out[j])
      sub(/<layoutConstraint/, "<layoutConstraint x=\"" x "\"", out[i])
      for (i = from; i <= to; i++) print out[i]
    }
  ' "$BW_PROCESS_FILE" "$BW_PROCESS_FILE" >"$BW_PROCESS_FILE.tmp"
  status=$?
  set -e
  case "$status" in
    0) mv "$BW_PROCESS_FILE.tmp" "$BW_PROCESS_FILE" ;;
    3) rm -f "$BW_PROCESS_FILE.tmp" ;;
    *)
      rm -f "$BW_PROCESS_FILE.tmp"
      die "Could not add a diagram node for $4 to $BW_PROCESS_FILE"
      ;;
  esac
}

for i in "${!OPERATIONS[@]}"; do
  call=${BW_CALL[$i]}
  bw_move_invoke "$call" "${BW_BRANCH[$i]}"
  bw_branch_at "${BW_BRANCH[$i]}"
  [[ "$BRANCH_INVOKE" == "$call" && -n "$BRANCH_INDEX_invoke" ]] ||
    die "Unexpected onMessage branch ${BW_BRANCH[$i]} in $BW_PROCESS_FILE: $(bw_branch_activities "$BW_PROCESS_FILE" "${BW_BRANCH[$i]}" | tr '\n' ' ')"
  bw_clone_diagram_node "/@messages.$BRANCH_K/@activity/@activity/@activities.$BRANCH_INDEX_reply" \
    "/@messages.$BRANCH_K/@activity/@activity/@activities.$BRANCH_INDEX_invoke" 81 "$call"
done

if [[ $BRIDGE_MODE == generic ]]; then
  echo "Wiring the BW6 process: OnMessageStart -> $BW_CALL_PREFIX<Operation> -> <op>Out -> OnMessageEnd for ${#OPERATIONS[@]} operation(s)"
  BW_COMMANDS=""
  for i in "${!OPERATIONS[@]}"; do
    bw_branch_at "${BW_BRANCH[$i]}"
    BW_COMMANDS+="${BW_COMMANDS:+$'\n'}system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_START ${BW_CALL[$i]}"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS ${BW_CALL[$i]} $BRANCH_REPLY"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_REPLY $BRANCH_END"
  done
  run_bwdesign_checked "$BW_COMMANDS"
  echo "Mapping the calls (path and query parameters, body) and the replies"
  bw_generic_bind bridge
else
  echo "Wiring the BW6 process: OnMessageStart -> $BW_CALL_PREFIX<Method> -> <op>Out -> OnMessageEnd for $BW_OPS"
  # configureActivity -nv only writes literals, and -n maps by part name (the query parameter
  # ends up in the URL), so the request field is set to this marker and bw_map_request_field
  # then maps it from the caller's request.
  BW_REQUEST_MARKER="__bridge_request_${REQUEST_FIELD}__"
  BW_COMMANDS=""
  for op in $BW_OPS; do
    call="$BW_CALL_PREFIX$(op_word "$op")"
    bw_branch "$op"
    BW_COMMANDS+="${BW_COMMANDS:+$'\n'}system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_START $call"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $call $BRANCH_REPLY"
    BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_REPLY $BRANCH_END"
    # Sets the JSON body field or the query parameter, whichever the operation has.
    BW_COMMANDS+=$'\n'"system:configureActivity -nv $BW_APP $BW_PROCESS $call $REQUEST_FIELD \"$BW_REQUEST_MARKER\""
    BW_COMMANDS+=$'\n'"system:configureActivity -nv $BW_APP $BW_PROCESS $call activityTimeout $BW_CALL_TIMEOUT_MS"
    # Maps the parts by name: the Flogo reply (item) becomes the BW6 reply.
    BW_COMMANDS+=$'\n'"system:configureActivity -n $BW_APP $BW_PROCESS $BRANCH_REPLY $call"
  done
  run_bwdesign_checked "$BW_COMMANDS"
fi

# bw_map_request_field <invoke> <operation>
# Replaces the marker literal of the request field in the invoke's mapping (the inputBinding
# shown by the mapper and the partBinding used at runtime) with the same field of the
# operation's onMessage request: $post/item/<Request>/user, or for a query parameter
# $get/parameters/<GetParameters>/user. The source element comes from the WSDL message of
# the onMessage operation.
bw_map_request_field() {
  local status
  set +e
  BW_CALL="$1" BW_OP="$2" BW_FIELD="$REQUEST_FIELD" BW_MARKER="$BW_REQUEST_MARKER" perl -0pe '
    BEGIN { ($call, $op, $field, $marker) = @ENV{qw(BW_CALL BW_OP BW_FIELD BW_MARKER)} }
    sub fail { print STDERR "$_[0]\n"; exit 1 }
    sub dec { my $s = shift; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&quot;/"/g; $s =~ s/&apos;/\x27/g;
      $s =~ s/&#10;/\n/g; $s =~ s/&#13;/\r/g; $s =~ s/&#9;/\t/g; $s =~ s/&amp;/&/g; $s }
    sub enc_text { my $s = shift; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s }
    sub enc_attr { my $s = enc_text(shift); $s =~ s/"/&quot;/g; $s =~ s/\n/&#10;/g; $s =~ s/\r/&#13;/g; $s =~ s/\t/&#9;/g; $s }
    sub attr { my ($tag, $name) = @_; $tag =~ /\s\Q$name\E="([^"]*)"/ ? $1 : undef }
    sub local_name { my $s = shift; $s =~ s/^[^:]*://; $s }
    # Prefix of a namespace in a stylesheet, declared when missing ("" for no namespace).
    sub ns_prefix {
      my ($xsl, $ns) = @_;
      return "" unless defined $ns;
      return "$1:" if $$xsl =~ /<xsl:stylesheet\b[^>]*\sxmlns:(\w+)="\Q$ns\E"/;
      $$xsl =~ s/(<xsl:stylesheet\b)/$1 xmlns:bwsrc="$ns"/;
      return "bwsrc:";
    }
    sub field_prefix {
      my $xsl = shift;
      return "" if $field_ns eq "none";
      return $field_ns eq "source" ? ns_prefix($xsl, $source{$part}[0]) : "$field_ns:";
    }
    # Designer mapping: <part><p:Element><p:field>marker
    sub map_full {
      my $xsl = dec(shift);
      return undef unless $xsl =~ /<(\w+)><(?:(\w+):)?(\w+)><(?:(\w+):)?\Q$field\E>$literal/;
      my ($target_prefix, $user_prefix) = ($2, $4);
      $part = $1;
      fail("the $op request has no $part part") unless $source{$part};
      # The field is in the namespace of its element (qualified) or in none.
      $field_ns = !defined $user_prefix ? "none" :
        (defined $target_prefix && $user_prefix eq $target_prefix) ? "source" : $user_prefix;
      my $element = ns_prefix(\$xsl, $source{$part}[0]) . $source{$part}[1];
      my $path = "\$$var/$part/$element/" . field_prefix(\$xsl) . $field;
      $xsl =~ s/$literal/<xsl:value-of select="$path"\/>/;
      $xsl =~ s/(<xsl:stylesheet\b[^>]*>)/$1<xsl:param name="$var"\/>/ unless $xsl =~ /<xsl:param name="\Q$var\E"\/>/;
      return enc_text($xsl);
    }
    # Runtime mapping of the part: <p:Element><p:field>marker, the part is $<variable>.<part>
    sub map_part {
      my $xsl = dec(shift);
      return undef unless $xsl =~ $literal;
      fail("partBinding before inputBinding in $call") unless defined $part;
      my $path = "\$$var.$part/" . field_prefix(\$xsl) . $field;
      $xsl =~ s/$literal/<xsl:value-of select="$path"\/>/;
      $xsl =~ s/(<xsl:stylesheet\b[^>]*>)(\s*)/$1$2<xsl:param name="$var.$part"\/>$2/
        unless $xsl =~ /<xsl:param name="\Q$var.$part\E"\/>/;
      return enc_attr($xsl);
    }

    # Source: the onMessage variable and the element of each part of its WSDL input message.
    $literal = qr/<xsl:value-of select="&quot;\Q$marker\E&quot;"\/>/;
    while (/<bpws:onMessage\b([^>]*)>/g) {
      my $tag = $1;
      next unless (attr($tag, "operation") // "") eq $op;
      ($var, $port_type) = (attr($tag, "variable"), local_name(attr($tag, "portType") // ""));
    }
    fail("no onMessage for operation $op") unless defined $var && length $port_type;
    /<wsdl:portType name="\Q$port_type\E"[^>]*>(.*?)<\/wsdl:portType>/s or fail("no WSDL port type $port_type");
    my $operations = $1;
    $operations =~ /<wsdl:operation name="\Q$op\E"[^>]*>(.*?)<\/wsdl:operation>/s or fail("no operation $op in $port_type");
    my $operation = $1;
    $operation =~ /<wsdl:input\b([^>]*)>/ or fail("no input of $port_type/$op");
    my $message = local_name(attr($1, "message") // "");
    /<wsdl:message name="\Q$message\E">(.*?)<\/wsdl:message>/s or fail("no WSDL message $message");
    my $parts = $1;
    while ($parts =~ /<wsdl:part\b([^>]*)>/g) {
      my $tag = $1;
      my ($name, $element) = (attr($tag, "name"), attr($tag, "element"));
      next unless defined $name && defined $element;
      my ($prefix, $local) = $element =~ /:/ ? split(/:/, $element, 2) : (undef, $element);
      my $ns;
      if (defined $prefix) {
        ($ns) = /<wsdl:definitions\b[^>]*\sxmlns:\Q$prefix\E="([^"]*)"/;
        fail("namespace of $element not found") unless defined $ns;
      }
      $source{$name} = [$ns, $local];
    }

    $count = 0;
    s{(<bpws:invoke\b[^>]*\sname="\Q$call\E"[^>]*>)(.*?)(</bpws:invoke>)}{
      my ($open, $body, $close) = ($1, $2, $3);
      my ($full, $runtime) = (0, 0);
      $count++;
      $body =~ s{(<tibex:inputBinding\b[^>]*>)(.*?)(</tibex:inputBinding>)}{
        my ($a, $b, $c) = ($1, $2, $3); my $new = map_full($b); $full++ if defined $new; $a . ($new // $b) . $c
      }se;
      $body =~ s{(<tibex:partBinding expression=")([^"]*)(")}{
        my ($a, $b, $c) = ($1, $2, $3); my $new = map_part($b); $runtime++ if defined $new; $a . ($new // $b) . $c
      }ge;
      fail("expected one designer and one runtime mapping of $field in $call, found $full and $runtime")
        unless $full == 1 && $runtime == 1;
      fail("$call still sets $field to $marker") if index($body, $marker) >= 0;
      "$open$body$close"
    }se;
    fail("expected one $call invoke, found $count") unless $count == 1;
  ' "$BW_PROCESS_FILE" >"$BW_PROCESS_FILE.tmp"
  status=$?
  set -e
  if [[ $status -ne 0 ]]; then
    rm -f "$BW_PROCESS_FILE.tmp"
    die "Could not map the caller's $REQUEST_FIELD to $1 in $BW_PROCESS_FILE"
  fi
  mv "$BW_PROCESS_FILE.tmp" "$BW_PROCESS_FILE"
}

if [[ $BRIDGE_MODE == message ]]; then
  for op in $BW_OPS; do
    call="$BW_CALL_PREFIX$(op_word "$op")"
    bw_map_request_field "$call" "$op"
    echo "Mapped the caller's $REQUEST_FIELD to $call"
  done
fi

bw_validate_module "$BW_APP"
bw_require_capabilities "$BW_WORKSPACE/$BW_APP/META-INF/MANIFEST.MF" \
  'com.tibco.bw.model; filter:="(name=bwext)"' \
  'com.tibco.bw.sharedresource.model; filter:="(name=bw.httpconnector)"' \
  'com.tibco.bw.sharedresource.model; filter:="(name=bw.httpclient)"' \
  'com.tibco.bw.binding.model; filter:="(name=bw.rest)"' \
  'com.tibco.bw.binding.model; filter:="(name=bw.rest.reference.binding)"'

# Platform profile: a copy of the application profile in which FlogoHost reads the FLOGO_HOST
# environment variable. BW6 in containers only substitutes #TOKEN# values with environment variables, and
# the export resets a profile value to the module default unless isOverride is true.
# bwdesign adds module properties to the application profile only on system:export, so the
# entry is added here when it is not there yet.
echo "Creating the application profile $BW_PLATFORM_PROFILE ($BW_FLOGO_HOST_PROPERTY=#$BW_FLOGO_HOST_TOKEN#)"
APP_META_INF="$BW_WORKSPACE/$BW_APP.application/META-INF"
[[ -f "$APP_META_INF/default.substvar" ]] || die "Application profile not found: $APP_META_INF/default.substvar"
BW_MODULE="$BW_APP" BW_PROPERTY="$BW_FLOGO_HOST_PROPERTY" BW_TOKEN="$BW_FLOGO_HOST_TOKEN" perl -0pe '
  my $name = "//$ENV{BW_MODULE}//$ENV{BW_PROPERTY}";
  my $value = "#$ENV{BW_TOKEN}#";
  if (index($_, "<name>$name</name>") >= 0) {
    s{(<name>\Q$name\E</name>\s*<value>)[^<]*(</value>.*?<isOverride>)false(</isOverride>)}{$1$value$2true$3}s;
  } else {
    s{(\n?)(\s*)</globalVariables>}{$1\t\t<globalVariable>\n\t\t\t<name>$name</name>\n\t\t\t<value>$value</value>\n\t\t\t<deploymentSettable>false</deploymentSettable>\n\t\t\t<serviceSettable>false</serviceSettable>\n\t\t\t<type>String</type>\n\t\t\t<isOverride>true</isOverride>\n\t\t\t<useLookupValue>false</useLookupValue>\n\t\t</globalVariable>\n$2</globalVariables>}s;
  }
' "$APP_META_INF/default.substvar" >"$APP_META_INF/$BW_PLATFORM_PROFILE"
if ! grep -q "<value>#$BW_FLOGO_HOST_TOKEN#</value>" "$APP_META_INF/$BW_PLATFORM_PROFILE"; then
  rm -f "$APP_META_INF/$BW_PLATFORM_PROFILE"
  die "Could not set $BW_FLOGO_HOST_PROPERTY in $APP_META_INF/$BW_PLATFORM_PROFILE"
fi

step_done "$start_e2e" "design the BW6 $ROLE app..."
echo "-- Created BW6 module $BW_APP in $BW_WORKSPACE ($BW_OPS_TEXT)"
