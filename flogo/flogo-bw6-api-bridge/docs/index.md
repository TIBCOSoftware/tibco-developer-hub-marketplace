# Flogo & BW6: Better Together

![Flogo & BW6: Better Together. A Flogo app and a BW6 app joined by a two-lane bridge, with requests and responses crossing in both directions](images/better-together.svg)

TIBCO Flogo and TIBCO BusinessWorks 6 (BW6) are better together. Take an API from the TIBCO Developer Hub catalog,
and the templates of this entry bridge it between the two products: they put scripts in a new or an existing
repository, or show the scripts for you to copy. The scripts generate two apps that implement the same API and call
each other:

- a **Flogo** app;
- a **BW6** app.

The scripts design both apps from the API definition, build them, test the bridge on your machine and deploy it to
the TIBCO Platform. Each app is a regular project that you can open in its own design tool and extend.

!!! tip "When to use it"
    Use the bridge to put a Flogo API in front of an existing BW6 service, or the other way around. You can also use
    it to try out how Flogo and BW6 work together on the same API contract.

## What the Marketplace entry installs

| Entity | Kind | Description |
|---|---|---|
| `flogo-to-bw6-api-bridge` | Template | **Flogo to BW6 API Bridge**: the Flogo app is the entry app and calls the BW6 app |
| `bw6-to-flogo-api-bridge` | Template | **BW6 to Flogo API Bridge**: the BW6 app is the entry app and calls the Flogo app |
| `flogo-bw6-api-bridge-scripts` | Template | **Flogo and BW6 API Bridge Scripts**: shows the scripts and commands for either direction, without a repository |
| `bridge-message-api` | API | Sample API: `POST /message` with the user in the JSON body |
| `bridge-message-methods-api` | API | Sample API: `GET`, `POST`, `PUT`, `PATCH` and `DELETE` on `/message` |
| `bridge-customer-api`, `bridge-order-api`, `bridge-inventory-api`, `bridge-payment-api`, `bridge-logistics-api` | API | Sample APIs of increasing complexity, see [Sample APIs](sample-apis.md) |
| `flogo-bw6-api-bridge` | System | This documentation |

## The two bridges

| Template | Flow | Apps (local ports) |
|---|---|---|
| Flogo to BW6 API Bridge | Caller → Flogo app → BW6 app → reply → Flogo app → Caller | `<ApiName>Flogo` (9999), `<ApiName>BW` (8089) |
| BW6 to Flogo API Bridge | Caller → BW6 app → Flogo app → reply → BW6 app → Caller | `<ApiName>BWBridge` (8091), `<ApiName>FlogoService` (9998) |

!!! info "App names"
    `<ApiName>` is the name of the API entity in PascalCase. For example, `bridge-order-api` gives the apps
    `BridgeOrderApiFlogo` and `BridgeOrderApiBW`.

The API is the interface between the two apps. Both apps implement it, and for every bridged operation the entry
app calls the same operation of the other app with the caller's path parameters, query parameters and JSON body:

- the Flogo app has one flow per operation, with a REST Invoke activity that calls the BW6 app;
- the BW6 app has one process with one branch per operation, with a REST invoke that calls the Flogo app.

