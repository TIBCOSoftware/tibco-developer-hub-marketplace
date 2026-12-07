---
name: tibco-platform-overview
description: Entry point of the TIBCO Platform Skill Library and read-only overview of a TIBCO Platform Control Plane. Routes a request to the right sibling skill (connect, docs, provision, upgrade, teardown, observability, Kubernetes inspect, root-cause analysis, on-prem deploy), explains the three access paths (MCP servers, REST API, tibcop CLI), carries the capability matrix and platform-wide gotchas, and produces a snapshot of data planes, capabilities, health/tunnel status, resource instances, the capability version catalog and (optionally) apps. Use when the user asks what is on the platform, to see/list data planes or capabilities, for a platform health summary, which TIBCO Platform skill to use, or how to work with the TIBCO Platform from an AI agent. Read-only; makes no changes.
---

# TIBCO Platform Overview

**Start here.** This skill is three things:
1. The **router** of the TIBCO Platform Skill Library — it tells you which sibling skill to use.
2. The home of **platform-wide knowledge** the other skills rely on: access paths, capability
   matrix, gotchas.
3. A **read-only snapshot** of the Control Plane: data planes → capabilities → status, resource
   instances, the capability version catalog, and optionally apps.

## Which skill to use
All skills live side by side in the same skills folder. Invoke one by name, or just describe the
task — agents that support Agent Skills pick the skill from its description.

| Skill | Use it when… |
|-------|--------------|
| `tibco-platform-overview` (this one) | "What is on my platform?" — data planes, capabilities, health, resource instances, versions; or "which skill do I need?". |
| `tibco-platform-connect` | First-time setup or any auth problem: configure `PLATFORM_BASE_URL` / `PLATFORM_TOKEN`, the `tibcop` profile and the data-plane kubeconfig; connect the MCP servers to your agent; fix 401s / expired tokens. **Every other skill depends on it.** |
| `tibco-platform-docs` | Product-knowledge questions — concepts, configuration options, terminology, CLI flags, prerequisites, "where is this in the docs" (CP 1.22 docs, loaded chapter by chapter). |
| `tibco-provision` | Register a new Kubernetes data plane and/or provision capabilities (Flogo, BW6, BW5, TIBCO Developer Hub, EMS, ActiveSpaces) incl. their storage and ingress resource instances. |
| `tibco-upgrade` | Upgrade data-plane infrastructure and/or capability instances to a newer release (infra first, then capability). |
| `tibco-teardown` | Remove exactly one data plane — optionally its apps, builds and capabilities — unregister it from the CP and clean up the cluster. |
| `tibco-observability` | App health and performance: metrics (CPU/memory/errors/latency), threshold violations, degradation checks, charts and dashboards via the Observability MCP. |
| `tibco-kubernetes-inspect` | See what really runs in the data-plane cluster — pods, deployments, namespaces, events, resource requests; debug a red data plane or capability. |
| `tibco-root-cause-analysis` | Something is broken (404/502/503, red DP, crashloop, ingress/DNS/TLS fault, failed provisioning) and you need the *root cause*, proof, a fix proposal and an RCA report. |
| `tibco-deploy-on-prem` | Install the TIBCO Platform itself (Control Plane + data plane) on-prem on a Kubernetes cluster you own, headless, via the public `TIBCOSoftware/platform-provisioner`. |

Typical chains:
- **New environment:** `tibco-platform-connect` → `tibco-provision` → this skill to verify.
- **Something is wrong:** this skill (status) → `tibco-kubernetes-inspect` / `tibco-root-cause-analysis`
  → fix via `tibco-provision`, `tibco-upgrade` or `tibco-teardown`.
- **New release:** `tibco-platform-docs` (release notes) → `tibco-upgrade`.

## Three ways to reach the platform
All three are configured by the `tibco-platform-connect` skill — send the user there for setup,
tokens, CLI login and kubeconfig.

| Path | Endpoint | Auth | Best for |
|------|----------|------|----------|
| **MCP** | 4 MCP servers under `$PLATFORM_BASE_URL` (table below) | `Authorization: Bearer $PLATFORM_TOKEN` | Reads, capability + resource-instance provisioning, apps, observability. |
| **REST API** | `$PLATFORM_BASE_URL/cp/api/v1/…` (plus the capability APIs) | same bearer token | Anything without an MCP tool: data-plane / capability upgrade + cleanup commands, AS/EMS provisioning, licences, activation servers, the CP-side capability state. |
| **`tibcop` CLI** | `tibcop tplatform:*` | its own OAuth login per profile (`$TP_CLI_PROFILE`), which also expires | Registering a new k8s data plane (emits a helm script), EMS via the CLI, scripted fallback. |

