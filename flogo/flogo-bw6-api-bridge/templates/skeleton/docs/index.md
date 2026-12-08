# ${{ values.name }}

${{ values.description }}

{% if values.folder %}This folder of the repository `${{ values.destination.owner }}/${{ values.destination.repo }}` was added{% else %}This repository was created{% endif %}
by the TIBCO Developer Hub template **${{ values.templateTitle }}** for the API `${{ values.api }}`. It does not
contain the apps themselves: it contains the scripts that generate them from the API definition, build them, test them
on your machine and deploy them to the TIBCO Platform.

## The bridge

`${{ values.flow }}`

{% if values.direction == 'flogo-to-bw6' %}
| App | Role | Local port |
|---|---|---|
| Flogo app `<ApiName>Flogo` | Entry app: implements the API and calls the BW6 app with the same operation | 9999 |
| BW6 app `<ApiName>BW` | Called app: implements the same API and replies (see [Bridged operations](#bridged-operations)) | 8089 |
{% else %}
| App | Role | Local port |
|---|---|---|
| BW6 app `<ApiName>BWBridge` | Entry app: implements the API and calls the Flogo app with the same operation | 8091 |
| Flogo app `<ApiName>FlogoService` | Called app: implements the same API and replies (see [Bridged operations](#bridged-operations)) | 9998 |
{% endif %}

`<ApiName>` is the API file name in PascalCase: `${{ values.apiFile }}` gives the prefix of the app names. The scripts
print the exact names when they start.

## {% if values.folder %}Folder{% else %}Repository{% endif %} content

| Path | Content |
|---|---|
| `run-bridge.sh` | Runs the bridge with the settings in `bridge.conf` |
| `bridge.conf` | Bridge direction, API file, TIBCO Platform settings and optional CLI locations |
| `${{ values.apiFile }}` | The API definition, taken from `${{ values.api }}` in the TIBCO Developer Hub catalog |
| `bridge-scripts/` | The step scripts and the two bridge orchestrators (see `bridge-scripts/README.md`) |
| `generated/` | Created by the scripts: the Flogo app, the BW6 workspace and a README with the run commands |
| `build/` | Created by the scripts: the Flogo executable, the TIBCO Platform zip and the BW6 EAR (ignored by git) |

## Prerequisites

- macOS or Linux with `bash`, `jq`, `perl` and `curl`
- The TIBCO Flogo extension for Visual Studio Code, which provides the Flogo design CLI (`flogodesign-cli`)
- The TIBCO Flogo app build CLI (`flogobuild`), for example unpacked into `software/` in this {% if values.folder %}folder{% else %}repository{% endif %}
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
    cd ${{ values.destination.repo }}{% if values.folder %}/${{ values.folder }}{% endif %}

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
    - `--mode generic` or `--mode message`: the bridge mode (see [Bridged operations](#bridged-operations));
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
its app property `BW.BaseURL` (`BW.MessageURL` in message mode) points at the cluster URL of the BW6 app.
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

The bridge works with any API. The scripts print the bridge mode and the bridged operations when they start.

**Generic mode** (any API): every `GET`, `POST`, `PUT`, `PATCH` and `DELETE` operation of every path is bridged.
The entry app forwards the path parameters, the query parameters and the JSON body to the same operation of the
called app. The called app replies with the request body when the reply has the same schema (an echo), otherwise
with a sample of the reply schema, built from the `example`, `enum` and `default` values of the API.

Both apps implement a simplified copy of the API:

- the base path is part of every path, for example `/v2/pet`;
- every operation replies `200` with the schema of its first `2xx` response, or with an empty body when that
  response has no schema;
- header and cookie parameters, security, error responses and validation constraints (including required
  properties) are left out;
- BW6 applies a query parameter named `fields` to the reply as a sparse fieldset (only the listed properties are
  kept).

The scripts skip these operations with a warning: `HEAD`, `OPTIONS` and `TRACE`, form data and file uploads,
request bodies and replies that are not JSON, free-form JSON objects (maps), and schemas that refer to themselves.

**Message mode** (the "Hello" demo): APIs in which every operation is on one path, carries `user` in the JSON
body (`POST`, `PUT`, `PATCH`) or as a query parameter (`GET`, `DELETE`), and replies `{"message": "..."}`. The BW6
app replies `Hello Flogo` and the Flogo app `Hello <user>`.

By default (`auto`), the scripts use message mode when the API follows the message contract, and generic mode
otherwise. To choose the mode, set `BRIDGE_MODE` in `bridge.conf` or pass `--mode generic` or `--mode message`.

!!! info "Supported formats"
    The API definition can be Swagger 2.0 or OpenAPI 3, in JSON or YAML.
