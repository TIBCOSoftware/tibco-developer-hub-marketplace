# Flogo & BW6: Better Together

![Flogo & BW6: Better Together. A Flogo app and a BW6 app joined by a two-lane bridge, with requests and responses crossing in both directions](images/better-together.svg)

TIBCO Flogo and TIBCO BusinessWorks 6 (BW6) are better together. Take an API from the TIBCO Developer Hub catalog,
and the templates of this entry bridge it between the two products: they create a repository with scripts, or show
the scripts for you to copy. The scripts generate two apps that implement the same API and call each other:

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
| Flogo to BW6 API Bridge | Caller → Flogo app → BW6 app → `Hello Flogo` → Flogo app → Caller | `<ApiName>Flogo` (9999), `<ApiName>BW` (8089) |
| BW6 to Flogo API Bridge | Caller → BW6 app → Flogo app → `Hello BW` → BW6 app → Caller | `<ApiName>BWBridge` (8091), `<ApiName>FlogoService` (9998) |

!!! info "App names"
    `<ApiName>` is the name of the API entity in PascalCase. For example, `bridge-message-api` gives the apps
    `BridgeMessageApiFlogo` and `BridgeMessageApiBW`.

For every bridged operation, the entry app calls the other app with the same HTTP method and passes the user on:

- the Flogo app has one flow per operation, with a REST Invoke activity that calls the BW6 app;
- the BW6 app has one process with one branch per operation, with an HTTP client per method that calls the Flogo
  app.

## Run a template

1. Open **Create** in TIBCO Developer Hub and choose **Flogo to BW6 API Bridge** or **BW6 to Flogo API Bridge**.
2. **Choose the API**: select an OpenAPI API from the catalog.

  !!! tip "Just trying it out?"
      Select `bridge-message-api` or `bridge-message-methods-api`. These sample APIs bridge end to end. The other
      sample APIs design only the Flogo app, see [Sample APIs](sample-apis.md).

3. **Describe the bridge**: the name, description, owner and (optional) system of the new component.
4. **TIBCO Platform (optional)**: the `tibcop` profile, the dataplane and the app name prefix for `--deploy`. You can
   also fill these in later in `bridge.conf`.
5. **Choose a location**: the GitHub repository to create.

The template creates the repository and registers it in the catalog as a component that provides the selected API.
The repository contains:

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
    - macOS or Linux with `bash`, `jq` and `curl`;
    - the TIBCO Flogo extension for Visual Studio Code, which provides the Flogo design CLI;
    - the TIBCO Flogo app build CLI (`flogobuild`);
    - TIBCO BusinessWorks 6.12 or later, with `bwdesign` (and `bwadmin` for the local test);
    - for the TIBCO Platform: the TIBCO Platform CLI (`tibcop`) with a logged-in profile, and `yq` v4.

    The scripts detect the CLIs in their default locations. To use other locations, set them in `bridge.conf`.

!!! note "Run the bridge"
    ```bash
    git clone <the new repository>
    cd <the new repository>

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

## The API contract

The bridge covers one resource path: the first path of the API without path parameters. Every `GET`, `POST`,
`PUT`, `PATCH` and `DELETE` operation on that path is bridged when it has a `user` field:

- in the JSON request body for `POST`, `PUT` and `PATCH` (`{"user": "..."}`);
- as a query parameter otherwise (`?user=...`).

The reply is `{"message": "..."}`. The scripts skip the other operations and paths with a warning, and stop with an
error when the API has no operation that follows this contract.

The BW6 app needs these fields in the schemas of the API: `message` in the reply, and for the BW6 to Flogo bridge
also `user` in the request body. When a bridged operation lacks one, the scripts stop before the design with an error
that names the operation and the field. To design and build only the Flogo app, run `./run-bridge.sh --only flogo`.

!!! info "Supported formats"
    The API definition can be Swagger 2.0 or OpenAPI 3, in JSON or YAML (`run-bridge.sh` converts YAML to JSON
    with `yq`).

To bridge your own API, register it in the catalog as an API entity of type `openapi` that follows this contract:

!!! note "catalog-info.yaml"
    ```yaml
    apiVersion: backstage.io/v1alpha1
    kind: API
    metadata:
      name: my-greeting-api
    spec:
      type: openapi
      lifecycle: experimental
      owner: group:default/my-team
      definition:
        $text: ./my-greeting-api.json
    ```

## Deploy to the TIBCO Platform

`./run-bridge.sh --deploy` deploys the called app first, with a private endpoint. It then deploys the entry app
with a public endpoint on `https://<ingress-host>/<prefix>/<app>` and calls the bridge there. Apps that already
exist are upgraded. The public endpoint works with both the Traefik and the nginx ingress controller.

!!! warning "Before you deploy BW6 apps"
    - BW6 apps need the TIBCO Platform license on the dataplane. Without it, the BW6 engine does not start and the
      deploy step stops with an error.
    - The BW6 REST port must not be 8090, which the BW6 runtime on the TIBCO Platform reserves.

## Limitations

- The bridge covers one resource path and one request field (`user`). The reply text is fixed. APIs with other
  schemas, like five of the [sample APIs](sample-apis.md), get only the Flogo app.
- The generated apps are a starting point. Open them in Visual Studio Code and TIBCO Business Studio to add your
  business logic.

!!! warning "The local test recreates the BW6 domain"
    `--test-local` deletes and recreates a local BW6 domain (`FlogoBridgeTest` by default). Don't point it at a
    domain you use for anything else.
