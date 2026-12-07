# Connecting (MCP, API, CLI)

The skills talk to TIBCO Platform through three interfaces, plus the data-plane cluster. All of the
plumbing lives in one skill — [`tibco-platform-connect`](skills/tibco-platform-connect.md) — so every
other skill connects the same way.

```text
 your AI tool ──► skill (SKILL.md) ──► tibco-platform-connect helpers
                                         │
           ┌─────────────────────────────┼──────────────────────────────┬────────────────────┐
           ▼                             ▼                              ▼                    ▼
   MCP servers                     REST API                         tibcop CLI           kubectl / helm
   /cp/mcp  /o11y/mcp              /cp/api/v1/…                     your CLI profile     data-plane cluster
   /flogo/mcp  /bw/mcp             (same OAuth token)               (browser login)      (your kubeconfig)
           └──────────── TIBCO Control Plane ($PLATFORM_BASE_URL) ──┘
```

## Configuration

Everything is configured with environment variables, typically from a `tibco-platform.env` file
(template: `tibco-platform.env.example`).

| Variable | Required | Meaning |
|----------|:---:|---------|
| `PLATFORM_BASE_URL` | yes | Control Plane subscription URL, e.g. `https://<subscription>.<region>.my.tibco.com` — no path, no trailing slash |
| `PLATFORM_TOKEN` | yes | OAuth access token (**Settings › OAuth Token › Generate OAuth token**); used by the MCP servers and the REST API |
| `TP_CLI_PROFILE` | no | `tibcop` profile name, for CLI steps |
| `TP_KUBECONFIG` | no | kubeconfig of the data-plane cluster; empty = current kubectl context |
| `TP_KUBE_CONTEXT` | no | expected kubectl context; the skills warn when kubectl points elsewhere |
| `TP_ENV_FILE` | no | explicit path of the env file to load |

The agent runs `source <skills-dir>/tibco-platform-connect/scripts/preflight.sh` at the start of a
task, where `<skills-dir>` is the folder you installed the skills into: `.agents/skills` in your
project, or `~/.agents/skills` after `install.sh --user`. It loads the **first** env file it
finds — `$TP_ENV_FILE`, then `tibco-platform.env` in the
current folder or any parent folder, then `~/.config/tibco-platform/tibco-platform.env` — and
variables already exported in your shell always win. It then defines the helpers `tp_status`,
`tp_mcp`, `tp_api`, `tp_cli_check` and `tp_kube_check`.

!!! warning "Keep the token out of version control"
    The installer adds `tibco-platform.env` to `.gitignore`, and the user-level file is created
    readable only by you.

## MCP servers

| Server | Endpoint | `tp_mcp` key | Use |
|--------|----------|:---:|-----|
| Control Plane MCP (`ControlPlaneMcp`) | `/cp/mcp` | `cp` | data planes, resource instances, capability provisioning, namespaces, alerts |
| Observability MCP (`ObservabilityMcp`) | `/o11y/mcp` | `o11y` | application health, metrics, violations, charts, dashboards |
| Flogo capability MCP (`FlogoCapabilityMcp`) | `/flogo/mcp` | `flogo` | Flogo apps, builds, connectors, deploy, scale |
| BusinessWorks capability MCP (`BWCapabilityMcp`) | `/bw/mcp` | `bw` | BW6 and BW5 apps, builds, deploy, scale, Control Tower inventory |

**Enable them** in the Control Plane under **Settings** (the Observability and capability MCP servers
need the Control Plane MCP server enabled too), then generate the token — the token must be
regenerated whenever a server is enabled or disabled.

!!! info "Self-hosted Control Plane"
    An administrator first has to deploy the servers (`enabled: true` for each server in the
    `tibco-cp-base` chart values; off by default) — see the documentation chapter *TIBCO Control
    Plane MCP Server*.

The agent can reach them two ways, and the skills support both:

1. **Natively** — your AI tool connects to the servers and the agent sees them as tools. The
   generated files reference the token as an environment variable; they never contain it. Per-tool
   details are in [Using with your AI tool](ai-tools.md).

  !!! note "Write the MCP configuration for your tool"
      ```bash
      python3 <skills-dir>/tibco-platform-connect/scripts/mcp_config.py --tool <tool> --write
      ```

2. **Through the helper** — no configuration in the AI tool at all:

  !!! note "Call MCP tools through `tp_mcp`"
      ```bash
      tp_mcp cp --list                                   # the server's tools
      tp_mcp cp --schema listCapabilityInstances         # a tool's input schema
      tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'
      ```

!!! info "The hybrid rule"
    The skills use the native tool when it is loaded, otherwise they call the same tool with the same
    arguments through `tp_mcp`. The result is identical, so a skill works the same in every tool.

!!! tip "TIBCO Developer Hub has its own MCP server"
    It serves catalog and scaffolder tools at `/api/mcp-actions/v1` on each Developer Hub instance.
    These skills do not need it.

## REST API