The Kubernetes cluster of a data plane (kubectl/helm) is a fourth, separate access — needed only for
registering, upgrading or tearing down data-plane infrastructure and for cluster inspection. Not
every user has it; skills ask first.

### MCP servers
| Server | Path | `tp_mcp` alias | Tools (1.22) | Purpose |
|--------|------|----------------|--------------|---------|
| `ControlPlaneMcp` | `/cp/mcp` | `cp` | 26 | Data-plane lifecycle, `manageCapability{Flogo,BWCE,BW5CE,TIBCOHUB}`, resource instances (storage/ingress/activation server…), namespaces, licences, alerts. |
| `ObservabilityMcp` | `/o11y/mcp` | `o11y` | 17 | App health (`analyze_application`), `detect_violations`, `query_metrics`, `chart_*`, `dashboard_*`. |
| `FlogoCapabilityMcp` | `/flogo/mcp` | `flogo` | 19 | Flogo apps/builds/connectors/versions, scale, deploy. |
| `BWCapabilityMcp` | `/bw/mcp` | `bw` | 51 | BW5/BW6 apps/builds/connectors/versions, smart-engine reports, read-only Control Tower inventory (`bw5ct_*`/`bw6ct_*`), auto-discovered apps (`bw_*autodiscovered*`). |

A fifth server, the **TIBCO Developer Hub MCP** (`/api/mcp-actions/v1`, 13 `catalog.*` /
`scaffolder.*` tools), is served by each Developer Hub instance itself, not under the CP URL. Since
1.21 every platform tool carries MCP annotations (`readOnlyHint` / `destructiveHint` /
`idempotentHint`) — use them to tell reads from writes.

