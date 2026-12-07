# Flogo ↔ BW6 bridge scripts

These scripts generate, build, test and deploy a Flogo app and a BusinessWorks 6 (BW6) app that bridge the same API.
They follow the structure of the TIBCO Platform CLI provisioning example. One file holds the common functions,
there is one script per step, and each bridge direction has its own orchestrator.

`run-bridge.sh` in the repository root runs the orchestrator configured in `bridge.conf`. You can also run the
scripts in this folder directly.

| Bridge | Flow | Apps (for an API file `message-api.json`) |
|---|---|---|
| `bridge_flogo_bw.sh` | Caller → Flogo → BW6 → `"Hello Flogo"` → Flogo → Caller | `MessageApiFlogo` (port 9999), `MessageApiBW` (port 8089) |
| `bridge_bw_flogo.sh` | Caller → BW6 → Flogo → `"Hello BW"` → BW6 → Caller | `MessageApiBWBridge` (port 8091), `MessageApiFlogoService` (port 9998) |

The app names come from the API file name: `bridge-message-api.json` gives `BridgeMessageApiFlogo`, and so on.

## Bridged operations

Both bridges cover one resource path: the first path without path parameters that has a bridgeable operation.
Every `GET`, `POST`, `PUT`, `PATCH` and `DELETE` operation on that path is bridged when it carries `user`:

- `POST`, `PUT`, `PATCH`: in the JSON body (`{"user": "..."}`)
- otherwise as a query parameter (`?user=...`), also for `GET` and `DELETE`

The reply is always `{"message": "..."}`. The scripts skip these with a warning:

- `HEAD`, `OPTIONS` and `TRACE` operations;
- operations without `user`;
- the other paths.

Flogo keeps the generated skeleton for skipped operations; the BW6 app does not expose them.

The BW6 app writes `message` into the reply and, in the BW6 → Flogo bridge, `user` into the request body. When the
schema of a bridged operation lacks that field, the scripts stop before the BW6 design (`require_bw_contract`) and
name the operation and the field. `--only flogo` still designs and builds the Flogo app.

Per bridged operation:

| | Flogo | BW6 |
|---|---|---|
| Entry / service | one flow per operation (`<operationId>_<METHOD>`) | one process, one `onMessage` branch per operation |
| Call to the other app | `CallBW` REST Invoke with the same method; `user` in the body or the query | `CallFlogo<Method>` invoke (e.g. `CallFlogoGet`) with its own HTTP Client resource; every client's host is the module property `FlogoHost` |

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

## Usage

```bash
# Design and build both apps (default) into generated/ and build/
bridge-scripts/bridge_flogo_bw.sh api/message-api.json

# ... and test the bridge locally
bridge-scripts/bridge_flogo_bw.sh api/message-api.json --test-local

# All five HTTP methods (GET/DELETE with ?user=, POST/PUT/PATCH with a JSON body)
bridge-scripts/bridge_bw_flogo.sh api/message-methods-api.json --test-local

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

- `--only flogo|bw`, the ports, the output folders, the CLI locations and the flow layout;
- the platform `--profile` and `--dataplane` (required for `--deploy` and `--undeploy`; defaults: `TIBCOP_PROFILE`
  and `TIBCOP_DATAPLANE`);
- the app name `--prefix` (default `fbbt`).

## TIBCO Platform deployment (`--deploy`)

Prerequisites: `tibcop` with a logged-in profile, `jq`, `yq` (v4) and `curl`.

1. The Flogo app is also built as a platform zip (`flogobuild build-tp-deployment`) and imported with
   `tibcop flogo:import-build`. `tibcop flogo:create-build` is not used, because it needs a build pod on the
   dataplane.
2. The called app is deployed first, with private endpoints:
   - Flogo → BW6: the BW6 app `<prefix>-messageapibw`. The Flogo app property `BW.MessageURL` is set to its
     cluster URL (`http://<release>.<namespace>.svc.cluster.local:8089/message`).
   - BW6 → Flogo: the Flogo app `<prefix>-messageapiflogoservice`. The BW6 app runs with the `docker.substvar`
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