Some operations have no MCP tool: data-plane and capability **upgrades**, **EMS** and
**ActiveSpaces** provisioning, **licences** and Activation Servers, fetching the
**helm/cleanup commands** for a data plane, and the Control Plane's stored state of a capability.
The skills call them with the same token through `tp_api`:

!!! note "Call the REST API through `tp_api`"
    ```bash
    tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade"
    tp_api GET "/cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB"
    tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/upgrade" @body.json
    ```

The OpenAPI specifications and MCP tool inventories for each release are in the
[Platform APIs](https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis)
marketplace entry.

## tibcop CLI

Used for registering a Kubernetes data plane (the CLI produces the helm script to run on the
cluster), some provisioning paths such as EMS, and for verifying a teardown.

1. Download it from **Control Plane › Downloads › Platform CLI** and put `tibcop` on your `PATH`.
2. Create a profile **in your own terminal** — it opens a browser login:
   `tibcop initialize` (first time) or `tibcop add-profile`.
3. Set `TP_CLI_PROFILE` to the profile name. The skills check it with `tp_cli_check` and pass
   `--profile "$TP_CLI_PROFILE"` on every call.

!!! warning "The CLI login expires on its own"
    It expires independently of the token. When a skill reports it, run
    `tibcop login --profile <profile>` yourself.

## kubectl and helm

Needed for the cluster side of provisioning, upgrades and teardown, and for Kubernetes inspection and
root-cause analysis. Set `TP_KUBECONFIG` to the data-plane cluster's kubeconfig (or leave it empty to
use your current context) and, ideally, `TP_KUBE_CONTEXT` to the context name. The skills run
`tp_kube_check` and show you the context before trusting any data or changing anything.

!!! note "Get a kubeconfig for a managed cluster"
    ```bash
    aws eks update-kubeconfig --name <cluster> --region <region> --kubeconfig ~/.kube/tibco-dp.yaml
    az aks get-credentials --resource-group <resource-group> --name <cluster> --file ~/.kube/tibco-dp.yaml
    KUBECONFIG=~/.kube/tibco-dp.yaml gcloud container clusters get-credentials <cluster> --region <region>
    ```

!!! warning "Check the kubectl context"
    If the kubeconfig is missing, kubectl silently falls back to your default context — often a
    local cluster — and returns plausible but wrong results. Setting `TP_KUBE_CONTEXT` makes the
    skills catch this.

## Which skill uses what

| Skill | MCP | REST API | `tibcop` | kubectl/helm |
|-------|:---:|:---:|:---:|:---:|
| `tibco-platform-overview` | ✅ | optional | optional | optional |
| `tibco-platform-docs` | — | — | — | — |
| `tibco-provision` | ✅ | ✅ | for DP registration / EMS | for DP registration |
| `tibco-upgrade` | ✅ | ✅ | optional | for DP infrastructure |
| `tibco-teardown` | ✅ | ✅ | ✅ | for cluster cleanup |
| `tibco-observability` | ✅ | — | — | — |
| `tibco-kubernetes-inspect` | optional | — | — | ✅ |
| `tibco-root-cause-analysis` | ✅ | ✅ | — | ✅ (read-only) |
| `tibco-deploy-on-prem` | — | — | — | ✅ |

## Permissions

The token and the CLI act with **your** Control Plane permissions. Reads need view access to the
data planes; provisioning and teardown need the **Data Plane Manager**, **Capability Manager** and
**Application Manager** permissions on the data planes concerned. For read-only use (overview,
observability, RCA), generate the token as a user with viewer permissions only.

!!! tip "`403 CP-20101` on one data plane"
    A token that can list every data plane can still get `403 CP-20101` for one data plane's
    capabilities. That is a missing permission on that data plane, not an empty data plane.

## Troubleshooting

| Symptom | Cause and fix |
|---------|---------------|
| `tp_status` shows no URL or token | No env file found → create `tibco-platform.env` (see above) or set `TP_ENV_FILE`. |
| `HTTP 401` from every call | Token expired or revoked → generate a new one and update `PLATFORM_TOKEN`. Also needed after enabling or disabling an MCP server. |
| `HTTP 403` / `CP-20101` | Missing permission on that data plane → ask a Control Plane administrator. |
| `HTTP 404` on `…/mcp` | That MCP server is not enabled under **Settings** (self-hosted: not deployed), or `PLATFORM_BASE_URL` contains a path. |
| The agent has no native TIBCO tools | The AI tool was started without `PLATFORM_TOKEN` in its environment, or was not restarted after the configuration change. The skills fall back to `tp_mcp` meanwhile. |
| `tibcop` asks to log in | CLI login expired → `tibcop login --profile <profile>` in your terminal. |
| Network errors only inside the agent | The agent's command sandbox blocks the Control Plane, the cluster or docs.tibco.com → allow the command outside the sandbox, or run it yourself. |
| kubectl shows unexpected nodes or namespaces | Wrong cluster → check `TP_KUBECONFIG`, set `TP_KUBE_CONTEXT`, run `tp_kube_check`. |
