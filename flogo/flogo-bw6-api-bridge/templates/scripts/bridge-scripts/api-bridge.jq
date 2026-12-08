# jq library of the generic bridge (any API): jq -L <bridge-scripts> 'include "api-bridge"; ...'
#
# bridge_api turns a Swagger 2.0 or OpenAPI 3.x definition into the API both generated apps implement:
#   {spec: <Swagger 2.0 definition>, skipped: [{method, path, reason}], notes: [<text>]}
# Both apps (and the tests) use the same spec, so the bridge forwards every operation unchanged:
#   - every GET, POST, PUT, PATCH and DELETE operation with a JSON (or no) request body and reply
#   - the basePath (OpenAPI 3: the path of the first server URL) is part of every path
#   - path and query parameters, a JSON body and one reply: 200 with the schema of the first 2xx
#     response (or of the default response); the error responses are left out
#   - header and cookie parameters, security, XML hints and validation constraints (including the
#     required properties of a schema) are left out, and an
#     array query parameter becomes a string (BW6 cannot import array query parameters)
# bridge_model lists the operations of that spec with a sample request and the expected reply.

def bridge_methods: ["get", "post", "put", "patch", "delete"];

def ref_path: ltrimstr("#/") | split("/") | map(gsub("~1"; "/") | gsub("~0"; "~"));

# deref($root): the target of a local $ref (followed repeatedly), otherwise the value itself.
def deref($root):
  def go($n):
    if $n < 20 and type == "object" and (.["$ref"] | type) == "string" and (.["$ref"] | startswith("#/"))
    then (. as $p | try ($root | getpath($p["$ref"] | ref_path)) catch null) as $t
      | if $t == null then . else $t | go($n + 1) end
    else . end;
  go(0);

def is_json_media: test("json"; "i") or . == "*/*";

