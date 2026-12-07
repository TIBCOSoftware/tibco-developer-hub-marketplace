#!/bin/bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/0-common-script-functions.sh"

# Designs the BW6 app with bwdesign in an isolated Eclipse workspace.
# One process with an onMessage branch per bridged operation (see parse_api).
#   role "service": BW6 API -> replies {"message": "<reply>"} (called by the Flogo -> BW6 bridge)
#   role "bridge":  BW6 API -> calls the same operation of the Flogo API with user=<reply> (JSON
#                   body or query parameter) -> replies with the Flogo reply (BW6 -> Flogo bridge).
#                   The Flogo host is the module property FlogoHost (default.substvar: localhost,
#                   docker.substvar: #FLOGO_HOST#), used by one HTTP Client per operation.
ROLE="${1:-service}"
API_FILE="${2:-$DEFAULT_API_FILE}"
BW_WORKSPACE="${3:-$BRIDGE_ROOT_DIR/generated/bw-workspace}"
BW_APP="${4:-}"
BW_PORT="${5:-8089}"
# role service: reply text; role bridge: the user name BW6 sends to Flogo
BW_REPLY_TEXT="${6:-}"
FLOGO_PORT="${7:-9998}"
FLOGO_HOST="${8:-localhost}"
BWDESIGN_CLI="${9:-${BWDESIGN_CLI:-$DEFAULT_BWDESIGN_CLI}}"
start_e2e=$(date +%s)

case "$ROLE" in
  service) BW_REPLY_TEXT=${BW_REPLY_TEXT:-Hello Flogo} ;;
  bridge) BW_REPLY_TEXT=${BW_REPLY_TEXT:-BW} ;;
  *) die "Invalid role: $ROLE (expected service or bridge)" ;;
esac
API_FILE=$(abs_path "$API_FILE")
BWDESIGN_CLI=$(resolve_cli "$BWDESIGN_CLI")
validate_api "$API_FILE"
parse_api "$API_FILE"
require_bw_contract "$ROLE" "$API_FILE"
[[ -n "$BW_APP" ]] || BW_APP="${API_NAME}BW"
BW_VERSION="1.0.0"
BW_PACKAGE=$(printf '%s' "$BW_APP" | tr '[:upper:]' '[:lower:]')
BW_PROCESS="${BW_PACKAGE}.${BW_APP}"
BW_CALL_PREFIX="CallFlogo"
# The REST reference invoke requires a dynamicConfigurations element; a timeout is
# the one child that keeps the HTTP Client resource in charge of host and port.
BW_CALL_TIMEOUT_MS=60000
BW_SWAGGER_FILE="${API_BASENAME}.json"
BW_OPS=""
for entry in "${OPERATIONS[@]}"; do
  IFS='|' read -r method op_id user_in <<<"$entry"
  BW_OPS="$BW_OPS${BW_OPS:+ }$(printf '%s' "$method" | tr '[:upper:]' '[:lower:]')"
done

step_banner "Designing the BW6 $ROLE app: $BW_APP"
if [[ $ROLE == service ]]; then
  settings_banner \
    "Role" "$ROLE" \
    "API definition" "$API_FILE" \
    "BW workspace" "$BW_WORKSPACE" \
    "BW6 app" "$BW_APP" \
    "Process" "$BW_PROCESS" \
    "Resource path" "$RESOURCE_PATH" \
    "Operations" "$(api_operations_text)" \
    "BW6 port" "$BW_PORT" \
    "Reply" "{\"$REPLY_FIELD\":\"$BW_REPLY_TEXT\"}" \
    "bwdesign CLI" "$BWDESIGN_CLI"
else
  settings_banner \
    "Role" "$ROLE" \
    "API definition" "$API_FILE" \
    "BW workspace" "$BW_WORKSPACE" \
    "BW6 app" "$BW_APP" \
    "Process" "$BW_PROCESS" \
    "Resource path" "$RESOURCE_PATH" \
    "Operations" "$(api_operations_text)" \
    "BW6 port" "$BW_PORT" \
    "Request sent to Flogo" "$REQUEST_FIELD=$BW_REPLY_TEXT (same method, body or query as the API)" \
    "Flogo host ($BW_FLOGO_HOST_PROPERTY)" "$FLOGO_HOST" \
    "Flogo port" "$FLOGO_PORT" \
    "Platform profile" "$BW_PLATFORM_PROFILE ($BW_FLOGO_HOST_PROPERTY=#$BW_FLOGO_HOST_TOKEN#)" \
    "bwdesign CLI" "$BWDESIGN_CLI"