The called app replies with the request body when the reply has the same schema, otherwise with a sample of the
reply schema. See [Which operations are bridged](#which-operations-are-bridged).

## Run a template

1. Open **Create** in TIBCO Developer Hub and choose **Flogo to BW6 API Bridge** or **BW6 to Flogo API Bridge**.
2. **Choose the API**: select an OpenAPI API from the catalog.

  !!! tip "Just trying it out?"
      Select one of the [sample APIs](sample-apis.md). `bridge-message-api` is the quickest; the others show how
      the bridge handles larger APIs.

3. **Describe the bridge**: the name, description, owner and (optional) system of the new component.
4. **TIBCO Platform (optional)**: the `tibcop` profile, the dataplane and the app name prefix for `--deploy`. You can
   also fill these in later in `bridge.conf`.
5. **Choose a location**: create a new GitHub repository, or add the bridge to an existing one with a pull request.
   For an existing repository, also choose the **Folder** for the bridge. Leave it empty to use the name of the
   bridge.

For a new repository, the template creates the repository and registers it in the catalog as a component that
provides the selected API.

!!! info "Add the bridge to an existing repository"
    The template opens a pull request on the branch `api-bridge/<name>` that adds the bridge to the folder. Running
    the template again with the same name updates the pull request. Files in the folder with the same name as a
    bridge file are overwritten.

    The template also registers the `catalog-info.yaml` of the folder on the default branch. The component
    appears in the catalog shortly after you merge the pull request.

The repository, or the folder in an existing repository, contains:

| Path | Content |
|---|---|
| `run-bridge.sh` | Runs the bridge with the settings in `bridge.conf` |
| `bridge.conf` | The bridge direction, the API file, the TIBCO Platform settings and optional CLI locations |
| `api/<api-name>.json` | The API definition from the catalog (`.yaml` when the definition is YAML) |
| `bridge-scripts/` | The step scripts and the two bridge orchestrators |
| `docs/` | Instructions for this bridge, shown in TIBCO Developer Hub |

## Show the scripts instead of creating a repository

The **Flogo and BW6 API Bridge Scripts** template creates nothing in git and registers nothing in the catalog. At the
end of the run, it shows the scripts and the commands to copy and paste.

1. Open **Create** in TIBCO Developer Hub and choose **Flogo and BW6 API Bridge Scripts**.
2. **Choose the API and the direction**: an OpenAPI API from the catalog, and Flogo to BW6 or BW6 to Flogo.
3. **Choose the commands**: **Design**, **Build**, **Test locally**, **Deploy** and **Undeploy**. One
   `./run-bridge.sh` command runs the first four; **Undeploy** is a separate command.
4. **TIBCO Platform**: the `tibcop` profile, the dataplane and the app name prefix, for **Deploy** and **Undeploy**.
   You can also fill these in later in `bridge.conf`.

The result has two tabs:

| Tab | Content |
|---|---|
| **Commands** | The commands for the selected steps, and their prerequisites |
| **Setup script** | One bash script that creates the bridge folder `<api-name>-<direction>` with `run-bridge.sh`, `bridge.conf`, the API definition and the bridge scripts |

!!! note "Create the bridge folder"
    Copy the whole script on the **Setup script** tab: click before the first line, scroll to the end and
    Shift-click after the last line. Then save it as a file and run it. On macOS:

    ```bash
    pbpaste > setup-bridge.sh
    bash setup-bridge.sh
    ```

    On Linux, paste the script into `setup-bridge.sh` with your editor. Running the setup script again overwrites
    the scripts, `bridge.conf` and the API definition, and keeps the apps in `generated/` and `build/`.

!!! warning "Do not paste the setup script into the terminal"
    The setup script is long and contains `!` characters. An interactive shell cuts long pasted lines and expands
    `!` from its history, which corrupts the scripts. Save the script as a file and run it with `bash`.

Then run the commands on the **Commands** tab in the bridge folder. They are the same `./run-bridge.sh` commands as
in a repository created by the other two templates.

## Run the scripts

!!! info "Prerequisites"
    - macOS or Linux with `bash`, `jq`, `perl` and `curl`;
    - the TIBCO Flogo extension for Visual Studio Code, which provides the Flogo design CLI;
    - the TIBCO Flogo app build CLI (`flogobuild`);
    - TIBCO BusinessWorks 6.12 or later, with `bwdesign` (and `bwadmin` for the local test);
    - for the TIBCO Platform: the TIBCO Platform CLI (`tibcop`) with a logged-in profile, and `yq` v4.

    The scripts detect the CLIs in their default locations. To use other locations, set them in `bridge.conf`.

!!! note "Run the bridge"
    ```bash
    git clone <the repository>
    cd <the repository>             # or <the repository>/<folder> for an existing repository

    ./run-bridge.sh                 # design and build the Flogo app and the BW6 app
    ./run-bridge.sh --test-local    # ... and test the bridge on this machine
    ./run-bridge.sh --deploy        # ... and deploy the bridge to the TIBCO Platform and call it there
    ./run-bridge.sh --undeploy      # delete the apps and their builds from the TIBCO Platform
    ./run-bridge.sh --help          # all options
    ```

    With the **Flogo and BW6 API Bridge Scripts** template, `cd` into the folder that the setup script created
    instead of cloning a repository.

The scripts write the apps to `generated/` and the build output to `build/`. When they finish, they print how to open
the Flogo app in Visual Studio Code and the BW6 app in TIBCO Business Studio.

!!! tip "Changed an app?"
    Run `./run-bridge.sh --skip-design` to build, test or deploy it without generating it again.

## Which operations are bridged

The bridge works with any API. It runs in one of two modes, which `./run-bridge.sh --mode` (or `BRIDGE_MODE` in
`bridge.conf`) can set. By default, the scripts choose the mode from the API.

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
body (`POST`, `PUT`, `PATCH`) or as a query parameter (`GET`, `DELETE`), and replies `{"message": "..."}`, like
`bridge-message-api` and `bridge-message-methods-api`. The BW6 app replies `Hello Flogo` and the Flogo app
`Hello <user>`.

| `--mode` | Effect |
|---|---|
| `auto` (default) | Message mode when the API follows the message contract, otherwise generic mode |
| `generic` | Generic mode, also for the Message APIs |
| `message` | Message mode; the other operations and paths are skipped, and the scripts stop when the API has no operation that follows the contract |

The run prints the mode and the bridged operations at the start and at the end.

!!! info "Supported formats"
    The API definition can be Swagger 2.0 or OpenAPI 3, in JSON or YAML (`run-bridge.sh` converts YAML to JSON
    with `yq`).

To bridge your own API, register it in the catalog as an API entity of type `openapi`:

!!! note "catalog-info.yaml"
    ```yaml
    apiVersion: backstage.io/v1alpha1
    kind: API
    metadata:
      name: my-orders-api
    spec:
      type: openapi
      lifecycle: experimental
      owner: group:default/my-team
      definition:
        $text: ./my-orders-api.json
    ```

See [Notes for your own APIs](sample-apis.md#notes-for-your-own-apis) for the constructs that BW6 or Flogo cannot
import.

## Deploy to the TIBCO Platform

`./run-bridge.sh --deploy` deploys the called app first, with a private endpoint. It then deploys the entry app
with a public endpoint on `https://<ingress-host>/<prefix>/<app>` and calls the bridge there. Apps that already
exist are upgraded. The public endpoint works with both the Traefik and the nginx ingress controller.

!!! warning "Before you deploy BW6 apps"
    - BW6 apps need the TIBCO Platform license on the dataplane. Without it, the BW6 engine does not start and the
      deploy step stops with an error.
    - The BW6 REST port must not be 8090, which the BW6 runtime on the TIBCO Platform reserves.

## Limitations

- The called app does not implement business logic: it echoes the request or replies with a sample. The bridge
  passes on path parameters, query parameters and JSON bodies, but not headers, and every reply has status `200`.
- Samples leave out arrays of arrays (such as GeoJSON coordinates): BW6 imports them as untyped elements.
- The generated apps are a starting point. Open them in Visual Studio Code and TIBCO Business Studio to add your
  business logic.

!!! warning "The local test recreates the BW6 domain"
    `--test-local` deletes and recreates a local BW6 domain (`FlogoBridgeTest` by default). Don't point it at a
    domain you use for anything else.