# clean_schema: a schema without what the bridge does not need and BW6 or Flogo cannot import.
def clean_schema:
  if type != "object" then .
  elif (.["$ref"] | type) == "string" then {"$ref": .["$ref"]}
  elif ((.oneOf // .anyOf) | type) == "array" and ((.oneOf // .anyOf) | length) > 0 then
    (.oneOf // .anyOf)[0] | clean_schema
  else
    (if (.type | type) == "array" then .type = ([.type[] | select(. != "null")][0] // "string") else . end)
    # Without "required", BW6 accepts a reply without a property the sample leaves out (see sample).
    | del(.xml, .required, .pattern, .minimum, .maximum, .exclusiveMinimum, .exclusiveMaximum, .minLength, .maxLength,
          .minItems, .maxItems, .uniqueItems, .multipleOf, .minProperties, .maxProperties, .readOnly,
          .writeOnly, .nullable, .deprecated, .externalDocs, .not, .const, .examples, .oneOf, .anyOf)
    | (if .type == "string" then del(.format) else . end)
    | (if (.properties | type) == "object" then .properties |= map_values(clean_schema) else . end)
    | (if (.items | type) == "array" then .items = (.items[0] // {}) else . end)
    | (if (.items | type) == "object" then .items |= clean_schema else . end)
    | (if (.allOf | type) == "array" then .allOf |= map(clean_schema) else . end)
    | (if (.additionalProperties | type) == "object" then .additionalProperties |= clean_schema else . end)
  end;

# OpenAPI 3.x -> Swagger 2.0 (only what the bridge uses).
def oas3_to_swagger2:
  . as $root
  | def fix_refs: walk(if type == "object" and (.["$ref"] | type) == "string"
      then .["$ref"] |= sub("^#/components/schemas/"; "#/definitions/") else . end);
    def json_schema: (.content // {}) | to_entries | map(select(.key | is_json_media)) | first | .value.schema;
    def media_types: (.content // {}) | keys;
    def server_path:
      (($root.servers // [])[0] // {}) as $s
      | ($s.url // "/")
      | reduce (($s.variables // {}) | to_entries[]) as $v (.; gsub("\\{" + $v.key + "\\}"; ($v.value.default // "") | tostring))
      | sub("^[a-zA-Z][a-zA-Z0-9+.-]*://[^/]*"; "") | if . == "" then "/" else . end;
    def param2:
      deref($root)
      | (.schema // {} | deref($root)) as $s
      | {name, in, required: (.required // (.in == "path"))}
        + ($s | {type: (.type // "string")} + (if .format then {format} else {} end)
              + (if .enum then {enum} else {} end) + (if .default != null then {default} else {} end)
              + (if .items then {items: (.items | deref($root))} else {} end))
        + (if .description then {description} else {} end);
  {swagger: "2.0", info: ($root.info // {title: "API", version: "1.0"}), basePath: server_path,
   paths: ($root.paths // {} | map_values(
     with_entries(
       if .key == "parameters" then .value |= map(param2)
       elif (.key | IN(bridge_methods[], "head", "options", "trace")) then
         .value |= (
           . as $op
           | ($op.requestBody // null | if . == null then null else deref($root) end) as $rb
           | {operationId, summary, description}
           | with_entries(select(.value != null))
           + {parameters: ([($op.parameters // [])[] | param2]
               + (if $rb == null then []
                  elif ($rb | json_schema) != null then
                    [{name: "body", in: "body", required: ($rb.required // false), schema: ($rb | json_schema)}]
                  else [{name: "body", in: "body", "x-bridge-media": ($rb | media_types)}] end)),
              responses: (($op.responses // {}) | map_values(deref($root)
                | if json_schema != null then {description: (.description // ""), schema: json_schema}
                  elif (media_types | length) > 0 then {description: (.description // ""), "x-bridge-media": media_types}
                  else {description: (.description // "")} end))})
       else . end))),
   definitions: ($root.components.schemas // {})}
  | fix_refs;

# Definitions referenced by a value, transitively ($graph: name -> directly referenced names).
def def_refs: [.. | objects | .["$ref"]? | strings | select(startswith("#/definitions/")) | ltrimstr("#/definitions/")] | unique;
def closure($graph):
  {seen: [], todo: .}
  | until(.todo | length == 0;
      .todo[0] as $n | .todo |= .[1:]
      | if (.seen | index([$n])) then . else .seen += [$n] | .todo += ($graph[$n] // []) end)
  | .seen;

# free_form($root): a schema without properties (a map or any JSON), which BW6 cannot represent.
def free_form($root): deref($root) | type == "object" and (has("allOf") | not) and (.type == "object" or .type == null)
  and ((.properties // {}) | length) == 0 and (has("items") | not);

def bridge_api:
  (if (.openapi | type) == "string" then oas3_to_swagger2 else . end) as $root
  | ($root.basePath // "/" | sub("/+$"; "")) as $base
  | ($root.definitions // {} | map_values(def_refs)) as $graph
  | [$graph | keys[] | . as $d | select([$graph[$d][]] | closure($graph) | index([$d]))] as $recursive
  | ($root.consumes // []) as $consumes
  | ($root.produces // []) as $produces
  | [($root.paths // {}) | to_entries[] | .key as $path | (.value // {} | deref($root)) as $item
     | ($item | to_entries[] | select(.key | IN(bridge_methods[], "head", "options", "trace")))
     | .key as $method | (.value // {}) as $op
     | (($item.parameters // []) | map(deref($root))) as $path_params
     | (($op.parameters // []) | map(deref($root))) as $op_params
     | ([$path_params[] | select(. as $p | any($op_params[]; .name == $p.name and .in == $p.in) | not)] + $op_params) as $params
     | ([$params[] | select(.in == "body")][0]) as $body
     | ($op.responses // {}) as $responses
     | ([$responses | keys[] | select(test("^2[0-9][0-9]$"))] | sort | first) as $code
     | (if $code != null then $responses[$code] elif $responses.default then $responses.default else null end
        | if . == null then null else deref($root) end) as $reply
     | ($op.consumes // $consumes) as $op_consumes
     | ($op.produces // $produces) as $op_produces
     | ([$body.schema, $reply.schema] | def_refs | closure($graph)) as $used
     | (if ($method | IN("head", "options", "trace")) then "the bridges cover GET, POST, PUT, PATCH and DELETE"
        elif any($params[]; .in == "formData") then "form data and file uploads are not bridged"
        elif $body != null and ($body.schema == null or (($op_consumes | length) > 0 and (any($op_consumes[]; is_json_media) | not)))
          then "the request body is not JSON (\(($body["x-bridge-media"] // $op_consumes) | join(", ")))"
        elif $reply.schema != null and ($reply.schema.type == "file" or (($op_produces | length) > 0 and (any($op_produces[]; is_json_media) | not)))
          then "the reply is not JSON (\(($op_produces) | join(", ")))"
        elif $reply != null and $reply.schema == null and ($reply["x-bridge-media"] | length) > 0
          then "the reply is not JSON (\($reply["x-bridge-media"] | join(", ")))"
        elif $body.schema != null and ($body.schema | free_form($root))
          then "the request body is a free-form JSON object (map), which BW6 cannot represent"
        elif $reply.schema != null and ($reply.schema | free_form($root))
          then "the reply is a free-form JSON object (map), which BW6 cannot represent"
        elif any($used[]; . as $d | $recursive | index([$d])) then "its schema refers to itself (\([$used[] | select(. as $d | $recursive | index([$d]))] | join(", ")))"
        else null end) as $skip
     | {path: ($base + (if ($path | startswith("/")) then $path else "/" + $path end)), method: $method, skip: $skip,
        headers: [$params[] | select(.in == "header" or .in == "cookie") | .name],
        op: {operationId: $op.operationId, summary: $op.summary, description: $op.description}
          + {parameters: ([$params[] | select(.in == "path" or .in == "query")
                | {name, in, required: (if .in == "path" then true else (.required // false) end), type: (.type // "string")}
                  + (if .description then {description} else {} end)
                  + (if .type == "array" then
                       {type: "string"}
                       + (if (.items.enum | type) == "array" then {enum: .items.enum} else {} end)
                       + (if .default != null then {default: (if (.default | type) == "array" then .default | map(tostring) | join(",") else .default | tostring end)} else {} end)
                     else
                       (if .format and .type != "string" then {format} else {} end)
                       + (if .enum then {enum} else {} end)
                       + (if .default != null and (.default | type) != "object" and (.default | type) != "array" then {default} else {} end)
                     end)]
              + (if $body == null then [] else [{name: "body", in: "body", required: ($body.required // false), schema: ($body.schema | clean_schema)}] end)),
             responses: {"200": ({description: ($reply.description // "OK")}
               + (if $reply.schema != null then {schema: ($reply.schema | clean_schema)} else {} end))}}
          | with_entries(select(.value != null))}]
  | . as $ops
  | (reduce ($ops[] | select(.skip == null)) as $o ({}; .[$o.path][$o.method] = $o.op)) as $paths
  # Unique operationIds (generated when missing): Flogo names its flows after them.
  | ([$paths | to_entries[] | .key as $p | .value | to_entries[] | {path: $p, method: .key, id: .value.operationId}]
     | reduce .[] as $o ({ids: [], list: []};
         (($o.id // "") | if test("^[A-Za-z][A-Za-z0-9_]*$") then . else
             ($o.method + ($o.path | [scan("[A-Za-z0-9]+")] | map((.[:1] | ascii_upcase) + .[1:]) | join(""))) end) as $id
         | .ids as $ids
         | ([range(0; 1000) | (if . == 0 then $id else "\($id)\(.)" end) | select(. as $c | $ids | index([$c]) | not)][0]) as $unique
         | .ids += [$unique] | .list += [$o + {id: $unique}])
     | .list) as $named
  | (reduce $named[] as $o ($paths; .[$o.path][$o.method].operationId = $o.id)) as $paths
  | ([($paths[][] | (.parameters // [])[] | select(.in == "body") | .schema), ($paths[][] | .responses["200"].schema)]
     | def_refs | closure($graph)) as $kept
  | {spec: {swagger: "2.0",
            info: ({title: ($root.info.title // "API"), version: (($root.info.version // "1.0") | tostring)}
              + (if $root.info.description then {description: $root.info.description} else {} end)),
            basePath: "/", schemes: ["http"], consumes: ["application/json"], produces: ["application/json"],
            paths: $paths,
            definitions: (($root.definitions // {}) | with_entries(select(.key as $k | $kept | index([$k])) | .value |= clean_schema))},
     skipped: [$ops[] | select(.skip != null) | {method: (.method | ascii_upcase), path, reason: .skip}],
     notes: ([$ops[] | select(.skip == null and (.headers | length) > 0) | .headers[]] | unique
       | if length > 0 then ["header parameters are not bridged: \(join(", "))"] else [] end)
       + (if [$root.paths // {} | .[][] | objects | .parameters? // [] | .[] | deref($root) | select(.in == "query" and .type == "array")] | length > 0
          then ["array query parameters are bridged as one string (e.g. a comma-separated list)"] else [] end)
       + (if [$paths[][] | (.parameters // [])[] | select(.in == "query" and .name == "fields")] | length > 0
          then ["BW6 applies a \"fields\" query parameter to the reply as a sparse fieldset (only the listed properties are kept)"] else [] end)}
  | if (.spec.definitions | length) == 0 then .spec |= del(.definitions) else . end;

# sample($root): a value that matches a (cleaned) schema; null when there is nothing to send.
def sample($root):
  def scalar_ok($t): if $t == "integer" then type == "number" and . == floor
    elif $t == "number" then type == "number" elif $t == "boolean" then type == "boolean"
    else type == "string" end;
  def empty_value: . == null or . == {} or . == [];
  # $refs: the definitions on the way to this schema; a recursive definition is not expanded again.
  def go($depth; $refs):
    if type != "object" or $depth > 40 then null
    elif (.["$ref"] | type) == "string" then .["$ref"] as $r
      | if ($refs | index([$r])) then null
        else (try ($root | getpath($r | ref_path)) catch null) | go($depth + 1; $refs + [$r]) end
    elif (.allOf | type) == "array" then
      (reduce ((.allOf[], del(.allOf)) | go($depth + 1; $refs)) as $s ({}; if ($s | type) == "object" then . * $s else . end))
      | if empty_value then null else . end
    elif .type == "array" or has("items") then
      # Arrays of arrays become untyped elements in BW6, so samples leave them out.
      [(.items // {}) | go($depth + 1; $refs) | select((empty_value | not) and type != "array")] | if length == 0 then null else . end
    elif .type == "object" or has("properties") or has("additionalProperties") then
      reduce ((.properties // {}) | to_entries[]) as $p ({}; ($p.value | go($depth + 1; $refs)) as $v
        | if ($v | empty_value) then . else .[$p.key] = $v end)
      | if empty_value then null else . end
    else (.type // "string") as $t
      | if (.example != null and (.example | scalar_ok($t))) then .example
        elif (.enum | type) == "array" and (.enum | length) > 0 then .enum[0]
        elif (.default != null and (.default | scalar_ok($t))) then .default
        elif $t == "integer" then 1 elif $t == "number" then 1.5 elif $t == "boolean" then true
        else "string" end
    end;
  go(0; []);

# inline($root): a schema without $ref and allOf (Flogo schemas are self-contained).
def inline($root):
  def go($depth):
    if type != "object" or $depth > 30 then .
    elif (.["$ref"] | type) == "string" then .["$ref"] as $r | (try ($root | getpath($r | ref_path)) catch {}) | go($depth + 1)
    elif (.allOf | type) == "array" then
      ([.allOf[] | go($depth + 1)] + [del(.allOf) | go($depth + 1)]) as $parts
      | reduce $parts[] as $p ({};
          . + ($p | del(.properties, .required))
          + {properties: ((.properties // {}) + ($p.properties // {})),
             required: (((.required // []) + ($p.required // [])) | unique)})
      | (if (.properties | length) > 0 then .type = "object" else del(.properties) end)
      | (if (.required | length) == 0 then del(.required) else . end)
    else
      (if (.properties | type) == "object" then .properties |= map_values(go($depth + 1)) else . end)
      | (if (.items | type) == "object" then .items |= go($depth + 1) else . end)
      | (if (.additionalProperties | type) == "object" then .additionalProperties |= go($depth + 1) else . end)
    end;
  go(0);

# bridge_model: the operations of a bridge_api spec, each with a sample request and the expected reply.
# The service apps reply the request body when the reply has the same schema, otherwise the sample reply.
def bridge_model:
  . as $root
  | [.paths | to_entries[] | .key as $path | .value | to_entries[]
     | .key as $method | .value as $op
     | ([($op.parameters // [])[] | select(.in == "body")][0]) as $body
     | ($op.responses["200"].schema) as $reply
     | (if $reply == null then null else $reply | sample($root) end) as $reply_sample
     # BW6 applies a "fields" query parameter to the reply as a sparse fieldset (it keeps the properties
     # that are, or contain, a listed name), so the sample lists every property of the sample reply.
     | ([$reply_sample | .. | objects | keys[]] | unique | join(",")) as $all_fields
     | {method: ($method | ascii_upcase), path: $path, operationId: $op.operationId,
        params: [($op.parameters // [])[] | select(.in != "body")
          | {name, in, type, required,
             sample: (if .in == "query" and .name == "fields" and $all_fields != "" then $all_fields
                      elif .type == "array" then "string"
                      else (sample($root) | if . == null then "string" else . end) end)}],
        body: (if $body == null then null
               else {required: $body.required, schema: $body.schema, inline: ($body.schema | inline($root)), sample: ($body.schema | sample($root))} end),
        reply: (if $reply == null then null
                else {schema: $reply, inline: ($reply | inline($root)), sample: $reply_sample} end)}
     | .echo = (.body != null and .reply != null and .body.schema == .reply.schema)
     | .expected = (if .echo then .body.sample elif .reply != null then .reply.sample else null end)
     | .url = (reduce (.params[] | select(.in == "path")) as $p (.path; gsub("\\{" + $p.name + "\\}"; $p.sample | tostring | @uri))
       + ([.params[] | select(.in == "query") | "\(.name | @uri)=\(.sample | tostring | @uri)"]
          | if length > 0 then "?" + join("&") else "" end))];
