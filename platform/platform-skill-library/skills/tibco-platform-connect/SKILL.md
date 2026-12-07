---
name: tibco-platform-connect
description: >-
  Connect an AI agent to a TIBCO Platform Control Plane through all three access paths — the
  TIBCO Platform MCP servers (ControlPlaneMcp, ObservabilityMcp, FlogoCapabilityMcp,
  BWCapabilityMcp), the TIBCO Platform REST API, and the tibcop CLI — plus kubectl access to the
  data-plane cluster. Use when setting up the skill library, when another TIBCO skill needs
  credentials, when a call fails with 401/403/404, or when the user asks "connect to my control
  plane", "configure the TIBCO MCP servers", "set up tibcop", or "which token do I need".
---

# Connect to TIBCO Platform (MCP · REST API · CLI · kubectl)

Every other skill in this library loads its connection through this one. It ships four
dependency-free helpers in `scripts/` (Python 3 standard library + bash/zsh only):

| File | What it does |
|------|--------------|
| `preflight.sh` | **Source it.** Finds and loads your configuration, defines `tp_mcp`, `tp_api`, `tp_cli_check`, `tp_kube_check`, `tp_status`. |
| `tp_mcp.py` | Calls any TIBCO Platform MCP tool over Streamable HTTP — works even when your agent has no MCP support. |
| `tp_api.py` | Calls the TIBCO Platform REST API with the same token (for REST-only operations). |
| `mcp_config.py` | Writes the native MCP configuration for your AI tool (Claude Code, GitHub Copilot, VS Code, Cursor, Windsurf, Gemini CLI, Codex, any stdio-only client). |

`<skills-dir>` below means the folder that contains this skill's folder, e.g. `.agents/skills`,
`.claude/skills`, `.github/skills` or `~/.agents/skills`.

## 1. One-time setup (the user does this)

1. **Enable the MCP servers** — in TIBCO Control Plane open **Settings** and tick the MCP servers to
   use (Control Plane MCP is required for the Observability and capability MCP servers). Enabling or
   disabling a server requires a **new** token afterwards. See [[tibco-platform-docs]] *TIBCO Control
   Plane MCP Server*.
2. **Generate an OAuth access token** — **Settings › OAuth Token › Generate OAuth token**, choose a
   name and validity, copy the value (it is shown once). The same token works for the MCP servers and
   the REST API. See [[tibco-platform-docs]] *Managing OAuth Access Tokens*.
3. **Create `tibco-platform.env`** from `tibco-platform.env.example` (at the root of the library
   download, or copy the block below) and keep it out of version control:

   ```bash
   PLATFORM_BASE_URL=https://<subscription>.<region>.my.tibco.com   # your CP URL, no path, no trailing slash
   PLATFORM_TOKEN=<oauth-access-token>
   TP_CLI_PROFILE=<tibcop-profile-name>      # optional — CLI flows
   TP_KUBECONFIG=/path/to/dataplane-kubeconfig  # optional — kubectl flows; default = current context
   TP_KUBE_CONTEXT=<expected-context-name>   # optional — warn if kubectl points somewhere else
   ```

   `preflight.sh` looks for it in this order (already-exported variables always win):
   `$TP_ENV_FILE` → `./tibco-platform.env` in the current folder or any parent →
   `~/.config/tibco-platform/tibco-platform.env`.
   The user-level location keeps the token out of every project folder.

## 2. Every session (the agent does this)

```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh
tp_status            # what is configured (never prints the token)
tp_mcp cp listDataplanes '{}'   # smoke test: should list the data planes
```

If `tp_status` says the URL or token is missing, **ask the user** to complete step 1 — never ask them
to paste the token into the chat, and never print it.

## 3. The three access paths

### MCP (preferred for anything an MCP tool can do)

| Server | Path | `tp_mcp` key | Covers |
|--------|------|-------------|--------|
| `ControlPlaneMcp` | `/cp/mcp` | `cp` | data planes, resource instances, capabilities, users/permissions |
| `ObservabilityMcp` | `/o11y/mcp` | `o11y` | metrics, logs, traces |
| `FlogoCapabilityMcp` | `/flogo/mcp` | `flogo` | Flogo apps, builds, deployments |
| `BWCapabilityMcp` | `/bw/mcp` | `bw` | BW6 / BW5 apps, builds, deployments |

**Hybrid rule.** If the user connected the servers natively in the AI tool (section 4), call the tool
of the same name with the same JSON arguments (Claude Code shows it as
`mcp__ControlPlaneMcp__listDataplanes`, other tools use their own prefix). Otherwise — or if the
native tools are not loaded in this session — use the helper; the result is identical:

```bash
tp_mcp cp --list                       # discover tools
tp_mcp cp --schema listCapabilityInstances   # exact argument shape
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'
```

Always check `--schema` before the first call of a tool: Control Plane list tools take **arrays**
(`{"dataPlaneName":["x"]}`), while Flogo/BW tools nest a **string** under `baseInput.dataPlaneId`.

### REST API (for operations the MCP servers do not expose)

Upgrades, Activation Server provisioning, licence management, data-plane commands and some
capability state are REST-only. Use the same token:

```bash
tp_api GET  "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade"
tp_api GET  "/cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB"
tp_api PUT  "/cp/api/v1/data-planes/<data-plane-id>/upgrade" @body.json
```