### Calling convention (hybrid)
If your agent has the MCP server connected natively, call the tool of the same name with the same
JSON arguments (e.g. Claude Code exposes it as `mcp__ControlPlaneMcp__listDataplanes`). Otherwise use
`tp_mcp`. Native tools are available only if the user connected the MCP servers in their agent (see
`tibco-platform-connect`; its `scripts/mcp_config.py --tool <claude|copilot|vscode|cursor|windsurf|gemini|codex|stdio>`
generates the agent's MCP configuration). The MCP servers must be enabled in the CP **Settings**, and
the token regenerated after toggling them. The shell helpers work in every agent:
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads config, defines the helpers below
tp_mcp cp listDataplanes '{}'                                      # call a tool: cp | o11y | flogo | bw
tp_mcp cp --list                                                   # list a server's tools
tp_mcp cp --schema manageCapabilityFlogo                           # inspect a tool's input schema
tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade"   # REST call with the same token
tp_cli_check                                                       # tibcop installed + $TP_CLI_PROFILE logged in?
tp_kube_check                                                      # which kubectl context, and does it answer?
```
`<skills-dir>` is the folder that contains this skill's folder (e.g. `.agents/skills`,
`.claude/skills`, `.github/skills`).

Platform API (OpenAPI) and MCP tool definitions (incl. each tool's `inputSchema`) plus cumulative
per-release changelogs:
https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122

### Auth facts every skill needs
- **API token** (`PLATFORM_TOKEN`, an OAuth access token from the CP's **Settings › OAuth Token**) —
  used by the MCP servers and the REST API. It **expires**: an expired token gives
  `HTTP 401 … Invalid or expired access-token` from every server. That means "re-issue the token",
  not "the server is broken". Never ask the user to paste a token into the chat — it belongs in their
  environment or `tibco-platform.env` (see `tibco-platform-connect`).
- **`tibcop` login** — separate from the API token and **also expires**. When CLI commands fail auth,
  ask the user to run `tibcop login --profile "$TP_CLI_PROFILE"` in their own terminal.
- **Permissions are per data plane.** A token can list every DP (`listDataplanes`) and still get
  `403 CP-20101` / `CP-20100` — *"You don't have Capability Manager permission for this Data Plane"*
  — from `listCapabilityInstances` and the Flogo/BW summary tools on a given DP. That means a
  **missing role on that DP**, not an empty or broken DP — never report "no capabilities" from it.
  Fix: issue a token for a user with Capability Manager on that DP. Until then, fall back to
  `listDataplanes`' `capabilities[]` and the cluster.

### `tibcop` CLI facts
- Version: `tibcop --version` (`tibcop version` is not a command). Newer `tibcop` builds are
  downloaded from the Control Plane UI. `tibcop tplatform --help` is the authoritative command index —
  the 1.22 docs' CLI reference is out of date (it lists `provision-capability -c TIBCOHUB|BWCE|FLOGO`
  only), so check `--help` on the binary, not the docs.
- Command names to get right: `tplatform:list-dataplane-commands` (not `…:dataplane-commands`);
  **`tplatform:refresh-capability` does not exist** — use `tplatform:upgrade-capability` or
  `tplatform:upgrade-dataplane -o` (print-only).
- `tplatform:unregister-dataplane` **exits 0 when it fails** (prints `Deleting data plane failed`;
  the CP error only shows with `--debug`). Verify with
  `tplatform:validate --type=dataplane -n <data-plane-name> -s not-exists` (rc 0 = gone; `validate`'s
  rc is reliable). `--onlyPrintScripts` on unregister is **not** read-only — fetch the cleanup
  commands first (`…/commands/delete`). Details in `tibco-teardown`.
- Pass `--debug` only to state-changing commands, never to `validate` / `list-*` or polling loops.
- 1.21 added EMS to `provision-capability` / `delete-capability-instance`, plus
  `create-activation-server-resource-instance` (`-s SUBSCRIPTION|DATAPLANE`) and
  `link-/unlink-resource-instance-to/from-dataplane -t ACTIVATION_SERVER`. There is no CLI command for
  licence files.
- 1.19 added CP bootstrap commands: `init --platform-init` (bootstraps the ADMIN subscription; implied
  when `--cpurl` is an *admin* URL) and the chain `generate-cert` → `configure-idp` →
  `create-subscription` → `register-cp-client` → `exchange-cp-token`. Each consumes the prior step's
  credential, and the CP IAT from `create-subscription` is single-use (`register-cp-client` revokes it).

## Read-only snapshot — steps
This part is **read-only** — never call create/update/delete tools from this skill.

1. **Preflight.** `source <skills-dir>/tibco-platform-connect/scripts/preflight.sh`. If it warns that
   `PLATFORM_BASE_URL` / `PLATFORM_TOKEN` are not set, or calls return 401, send the user to the
   `tibco-platform-connect` skill. (No `tibcop` login and no Kubernetes access needed.)
2. **Data planes.** `tp_mcp cp listDataplanes '{}'`. Each item has `data-plane-name`,
   `data-plane-id`, `status` (green/amber/red), `tibtunnel-connected`, `namespace`,
   `registered-region`, and a `capabilities` array (`capability-id` ∈ FLOGO/BWCE/BW5CE/TIBCOHUB/EMS,
   plus **AS** (ActiveSpaces) and **INFRAMCPSERVER** (1.19+) — don't treat an unfamiliar id as an
   error; `getCapabilitiesMetadata` in step 5 is the authoritative list).
3. **Capability instances (optional detail).** For richer per-capability state:
   `tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'` (omit the filter for all).
4. **Resource instances (optional).** `tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"]}'`
   — storage classes, ingress controllers, etc. Filter by `resourceType` if asked.
5. **Version catalog.** `tp_mcp cp getCapabilitiesMetadata '{}'` — supported capabilities and versions.
6. **Apps (only if the user asks).** `tp_mcp cp listApps '{}'` or filter by `dataPlaneName`/`appStatus`.

### Output format
Render a compact summary the user can scan:

- **Data planes** table: Name · Status · Tunnel · Region · Namespaces · Capabilities.
- Flag unhealthy planes (status `red`/`amber` or `tibtunnel-connected:false`) and surface the
  data plane's `message` field for those.
- **Capability catalog**: capability → latest version available.
- Keep it terse; only expand resource instances / apps when relevant or requested.
- If a plane shows `red`/no tunnel, suggest `tibco-kubernetes-inspect` (pods) or
  `tibco-root-cause-analysis` (why).

## Capability matrix
Capability IDs (identifiers — use them verbatim in tool calls and API paths):

| ID | Product |
|----|---------|
| `FLOGO` | TIBCO Flogo® |
| `BWCE` | TIBCO BusinessWorks 6 (Containers) — "BW6" |
| `BW5CE` | TIBCO BusinessWorks 5 (Containers) — "BW5" |
| `TIBCOHUB` | TIBCO Developer Hub |
| `EMS` | TIBCO Enterprise Message Service™ |
| `AS` | TIBCO ActiveSpaces® |
| `EMSMCP` | EMS MCP Server |
| `INFRAMCPSERVER` | Platform Infra MCP Server |

The capability catalog (`tibcop tplatform:list-capabilities`, `getCapabilitiesMetadata`) may list
further ids (e.g. `FTL`, `MCPGATEWAY`, `BPM`) that the *Provision a capability* page doesn't offer for
k8s data planes.

**How each one can be provisioned (CP 1.22):**

| Capability | `tibcop` ≥ 1.21 `-c` | REST `POST /cp/api/v1/data-planes/{dataPlaneId}/capabilities/{capabilityId}` | CP MCP tool |
|---|---|---|---|
| `FLOGO`, `BWCE`, `BW5CE`, `TIBCOHUB` | ✅ | ✅ | ✅ `manageCapability{Flogo,BWCE,BW5CE,TIBCOHUB}` |
| `EMS` | ✅ | ✅ `emsCapabilityProvisionSchema` | ❌ |
| `AS` | ❌ | ✅ `asCapabilityProvisionSchema` | ❌ |
| `EMSMCP`, `INFRAMCPSERVER` | ❌ | ❌ not in the enum, no schema | ❌ — **UI-only** |
| `HAWKCONSOLE`, `BWADAPTER` | — | ✅ Control Tower infra capabilities (empty body, own de-provision `DELETE`) | ❌ |

The 1.22 REST provisioning enum is `BWCE, BW5CE, FLOGO, TIBCOHUB, EMS, AS, HAWKCONSOLE, BWADAPTER`.
Procedures, payloads and per-capability pitfalls (EMS needs activation first, AS needs an
In-Product licence file, EMSMCP needs EMS ≥ 1.21, …) are in the `tibco-provision` skill.

- **Tool rename (1.19):** `manageCapability*` replaced `provisionCapability*` — one tool provisions
  (omit `capability-instance-id`) and updates (pass it). `manageCapabilityInstance` does upgrade **or
  refresh** (`PUT …/capabilities/{id}/refresh`; DP-wide `…/capabilities/refresh-all`).
- **Order of operations:** register DP → resource instances (storage class, ingress controller; EMS
  also needs activation) → capability.
- **Compatibility:** from 1.18 on, capability X.Y needs DP infra ≥ X.Y and CP ≥ X.Y. Upgrade
  **CP → DP infra → capability** (the `tibco-upgrade` order; out of order the CP answers
  `CP-10500`). EMS upgrades span at most n-2.

## Platform-wide gotchas
**Parameter shapes**
- CP list tools — `listResourceInstances`, `listCapabilityInstances` — take **array** params:
  `{"dataPlaneId":["<data-plane-id>"]}` or `{"dataPlaneName":["<data-plane-name>"]}`; a bare string
  errors. The `resourceType` filter is an array too. Valid ids come from `tp_mcp cp listResources '{}'`;
  the ones that matter: `STORAGE_CLASS`, `INGRESS_CONTROLLER`, `NAMESPACE`, `GATEWAYAPI`, `DB_CONFIG`,
  `ACTIVATION_SERVER` (the spellings `STORAGE` / `INGRESS` are wrong).
- Flogo/BW MCP tools nest their DP selector one level down, in `baseInput` —
  `{"baseInput":{"dataPlaneId":"<data-plane-id>"}}` (a *string* here, unlike the CP tools' arrays;
  Flogo also accepts `dataPlaneName`). A flat `{"dataPlaneId":…}` errors with
  `unexpected additional properties`. Run `tp_mcp <server> --schema <tool>` before guessing.
- Ingress is `manageIngressController` (no `createIngressController`); storage is `createStorageClass`.
- 1.21 renamed `linkResourceInstancesToDataPlane` → `linkUnlinkResourceInstancesToDataPlane` (same
  input schema).

**Errors**
- Error envelope (1.19+): `errorCode` / `errorMsg` / `contextAttributes`, with documented codes
  `ATMOSPHERE-11001` (bad request), `-11002` (internal), `-11006` (forbidden), `PLATFORM-PE-001`
  (pengine validation). Older `CP-2xxxx` codes may arrive in the new shape.
- `403 CP-20101` / `CP-20100` = missing per-DP role (see *Auth facts*).

**Reading state correctly**
- A capability-less k8s DP still runs **9 base infra deployments** in its namespace: `tp-tibtunnel`,
  `tp-dp-monitor-agent`, `provisioner-agent`, `cpdpproxy`, `tp-cp-proxy`, `o11y-service`,
  `otel-userapp`, `otel-userapp-metrics`, `jaeger-allinone`. That set is the baseline — anything beyond
  it is a capability or an app.
- A DP's `registered-region` is the *CP record region*, **not** the cluster's region. Don't infer the
  cluster region from `listDataplanes`.
- **CP-side capability state** (the URL the CP UI links to + the rendered helm values the CP ships to
  the DP agent): use the *subscription*-scoped `GET /cp/api/v1/capabilities/instances?capabilityId=<ID>`
  (`tp_api GET …`). It returns `tibcoHubBaseAppUrl` and `concreteRecipe` per instance; the DP-scoped
  `…/data-planes/{dataPlaneId}/capabilities/instances/{id}` and MCP `listCapabilityInstances` return
  neither. Comparing instances here is the fastest way to tell a **data** problem from a **CP
  code-path** problem: `concreteRecipe` values are CP-generated, so identical inputs with different
  rendered output means the CP wrote it, not the DP.
- App lookup: use v2 `/cp/api/v2/data-planes/{dataPlaneId}/capabilities/{capabilityInstanceId}/apps/{appId}[/status]`;
  v1 `/cp/api/v1/apps/{appId}` is deprecated.
- **The DP observability stack has no infra metrics.** `tp_mcp o11y query_metrics` accepts raw
  `custom_promql`, but `kube_*`, `container_*` and `node_*` return `result: []` — it carries app /
  capability metrics only. It is **not** a substitute for `kubectl` for scheduling, PVC or node
  capacity questions.
- The `password` field in `container-registry` is already redacted by the API.

**Kubernetes**
- **Wrong-cluster trap:** if the kubeconfig isn't what you think (unset, missing file, local default
  context), `kubectl` silently talks to another cluster and returns *plausible but wrong* data. Run
  `tp_kube_check` and confirm the context before trusting any cluster numbers or changing anything.
