# AGENTS.md — TIBCO Platform Skill Library

Instructions for any AI agent (GitHub Copilot, Claude Code, OpenAI Codex, Cursor, Gemini CLI,
Windsurf, …) working with a **TIBCO Platform** Control Plane (CP) and its data planes (DPs) through
the skills in [`skills/`](skills/). Each skill is a standard [Agent Skill](https://agentskills.io)
folder (`SKILL.md` + resources) and is self-contained; this file is the library-wide summary.

## Skills

| Skill | Use it to… | Changes things? |
|-------|-----------|-----------------|
| [`tibco-platform-connect`](skills/tibco-platform-connect/SKILL.md) | set up and test access: MCP servers, REST API, `tibcop` CLI, kubectl. **Every other skill loads its helpers from here.** | no |
| [`tibco-platform-overview`](skills/tibco-platform-overview/SKILL.md) | summarise data planes, capabilities, status, resource instances, available versions | no |
| [`tibco-platform-docs`](skills/tibco-platform-docs/SKILL.md) | answer product questions from the CP 1.22.0 documentation (161 chapters, loaded on demand, cited) | no |
| [`tibco-provision`](skills/tibco-provision/SKILL.md) | register a Kubernetes data plane, create resource instances, provision capabilities (Flogo, BW6, BW5, Developer Hub, EMS, ActiveSpaces) | **yes** |
| [`tibco-upgrade`](skills/tibco-upgrade/SKILL.md) | upgrade data-plane infrastructure and capability instances in the right order | **yes** |
| [`tibco-teardown`](skills/tibco-teardown/SKILL.md) | remove one confirmed data plane and clean up the cluster | **yes** |
| [`tibco-observability`](skills/tibco-observability/SKILL.md) | application health, metrics, logs, traces, violations via `ObservabilityMcp` | no |
| [`tibco-kubernetes-inspect`](skills/tibco-kubernetes-inspect/SKILL.md) | inspect the data-plane cluster (pods, PVCs, nodes, events, ingress) | no |
| [`tibco-root-cause-analysis`](skills/tibco-root-cause-analysis/SKILL.md) | find the root cause of a failure (404/502, red DP, crashloop, TLS/DNS) and write an RCA report | no |
| [`tibco-deploy-on-prem`](skills/tibco-deploy-on-prem/SKILL.md) | install a self-hosted TIBCO Platform on a local/on-prem Kubernetes cluster with the public provisioner | **yes** |

Start with `tibco-platform-overview` when the request is vague; it routes to the others.

## Connecting (read first)

```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # <skills-dir> = folder holding the skills
tp_status
```

Configuration comes from environment variables or a `tibco-platform.env` file (template:
[`tibco-platform.env.example`](tibco-platform.env.example)) — see `tibco-platform-connect` for
the lookup order. Required: `PLATFORM_BASE_URL` (CP subscription URL) and `PLATFORM_TOKEN` (an
OAuth access token from **Settings › OAuth Token**). Optional: `TP_CLI_PROFILE`, `TP_KUBECONFIG`,
`TP_KUBE_CONTEXT`.

The platform is reached three ways, all with the same token except the CLI:

| Path | How | Use for |
|------|-----|---------|
| **MCP** | native MCP tools if the user connected the servers in the AI tool, else `tp_mcp <cp\|o11y\|flogo\|bw> <tool> '<json>'` | reads, capability provisioning, apps, observability |
| **REST API** | `tp_api <METHOD> <path> ['<json>'\|@file]` | REST-only operations: upgrades, AS/EMS provisioning, licences, DP commands, capability CP-side state |
| **`tibcop` CLI** | `tibcop … --profile "$TP_CLI_PROFILE"` (the user logs in once in their own terminal) | registering data planes (prints helm scripts), scripted provisioning, validation |

**Hybrid rule.** Prefer the native MCP tool when it is loaded; otherwise call the same tool with the
same JSON via `tp_mcp`. Check the argument shape with `tp_mcp <srv> --schema <tool>` first.
To connect the servers natively, run
`python3 <skills-dir>/tibco-platform-connect/scripts/mcp_config.py --tool <claude|copilot|vscode|cursor|windsurf|gemini|codex|stdio>`.

## Platform facts the skills rely on (CP 1.22)

- **MCP servers** (enable them in CP **Settings**; regenerate the token after toggling):
  `ControlPlaneMcp` `/cp/mcp` (data planes, resource instances, namespaces, alerts,
  `manageCapability{Flogo,BWCE,BW5CE,TIBCOHUB}`, `manageCapabilityInstance`), `ObservabilityMcp`
  `/o11y/mcp` (`analyze_application`, `detect_violations`, `query_metrics`, charts, dashboards),
  `FlogoCapabilityMcp` `/flogo/mcp`, `BWCapabilityMcp` `/bw/mcp` (BW6 + BW5, incl. read-only Control
  Tower inventory). TIBCO Developer Hub serves its own MCP server at `/api/mcp-actions/v1` on the Hub.
- **Capability IDs:** `FLOGO`, `BWCE` (= BW6), `BW5CE` (BW5), `TIBCOHUB` (TIBCO Developer Hub), `EMS`,
  `AS` (ActiveSpaces), `HAWKCONSOLE` / `BWADAPTER` (Control Tower infra components).
- **How each capability can be provisioned:**

  | Capability | MCP tool | REST `POST …/data-planes/{dp}/capabilities/{id}` | `tibcop provision-capability` |
  |---|---|---|---|
  | FLOGO, BWCE, BW5CE, TIBCOHUB | ✅ `manageCapability*` | ✅ | ✅ |
  | EMS | ❌ | ✅ | ✅ |
  | AS | ❌ | ✅ | ❌ |

- **Order of operations:** register DP → resource instances (storage class, ingress controller;
  EMS also needs activation) → capability. Upgrades: CP → DP infrastructure → capabilities (otherwise
  `CP-10500`). From 1.18 on, capability X.Y needs DP infra ≥ X.Y and CP ≥ X.Y.
- **Error envelope:** `errorCode` / `errorMsg` / `contextAttributes` (e.g. `ATMOSPHERE-11006`
  forbidden, `CP-20101` missing Capability Manager permission on that DP).
- **API specs** for each release: the marketplace *Platform APIs* entry —
  <https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122>.

## Gotchas that cause most failures

- CP list tools (`listResourceInstances`, `listCapabilityInstances`) take **arrays**:
  `{"dataPlaneName":["<name>"]}`. Flogo/BW tools take a **string** nested in `baseInput`:
  `{"baseInput":{"dataPlaneId":"<id>"}}`. A flat or wrongly-typed selector errors.
- Resource types: `STORAGE_CLASS`, `INGRESS_CONTROLLER`, `NAMESPACE`, `GATEWAYAPI`, `DB_CONFIG`,
  `ACTIVATION_SERVER` (not `STORAGE` / `INGRESS`).
- A token that can list every DP can still get `403 CP-20101` on one DP's capabilities: that is a
  **missing role on that DP**, not an empty DP. Do not report "no capabilities" from it.
- `HTTP 401 … Invalid or expired access-token` from every server = expired token, not a broken server.
- `tibcop tplatform:unregister-dataplane` **exits 0 when it fails** — verify with
  `tibcop tplatform:validate --type=dataplane -n <dp> -s not-exists`. `--onlyPrintScripts` on
  unregister is **not** read-only. Fetch cleanup commands first (`…/commands/delete`).
- Helm commands returned by the CP embed a registry password — never print them.
- EMS needs activation (Activation Server URL or the DP licence file) **before** provisioning, else
  the install hook fails and the CP rolls back.
- An empty Kubernetes DP still runs 9 base deployments (`tp-tibtunnel`, `tp-dp-monitor-agent`,
  `provisioner-agent`, `cpdpproxy`, `tp-cp-proxy`, `o11y-service`, `otel-userapp`,
  `otel-userapp-metrics`, `jaeger-allinone`).
- The DP observability stack carries app/capability metrics only — `kube_*`, `container_*`,
  `node_*` return nothing; use kubectl for scheduling/PVC/node questions.
- Verify the kubectl context before trusting cluster data: an unset or missing kubeconfig silently
  falls back to another cluster (often a local Docker Desktop one) with plausible-but-wrong results.
  When handing a command to the user, give **one command on one line** with any env prefix directly
  on the command.
- NGINX Ingress Controller is no longer recommended by TIBCO from CP 1.22 — prefer Traefik, HAProxy
  or Gateway API for new data planes.

## Conventions

- **Read-only first.** Confirm the target (CP host from `tp_status`, data plane, kubectl context)
  with the user before every mutating action; touch exactly what was confirmed.
- **Never print secrets** — `PLATFORM_TOKEN`, registry credentials, licence contents, or commands
  that embed them. Never ask the user to paste a token into the chat.
- **Ask, don't guess** names, sizes, versions or namespaces; offer the values discovered via MCP.
- **Cite the docs** for product claims with `skills/tibco-platform-docs/cite.py`.
- **Sandboxed agents:** cluster, registry and docs.tibco.com access may be blocked — ask the user to
  allow the command outside the sandbox or to run it themselves.
- No git commits or pushes unless the user asks.