Non-2xx responses exit non-zero and print the status and error body (`CP-xxxxx` codes). The OpenAPI
specs and MCP tool inventories for each release are published in the marketplace *Platform APIs*
entry:
<https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122>.

### tibcop CLI (registration scripts, guided flows, scripting)

1. Download the CLI from **TIBCO Control Plane › Downloads › Platform CLI** and put `tibcop` on the
   `PATH`.
2. The user runs `tibcop initialize` (or `tibcop add-profile`) once — it opens a browser login, so
   **ask the user to run it in their own terminal**. Put the profile name in `TP_CLI_PROFILE`.
3. The agent verifies with `tp_cli_check` and always passes `--profile "$TP_CLI_PROFILE"`.

If `tp_cli_check` reports an expired token, ask the user to run
`tibcop login --profile "$TP_CLI_PROFILE"` in their terminal. See [[tibco-platform-docs]]
*TIBCO Platform CLI*.

### kubectl / helm (data-plane cluster — inspection and registration only)

`preflight.sh` exports `KUBECONFIG=$TP_KUBECONFIG` **only if that file exists** (pointing kubectl at a
missing file silently falls back to another cluster). Then:

```bash
tp_kube_check        # prints the context and checks the cluster answers
```

Show the context to the user and get confirmation before any command that changes the cluster. To
create a kubeconfig for a managed cluster, the user runs (examples, adapt names):

```bash
aws eks update-kubeconfig --name <cluster> --region <region> --kubeconfig ~/.kube/tibco-dp.yaml   # Amazon EKS
az aks get-credentials --resource-group <rg> --name <cluster> --file ~/.kube/tibco-dp.yaml          # Azure AKS
KUBECONFIG=~/.kube/tibco-dp.yaml gcloud container clusters get-credentials <cluster> --region <region>  # Google GKE
```

…then sets `TP_KUBECONFIG=~/.kube/tibco-dp.yaml`. On-prem / OpenShift / local clusters: use the
kubeconfig the cluster admin provides.

## 4. Connect the MCP servers natively in the AI tool (optional, recommended)

Native tools let the agent call the platform without a shell. Generate the configuration for the tool
in use — the base URL is filled in, the token stays an environment-variable reference:

```bash
python3 <skills-dir>/tibco-platform-connect/scripts/mcp_config.py --tool <tool>           # print
python3 <skills-dir>/tibco-platform-connect/scripts/mcp_config.py --tool <tool> --write   # merge into the file (makes a .bak)
```

| `--tool` | AI tool | File written |
|----------|---------|--------------|
| `claude` | Claude Code | `./.mcp.json` |
| `copilot` | GitHub Copilot CLI / VS Code agent / Copilot app | `./.mcp.json` (`--global`: `~/.copilot/mcp-config.json`) |
| `vscode` | VS Code legacy `servers` format (prompts for the token, stores it in VS Code secret storage) | `./.vscode/mcp.json` |
| `cursor` | Cursor | `./.cursor/mcp.json` (`--global`: `~/.cursor/mcp.json`) |
| `windsurf` | Windsurf | `~/.codeium/windsurf/mcp_config.json` |
| `gemini` | Gemini CLI | `./.gemini/settings.json` (`--global`: `~/.gemini/settings.json`) |
| `codex` | OpenAI Codex CLI / IDE | `~/.codex/config.toml` (`bearer_token_env_var`) |
| `stdio` | any client that only runs local stdio servers (bridges via `npx mcp-remote`) | print only |

Add `--servers cp,o11y` to connect only some servers. Except for `vscode` and `stdio`, the AI tool
must be started from an environment where `PLATFORM_TOKEN` is exported (e.g. `source preflight.sh`
first, or export it in the shell profile). Restart the AI tool after changing the configuration.

## 5. Troubleshooting

| Symptom | Cause / fix |
|---------|-------------|
| `HTTP 401` | Token expired or revoked → generate a new one (Settings › OAuth Token), update `PLATFORM_TOKEN`. Also required after enabling/disabling an MCP server. |
| `HTTP 403` / `CP-20101` | Token is valid but the user lacks the permission (e.g. Capability Manager on that data plane) → ask a CP admin. |
| `HTTP 404` on `/…/mcp` | MCP server not enabled under Settings, or `PLATFORM_BASE_URL` contains a path. |
| `//cp/mcp` in errors | Trailing slash on the base URL — `preflight.sh` strips it; check hand-written configs. |
| Native MCP tools missing | The AI tool was started without `PLATFORM_TOKEN` in its environment, or not restarted after config change → use `tp_mcp` meanwhile. |
| `cannot reach` / sandbox errors | The agent's command sandbox may block network or the cluster API → ask the user to allow the command outside the sandbox or run it themselves. |
| kubectl returns a different cluster | `TP_KUBECONFIG` unset/wrong → `tp_kube_check`, set `TP_KUBE_CONTEXT` to catch it. |

## Safety rules

- Never print, log or echo `PLATFORM_TOKEN`, registry passwords, or commands that embed credentials.
- Never ask the user to paste a token into the chat; they put it in `tibco-platform.env` or the
  environment themselves.
- Confirm the target (CP host from `tp_status`, data plane, kubectl context) with the user before any
  mutating call.