- When handing a command to the user, give **one command per line** with any env prefix directly on
  the `kubectl`/`helm` call — never a compound `A && VAR=… kubectl …` one-liner: a wrapped paste can
  split at the `&&` and run `kubectl` against the wrong cluster.
- **Scheduling:** `Pending` pods are often caused by *requests* (reservations), not real load — a
  cluster can be fully reserved while barely used. Check `kubectl describe nodes` → *Allocated
  resources*, and for a pod on a zonal block-storage PV (e.g. `gp2`/`ebs-gp3`) only free capacity
  **in the volume's zone** counts. Never judge schedulability from cluster totals.
- **Ingress:** the CP 1.22 docs say TIBCO **no longer officially supports or recommends the NGINX
  Ingress Controller** (removed from TIBCO Operated CP); prefer Traefik, HAProxy or Gateway API for
  new data planes. EMS lists Traefik, NGINX, HAProxy and Traefik Gateway API as supported. Each DP also has
  an internal `tibco-dp-<data-plane-id>` (haproxy) ingress class — CP infra, not for capabilities.

**Payload changes to remember (1.21)**
- `resourceBWAgentSchema` keeps only `name` / `description` / `url`; the Hawk domain `transport` enum
  is lowercase (`ems`, `rv`).

## Docs vs. your Control Plane
The `tibco-platform-docs` skill covers the CP **1.22.0** documentation. The user's Control Plane may
be older or newer — check its version (CP UI footer, or the versions offered by
`getCapabilitiesMetadata`) and say so when a documented feature is newer than their CP. 1.22 also
documents new product areas: TESSA™ (TIBCO Enterprise Smart System Agent), MCP Hub (preview: MCP
Gateways on data planes) and a Control Plane MCP Server (tech preview).

## Safety
- This skill never changes anything. Other skills are read-only first and confirm with the user
  before any mutating action, showing the target CP (`$PLATFORM_BASE_URL` host), data plane and
  kubectl context.
- Never print `PLATFORM_TOKEN`, registry passwords, licence contents, or helm commands that embed
  credentials (the helm commands the CP returns embed the registry password).
- Ask, don't guess, names, sizes, versions or namespaces — offer the values discovered via MCP.
- Cite the docs for product claims via the `tibco-platform-docs` skill.
