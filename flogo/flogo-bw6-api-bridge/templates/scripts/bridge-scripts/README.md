# Flogo ↔ BW6 bridge scripts

These scripts generate, build, test and deploy a Flogo app and a BusinessWorks 6 (BW6) app that bridge the same API.
They follow the structure of the TIBCO Platform CLI provisioning example. One file holds the common functions,
there is one script per step, and each bridge direction has its own orchestrator.

`run-bridge.sh` in the repository root runs the orchestrator configured in `bridge.conf`. You can also run the
scripts in this folder directly.

| Bridge | Flow | Apps (for an API file `order-api.json`) |
|---|---|---|
| `bridge_flogo_bw.sh` | Caller → Flogo → BW6 → reply → Flogo → Caller | `OrderApiFlogo` (port 9999), `OrderApiBW` (port 8089) |
| `bridge_bw_flogo.sh` | Caller → BW6 → Flogo → reply → BW6 → Caller | `OrderApiBWBridge` (port 8091), `OrderApiFlogoService` (port 9998) |

The app names come from the API file name: `bridge-order-api.json` gives `BridgeOrderApiFlogo`, and so on.

## Bridge modes

The API is the interface between the two apps: both apps implement it, and the entry app calls the same
operation on the other app. `--mode` (or `BRIDGE_MODE`) chooses how:

| Mode | API | Called app replies |
|---|---|---|
| `generic` | Any API (Swagger 2.0 or OpenAPI 3) | The request body when the reply has the same schema (echo), otherwise a sample of the reply schema |
| `message` | APIs that follow the message contract below, like the two Message sample APIs | `{"message": "Hello Flogo"}` or `{"message": "Hello <user>"}` |
| `auto` (default) | | `message` when every operation of the API follows the message contract, otherwise `generic` |

The run prints the mode and the bridged operations at the start and at the end.

### Generic mode

Every `GET`, `POST`, `PUT`, `PATCH` and `DELETE` operation of every path is bridged. The entry app forwards the
path parameters, the query parameters and the JSON body to the same operation of the called app, and returns its
reply to the caller.

Both apps implement the same simplified copy of the API (`bridge_api` in `api-bridge.jq`):

- the `basePath` (OpenAPI 3: the path of the first server URL) becomes part of every path, for example
  `/v2/pet` for the path `/pet` with the base path `/v2`;
- each operation has one reply, `200` with the schema of the first `2xx` response (or of the `default`
  response); an operation without a reply schema replies `200` with an empty body;
- header and cookie parameters, security, error responses, XML hints and validation constraints (`required`,
  `pattern`, `minimum`, `maxLength`, ...) are left out;
- `oneOf` and `anyOf` use their first schema, and an array query parameter becomes a string (BW6 cannot import
  array query parameters).

BW6 applies a query parameter named `fields` to the reply as a sparse fieldset: it keeps only the listed
properties (and the properties that contain them). The tests therefore send every property name of the sample
reply in `fields`.

The scripts skip these operations with a warning:

- `HEAD`, `OPTIONS` and `TRACE`;
- form data and file uploads;
- a request body or reply that is not JSON (for example a PDF download);
- a free-form JSON object (a map without `properties`), which BW6 cannot represent;
- a schema that refers to itself, which the Flogo design CLI cannot import.

The sample of the reply schema uses the `example`, the first `enum` value or the `default` of each field, and
otherwise a placeholder: `"string"`, `1`, `1.5` or `true`. Samples leave out arrays of arrays (such as GeoJSON
coordinates), which BW6 imports as untyped elements.

| | Flogo | BW6 |
|---|---|---|
| Entry / service | one flow per operation (`<operationId>_<METHOD>`) | one process, one `onMessage` branch per operation |
| Call to the other app | `CallBW` REST Invoke built from the app's API spec: URL = the app property `BW.BaseURL`, resource path = the operation path, path and query parameters and body mapped from the flow | one `CallFlogo<operationId>` invoke per operation with a REST reference to the same API; the HTTP client's host is the module property `FlogoHost` |

The BW6 bindings of generic mode are written by `bw-generic-bindings.pl`, which needs `perl` (part of macOS and
most Linux distributions).

### Message mode

The bridges cover one resource path: the first path without path parameters that has a bridgeable operation.
Every `GET`, `POST`, `PUT`, `PATCH` and `DELETE` operation on that path is bridged when it carries `user`:

- `POST`, `PUT`, `PATCH`: in the JSON body (`{"user": "..."}`)
- otherwise as a query parameter (`?user=...`), also for `GET` and `DELETE`