fi

require_cli "bwdesign CLI" "$BWDESIGN_CLI"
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

# bw_branch <operation>: sets BRANCH_K (onMessage position), BRANCH_START, BRANCH_END and
# BRANCH_REPLY, plus BRANCH_INDEX_<kind> positions for the reply and invoke when present.
bw_branch() {
  local op kind name position=0 k=0
  BRANCH_K=""; BRANCH_START=""; BRANCH_END=""; BRANCH_REPLY=""; BRANCH_INVOKE=""
  BRANCH_INDEX_reply=""; BRANCH_INDEX_invoke=""
  for op in $(bw_pick_operations "$BW_PROCESS_FILE"); do
    [[ "$op" != "$1" ]] || BRANCH_K=$k
    k=$((k + 1))
  done
  [[ -n "$BRANCH_K" ]] || die "No onMessage branch for operation $1 in $BW_PROCESS_FILE"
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
    die "Unexpected onMessage branch for $1 in $BW_PROCESS_FILE: $(bw_branch_activities "$BW_PROCESS_FILE" "$1" | tr '\n' ' ')"
  fi
}

echo "Creating BW6 app: $BW_APP"
run_bwdesign_checked "system:createBWApplicationModule $BW_APP $BW_APP $BW_VERSION"
BW_PROCESS_FILE="$BW_WORKSPACE/$BW_APP/Processes/$BW_PACKAGE/$BW_APP.bwp"
BW_RESOURCES="$BW_WORKSPACE/$BW_APP/Resources/$BW_PACKAGE"

# createSwaggerOperation resolves the spec relative to the module's
# "Service Descriptors" folder (not the workspace, as its help claims).
bw_api_copy "$API_FILE" "$BW_WORKSPACE/$BW_APP/Service Descriptors/$BW_SWAGGER_FILE"
echo "Adding the BW6 REST service ($BW_OPS on $RESOURCE_PATH)"
run_bwdesign_checked "createSwaggerOperation -s -all $BW_PROCESS $BW_APP $BW_SWAGGER_FILE $RESOURCE_PATH"
# A read-only session lets the auto-build of the generated artifacts finish;
# otherwise the next editing command usually deadlocks with that build.
run_bwdesign "system:validate $BW_APP" >/dev/null

BW_CONNECTOR=$(ls "$BW_RESOURCES/" 2>/dev/null | sed -n 's/\.httpConnResource$//p' | head -1 || true)
[[ -n "$BW_CONNECTOR" ]] || die "createSwaggerOperation did not create an HTTP connector"
for op in $BW_OPS; do
  bw_branch "$op"
done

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
  echo "-- Created BW6 module $BW_APP in $BW_WORKSPACE (operations: $BW_OPS)"
  exit 0
fi

# Each createSwaggerOperation -r adds one REST reference: an HTTP Client resource, a partner
# link and an invoke named after the operation.
echo "Adding the BW6 REST references to Flogo ($BW_OPS)"
BW_COMMANDS=""
for op in $BW_OPS; do
  BW_COMMANDS+="${BW_COMMANDS:+$'\n'}createSwaggerOperation -r -$op $BW_PROCESS $BW_APP $BW_SWAGGER_FILE $RESOURCE_PATH"
done
run_bwdesign_checked "$BW_COMMANDS"
run_bwdesign "system:validate $BW_APP" >/dev/null

BW_CLIENTS=$(ls "$BW_RESOURCES/" 2>/dev/null | sed -n 's/\.httpClientResource$//p' || true)
[[ -n "$BW_CLIENTS" ]] || die "createSwaggerOperation -r did not create an HTTP Client resource"
BW_INVOKES=$(bw_invokes "$BW_PROCESS_FILE")

echo "Configuring the ports, binding every HTTP Client host to the module property $BW_FLOGO_HOST_PROPERTY and naming the invokes $BW_CALL_PREFIX<Method>"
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
for op in $BW_OPS; do
  invoke=$(awk -v op="$op" '$1 == op { print $2; exit }' <<<"$BW_INVOKES")
  [[ -n "$invoke" ]] || die "createSwaggerOperation -r -$op did not add an invoke activity to $BW_PROCESS_FILE"
  call="$BW_CALL_PREFIX$(op_word "$op")"
  [[ "$invoke" == "$call" ]] || BW_COMMANDS+=$'\n'"system:renameActivity $BW_APP $BW_PROCESS $invoke $call"
