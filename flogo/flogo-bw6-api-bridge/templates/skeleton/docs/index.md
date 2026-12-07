# ${{ values.name }}

${{ values.description }}

This repository was created by the TIBCO Developer Hub template **${{ values.templateTitle }}** for the API
`${{ values.api }}`. It does not contain the apps themselves: it contains the scripts that generate them from the API
definition, build them, test them on your machine and deploy them to the TIBCO Platform.

## The bridge

`${{ values.flow }}`

{% if values.direction == 'flogo-to-bw6' %}
| App | Role | Local port |
|---|---|---|
| Flogo app `<ApiName>Flogo` | Entry app: implements the API and calls the BW6 app with the same operation | 9999 |
| BW6 app `<ApiName>BW` | Called app: implements the same API and replies `Hello Flogo` | 8089 |
{% else %}
| App | Role | Local port |
|---|---|---|
| BW6 app `<ApiName>BWBridge` | Entry app: implements the API and calls the Flogo app with the same operation | 8091 |
| Flogo app `<ApiName>FlogoService` | Called app: implements the same API and replies `Hello <user>` (`Hello BW`) | 9998 |
{% endif %}

`<ApiName>` is the API file name in PascalCase: `${{ values.apiFile }}` gives the prefix of the app names. The scripts
print the exact names when they start.

## Repository content

| Path | Content |
|---|---|
| `run-bridge.sh` | Runs the bridge with the settings in `bridge.conf` |
| `bridge.conf` | Bridge direction, API file, TIBCO Platform settings and optional CLI locations |
| `${{ values.apiFile }}` | The API definition, taken from `${{ values.api }}` in the TIBCO Developer Hub catalog |
| `bridge-scripts/` | The step scripts and the two bridge orchestrators (see `bridge-scripts/README.md`) |
| `generated/` | Created by the scripts: the Flogo app, the BW6 workspace and a README with the run commands |
| `build/` | Created by the scripts: the Flogo executable, the TIBCO Platform zip and the BW6 EAR (ignored by git) |

## Prerequisites

- macOS or Linux with `bash`, `jq` and `curl`
- The TIBCO Flogo extension for Visual Studio Code, which provides the Flogo design CLI (`flogodesign-cli`)
- The TIBCO Flogo app build CLI (`flogobuild`), for example unpacked into `software/` in this repository
- TIBCO BusinessWorks 6.12 or later, with `bwdesign` (and `bwadmin` for `--test-local`)
- For `--deploy` and `--undeploy`: the TIBCO Platform CLI (`tibcop`) with a logged-in profile, and `yq` v4
- For a YAML API definition: `yq` v4 (`run-bridge.sh` converts it to JSON)

The scripts find the CLIs in their default locations: `bwdesign` under `$TIBCO_HOME/bw/<version>/bin`, the Flogo
design CLI in the newest Flogo extension, and `flogobuild` under `software/`. Otherwise they use the CLIs on the
`PATH`.

!!! tip "CLIs somewhere else?"
    Set `BWDESIGN_CLI`, `FDA_CLI` and `FLOGOBUILD_CLI` in `bridge.conf`.

## Run the bridge

!!! note "Design, build and test the bridge"
    ```bash
    git clone <this repository>
    cd ${{ values.destination.repo }}

    # Design and build the Flogo app and the BW6 app
    ./run-bridge.sh

    # ... and test the bridge on this machine
    ./run-bridge.sh --test-local
    ```

The first run designs both apps into `generated/` and builds them into `build/`. When the scripts finish, they print
how to open the apps:

- the Flogo app in Visual Studio Code with the TIBCO Flogo extension;
- the BW6 app in TIBCO Business Studio, with `generated/bw-workspace` as the workspace.

`--test-local` starts the Flogo executable, deploys the EAR to a local BW6 domain and calls every bridged operation.
Add `--keep-running` to keep both apps running after the test.

!!! warning "The local test recreates the BW6 domain"
    The local domain (default `FlogoBridgeTest`, set `BW_TEST_DOMAIN` to change it) is deleted and created again on
    every run.

!!! tip "Useful options"
    Run `./run-bridge.sh --help` for all of them.

    - `--skip-design`: build, test or deploy the apps that are already in `generated/`, for example after you change
      them in Visual Studio Code or Business Studio;
    - `--only flogo` or `--only bw`: only one of the two apps;
    - `--flogo-port` and `--bw-port`: other local ports.

## Deploy to the TIBCO Platform

!!! note "Deploy and undeploy"
    ```bash
    ./run-bridge.sh --deploy      # deploy the bridge and call it on the platform
    ./run-bridge.sh --undeploy    # delete the apps and their builds
    ```

!!! info "Profile and dataplane"
    `--deploy` and `--undeploy` need a `tibcop` profile and a dataplane. Set them in `bridge.conf`
    (`TIBCOP_PROFILE`, `TIBCOP_DATAPLANE`), or pass `--profile <name>` and `--dataplane <name>`.

{% if values.direction == 'flogo-to-bw6' %}
The BW6 app is deployed first, with a private endpoint. The Flogo app is deployed next, with a public endpoint, and
its app property `BW.MessageURL` points at the cluster URL of the BW6 app.
{% else %}
The Flogo app is deployed first, with a private endpoint. The BW6 app is deployed next, with a public endpoint, and
its `FLOGO_HOST` environment variable points at the cluster host of the Flogo app.
{% endif %}
The apps are named `<prefix>-<app>` (prefix `${{ values.namePrefix }}`, set `NAME_PREFIX` in `bridge.conf` to change
it), and the public endpoint is `https://<ingress-host>/<prefix>/<entry-app>`. Apps that already exist are upgraded.

!!! warning "BW6 needs the TIBCO Platform license"
    Without the license on the dataplane the BW6 engine does not start, and the deploy step stops with an error. See
    `bridge-scripts/README.md` for the platform details.

## Bridged operations

The bridge covers one resource path of the API: the first path without path parameters. Every `GET`, `POST`,
`PUT`, `PATCH` and `DELETE` operation on that path is bridged when it has a `user` field:

- in the JSON request body for `POST`, `PUT` and `PATCH` (`{"user": "..."}`);
- as a query parameter otherwise (`?user=...`).

The reply is `{"message": "..."}`. The scripts skip the other operations and paths with a warning, and stop with an
error when the API has no operation that follows this contract.

The BW6 app needs these fields in the schemas of the API: `message` in the reply, and for the BW6 to Flogo bridge
also `user` in the request body. When a bridged operation lacks one, the scripts stop before the design with an error
that names the operation and the field. To design and build only the Flogo app, run `./run-bridge.sh --only flogo`.

!!! info "Supported formats"
    The API definition can be Swagger 2.0 or OpenAPI 3, in JSON or YAML.