The reply is always `{"message": "..."}`: `Hello Flogo` from the BW6 app, `Hello <user>` from the Flogo app. The
Flogo app keeps the generated skeleton for the other operations; the BW6 app does not expose them. With
`--mode message`, the scripts stop before the BW6 design when a bridged operation lacks `user` in the request
body or `message` in the reply.

| | Flogo | BW6 |
|---|---|---|
| Entry / service | one flow per operation (`<operationId>_<METHOD>`) | one process, one `onMessage` branch per operation |
| Call to the other app | `CallBW` REST Invoke with the same method; `user` in the body or the query; its URL is the app property `BW.MessageURL` | `CallFlogo<Method>` invoke (e.g. `CallFlogoGet`) with its own HTTP Client resource; every client's host is the module property `FlogoHost` |

The local and platform tests call every bridged operation and print one `curl` per operation.

## Scripts

| Script | Step |
|---|---|
| `0-common-script-functions.sh` | Defaults (CLI locations, platform, timeouts) and shared functions; every script sources it |
| `1-design-flogo-app.sh` | Designs the Flogo app with the Flogo design CLI (role `bridge` calls BW6, role `service` replies) |
| `2-design-bw-app.sh` | Designs the BW6 app with `bwdesign` (role `service` replies, role `bridge` calls Flogo) |
| `3-build-flogo-app.sh` | `flogobuild`: an executable (`local`), a TIBCO Platform zip (`platform`) or both (`all`) |
| `4-build-bw-app.sh` | `bwdesign` EAR export for BW6, on premises and in containers (`setedition -t bwe,bwcf`) |
| `5-test-local.sh` | Starts the Flogo executable, deploys the EAR to a local BW6 domain (`bwadmin`) and calls every bridged operation |
| `6-deploy-flogo-app.sh` | `tibcop flogo:import-build` + `flogo:deploy-app-release` (new app or upgrade) |
| `7-deploy-bwce-app.sh` | `tibcop bwce:create-build` + `bwce:deploy-app-release` for the BW6 app (new app or upgrade) |
| `8-test-platform.sh` | Calls every bridged operation on the public endpoint of the deployed bridge |
| `9-undeploy-apps.sh` | Deletes the platform apps and their builds |
| `bridge_flogo_bw.sh`, `bridge_bw_flogo.sh` | Orchestrators: run the steps for one bridge |

Every step script can also run on its own. Its positional arguments, with their defaults, are at the top of the
script. When no API file is given, the step scripts use the first JSON file in `api/`.

## CLI locations

| CLI | Default | Override |
|---|---|---|
| `bwdesign` (BW6 6.12 or later) | `$TIBCO_HOME/bw/<newest>/bin/bwdesign`, else `bwdesign` on the `PATH` | `BWDESIGN_CLI` or `--bwdesign` |
| Flogo design CLI | `flogodesign-cli` of the newest TIBCO Flogo VS Code extension (`~/.vscode/extensions/tibco.flogo-*`), else on the `PATH` | `FDA_CLI` or `--fda` |
| Flogo app build CLI | newest `software/TIB_flogo-app-build-cli_*/<os>_<arch>/flogobuild`, else `flogobuild` on the `PATH` | `FLOGOBUILD_CLI` or `--flogobuild` |

On Apple silicon, macOS stops a CLI that is not code-signed as soon as it starts (`Killed: 9`), so the scripts
refuse such a CLI. Some preview builds of the Flogo design CLI are not signed: use the one of the released TIBCO
Flogo VS Code extension, or sign the CLI ad hoc with `codesign -s - <path>`.

## Usage