done
# These edits deadlock with the startup build every time, so they wait from the start.
run_bwdesign_checked "$BW_COMMANDS" "$BWDESIGN_SETTLE"
for client in $BW_CLIENTS; do
  if ! grep -q "propName=\"$BW_FLOGO_HOST_PROPERTY\"" "$BW_RESOURCES/$client.httpClientResource"; then
    die "The host of $client is not bound to $BW_FLOGO_HOST_PROPERTY"
  fi
done
BW_INVOKES=$(bw_invokes "$BW_PROCESS_FILE")
for op in $BW_OPS; do
  call="$BW_CALL_PREFIX$(op_word "$op")"
  grep -qx "$op $call" <<<"$BW_INVOKES" || die "Invoke $call (operation $op) not found in $BW_PROCESS_FILE"
done

# bw_move_invoke <name> <operation>
# createSwaggerOperation -r appends the invoke to the process-level flow (after the pick,
# outside the onMessage scopes) and gives it no diagram node, and no bwdesign command can
# move an activity. Move it to the end of the flow of the operation's onMessage branch, the
# innermost flow and so the first one to close after the onMessage tag.
bw_move_invoke() {
  local status
  set +e
  awk -v name="$1" -v op="$2" '
    NR == FNR {
      lines[FNR] = $0
      if (!msg_line && $0 ~ /<bpws:onMessage[[:space:]>]/) { mtag = ""; in_mtag = 1; mstart = FNR }
      if (in_mtag) {
        mtag = mtag " " $0
        if ($0 ~ />/) { in_mtag = 0; if (mtag ~ ("[[:space:]]operation=\"" op "\"")) msg_line = mstart }
      }
      if (msg_line && !flow_end && $0 ~ /<\/bpws:flow>/) flow_end = FNR
      if (!in_invoke && $0 ~ /<bpws:invoke[[:space:]>]/) { in_invoke = 1; start = FNR; block = "" }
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
    FNR == 1 && !flow_end { print "no onMessage flow for operation " op > "/dev/stderr"; exit 1 }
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
      die "Could not move $1 into the onMessage flow of operation $2 in $BW_PROCESS_FILE"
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
      if ($0 ~ /<children[[:space:]>]/ && $0 !~ /\/>[[:space:]]*$/) {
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

for op in $BW_OPS; do
  call="$BW_CALL_PREFIX$(op_word "$op")"
  bw_move_invoke "$call" "$op"
  bw_branch "$op"
  [[ "$BRANCH_INVOKE" == "$call" && -n "$BRANCH_INDEX_invoke" ]] ||
    die "Unexpected onMessage branch for $op in $BW_PROCESS_FILE: $(bw_branch_activities "$BW_PROCESS_FILE" "$op" | tr '\n' ' ')"
  bw_clone_diagram_node "/@messages.$BRANCH_K/@activity/@activity/@activities.$BRANCH_INDEX_reply" \
    "/@messages.$BRANCH_K/@activity/@activity/@activities.$BRANCH_INDEX_invoke" 81 "$call"
done

echo "Wiring the BW6 process: OnMessageStart -> $BW_CALL_PREFIX<Method> -> <op>Out -> OnMessageEnd for $BW_OPS"
BW_COMMANDS=""
for op in $BW_OPS; do
  call="$BW_CALL_PREFIX$(op_word "$op")"
  bw_branch "$op"
  BW_COMMANDS+="${BW_COMMANDS:+$'\n'}system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_START $call"
  BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $call $BRANCH_REPLY"
  BW_COMMANDS+=$'\n'"system:linkActivity -c $BW_APP $BW_PROCESS $BRANCH_REPLY $BRANCH_END"
  # Maps the JSON body field or the query parameter, whichever the operation has.
  BW_COMMANDS+=$'\n'"system:configureActivity -nv $BW_APP $BW_PROCESS $call $REQUEST_FIELD \"$BW_REPLY_TEXT\""
  BW_COMMANDS+=$'\n'"system:configureActivity -nv $BW_APP $BW_PROCESS $call activityTimeout $BW_CALL_TIMEOUT_MS"
  # Maps the parts by name: the Flogo reply (item) becomes the BW6 reply.
  BW_COMMANDS+=$'\n'"system:configureActivity -n $BW_APP $BW_PROCESS $BRANCH_REPLY $call"
done
run_bwdesign_checked "$BW_COMMANDS"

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
echo "-- Created BW6 module $BW_APP in $BW_WORKSPACE (operations: $BW_OPS)"