```bash
# Design and build both apps (default) into generated/ and build/
bridge-scripts/bridge_flogo_bw.sh api/message-api.json

# ... and test the bridge locally
bridge-scripts/bridge_flogo_bw.sh api/message-api.json --test-local

# Any API (generic mode): every operation of every path, both directions
bridge-scripts/bridge_flogo_bw.sh api/order-api.json --test-local
bridge-scripts/bridge_bw_flogo.sh api/petstore.json --test-local

# All five HTTP methods (GET/DELETE with ?user=, POST/PUT/PATCH with a JSON body)
bridge-scripts/bridge_bw_flogo.sh api/message-methods-api.json --test-local

# The Message API in generic mode (echo instead of "Hello")
bridge-scripts/bridge_bw_flogo.sh api/message-api.json --mode generic --test-local

# ... and deploy it to the TIBCO Platform and call it there
bridge-scripts/bridge_flogo_bw.sh api/message-api.json --deploy --profile <tibcop-profile> --dataplane <dataplane>

# Only redeploy the existing builds
bridge-scripts/bridge_bw_flogo.sh api/message-api.json --skip-design --skip-build --deploy \
  --profile <tibcop-profile> --dataplane <dataplane>

# Delete the platform apps and builds
bridge-scripts/bridge_bw_flogo.sh api/message-api.json --undeploy --profile <tibcop-profile> --dataplane <dataplane>

# Write the apps into separate workspaces: open ws_flogo in VS Code and ws_bw in Business Studio
bridge-scripts/bridge_flogo_bw.sh api/message-api.json \
  --output-dir workspaces/ws_flogo --bw-workspace workspaces/ws_bw --build-dir workspaces/build
```

Run a bridge with `--help` to see all options:

- `--mode auto|generic|message`, `--only flogo|bw`, the ports, the output folders, the CLI locations and the flow
  layout;
- the platform `--profile` and `--dataplane` (required for `--deploy` and `--undeploy`; defaults: `TIBCOP_PROFILE`
  and `TIBCOP_DATAPLANE`);
- the app name `--prefix` (default `fbbt`).

## TIBCO Platform deployment (`--deploy`)

Prerequisites: `tibcop` with a logged-in profile, `jq`, `yq` (v4) and `curl`.

1. The Flogo app is also built as a platform zip (`flogobuild build-tp-deployment`) and imported with
   `tibcop flogo:import-build`. `tibcop flogo:create-build` is not used, because it needs a build pod on the
   dataplane.
2. The called app is deployed first, with private endpoints:
   - Flogo → BW6: the BW6 app `<prefix>-orderapibw`. The Flogo app property `BW.BaseURL` (message mode:
     `BW.MessageURL`) is set to its cluster URL (`http://<release>.<namespace>.svc.cluster.local:8089`; message
     mode: with the resource path, for example `.../message`).
   - BW6 → Flogo: the Flogo app `<prefix>-orderapiflogoservice`. The BW6 app runs with the `docker.substvar`
     profile, where the module property `FlogoHost` is `#FLOGO_HOST#`. The deployment sets `FLOGO_HOST` to the
     Flogo cluster host.
3. The entry app is deployed with a public endpoint on `https://<ingress-host>/<prefix>/<app>`, and the bridge
   is called there (`8-test-platform.sh`).

Apps that already exist under the same name are upgraded. The helm values come from the new build, which has no
`ingress` section, so the upgrade removes the public endpoint. The deploy step therefore makes the entry app
public again and deletes the replaced build (set `DELETE_REPLACED_BUILD=false` to keep it).

Notes:

- The BW6 HTTP connector port must not be 8090. The BW6 container runtime reserves it for its private (pingable)
  endpoint, and the platform build then drops the REST service port (`service.ports: []`).
- `flogobuild build-tp-deployment` writes an empty `endpoints.json`, so the deploy step sets the Flogo service
  port in the helm values.
- The platform rejects a second import of the same Flogo zip ("already exists"). The deploy step then reuses that
  build.
- `tibcop bwce:create-build --json` (tibcop 1.22) prints no JSON and exits 1 even when the build is created. The
  deploy step reads the build ID from its "Build `<id>` Created successfully!" line and runs the command only
  once, because every run creates another build. When it fails, the step shows the tibcop output with the reason.
- The BW6 runtime version and base image are `BWCE_VERSION` and `BWCE_BASE_IMAGE_TAG` in
  `0-common-script-functions.sh`. On a new dataplane that has not provisioned that version yet, the deploy step
  provisions it (`tibcop bwce:provision-bwceversion`); `bwce:create-build --auto-provision` does not do this.
- BW6 apps need the platform license on the dataplane: either the `cp-license-file-secret` in the dataplane
  namespace (pushed by the control plane) or an activation server. Without it the BW engine exits at start
  (CrashLoopBackOff), so the deploy step stops right after the deploy when the release values have neither.
  Flogo apps run without it. You can apply a license file to a dataplane with the Control Plane API:

  ```bash
  curl -X PUT -H "Authorization: Bearer $PLATFORM_TOKEN" -F "file=@<license-file>" \
    "${PLATFORM_BASE_URL%/}/cp/api/v1/data-planes/<dataplane-id>/license"
  ```

- The public endpoint works with both the nginx and the Traefik ingress controller.
