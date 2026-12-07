---
name: tibco-provision
description: Interactively provision the TIBCO Platform — register a new Kubernetes data plane and/or provision capabilities (Flogo, BW6 (capability BWCE), BW5 (capability BW5CE), TIBCO Developer Hub, EMS, ActiveSpaces) into an existing data plane, including the storage-class and ingress-controller resource instances they need. Use when the user wants to create/register a data plane, install/add/provision a capability, set up Flogo/BW6/BW5/Developer Hub/EMS, or build out a platform environment. Asks the user what to provision and whether they have Kubernetes access, and confirms before every change.
---

# TIBCO Platform Provisioning

Interactive, **state-changing** skill. Always confirm the plan with the user before provisioning.

> 📖 **Docs reference** — for the "why"/options behind these steps, consult the [[tibco-platform-docs]]
> skill: *Registering a Data Plane*, *Setting up Kubernetes Infrastructure*, *Requirements and
> Prerequisites*, *Managing Capabilities → Provisioning a Capability*, and the per-capability
> chapters (BW6 — the chapters titled *BW6: …* —, *Flogo*, *EMS*, *Developer Hub*). Match the topic
> in that skill's chapter index.

## Mechanism (hybrid)
- **Connection setup** (API token, `tibcop` profile, kubeconfig) lives in the `tibco-platform-connect`
  skill. The capability matrix and platform-wide gotchas live in the `tibco-platform-overview` skill.
- **Capabilities & resource instances:** use the `ControlPlaneMcp` tools. If your agent has the MCP
  server connected natively, call the tool of the same name with the same JSON arguments (e.g. Claude
  Code exposes it as `mcp__ControlPlaneMcp__manageCapabilityFlogo`). Otherwise use
  `tp_mcp cp <tool> '<json-args>'`. Both use the platform API token (`PLATFORM_TOKEN`) — no `tibcop`
  login needed.
- **Capabilities without an MCP tool** (EMS, AS): REST via `tp_api` (same token) or the `tibcop` CLI —
  see Step 4.
- **Registering a NEW k8s data plane:** must use the `tibcop` CLI (it generates a `helm` install
  script that runs against the cluster) → needs CLI login **and** Kubernetes access.
- **Parameter shapes:** CP list tools take **arrays** — `{"dataPlaneName":["<data-plane-name>"]}`,
  `{"resourceType":["STORAGE_CLASS"]}`; a bare string errors. Flogo/BW MCP tools (used for apps once a
  capability is up) nest the selector instead: `{"baseInput":{"dataPlaneId":"<data-plane-id>"}}`.
  When unsure, inspect the schema: `tp_mcp <server> --schema <tool>`.
- **`tibcop --debug`:** pass `--debug` only to `tibcop` commands that change state
  (`provision-capability`, `delete-capability-instance`, `unregister-dataplane`, or re-running a failed
  `create-build`). Without it `tibcop` shows only a generic error; the debug output is what reveals the
  real CP response (e.g. a `504` from the CP gateway during EMS provisioning). Never pass it to
  status/read calls (`validate`, `list-*`), and especially not inside polling loops.

## Step 0 — Ask the user what to provision
Ask the user. Gather:
1. **Target**: register a *new data plane*, or provision *capabilities into an existing data plane*, or both.
2. If existing: **which data plane** (run `tp_mcp cp listDataplanes '{}'`, or the
   `tibco-platform-overview` skill, to offer choices).
3. **Which capabilities**: Flogo (`FLOGO`), BW6 Containers (`BWCE`), BW5 Containers (`BW5CE`),
   TIBCO Developer Hub (`TIBCOHUB`), EMS (`EMS`), ActiveSpaces (`AS`).
4. **Kubernetes access?** — required for *new data plane registration*, for the Developer Hub secret
   step, and for the cluster checks below (storage/ingress discovery, EMS activation check). If the
   user does NOT have kube access, you can still provision Flogo/BW6/BW5 capabilities (the data-plane
   agent deploys them), but you cannot register a new data plane.
5. Naming/inputs: FQDN base domain (`<your-dp-domain>`), storage class name(s) (e.g. `gp2`,
   `ebs-gp3`, `efs-sc`), ingress class/controller (e.g. `traefik`, `nginx`), path prefixes. Offer the
   values discovered on the cluster in Step 3 as defaults.

## Step 1 — Preflight
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads config; defines tp_mcp, tp_api, tp_cli_check, tp_kube_check
tp_status                                                          # what is configured (never prints the token)
```
`<skills-dir>` is the folder that contains this skill's folder (e.g. `.agents/skills`,
`.claude/skills`, `.github/skills`). If preflight warns that `PLATFORM_BASE_URL` / `PLATFORM_TOKEN`
are not set, or calls return `401 … Invalid or expired access-token`, the token is missing or expired
(not a broken server) — see the `tibco-platform-connect` skill.
- For **capability** work, the API token is enough.
- For **new data plane** work, also run `tp_cli_check` (defaults to `$TP_CLI_PROFILE`). If it warns
  the login has expired, ask the user to run `tibcop login --profile "$TP_CLI_PROFILE"` in their own
  terminal, then continue. **Note:** `tp_cli_check` can pass yet the very next CLI call fails with
  `Refresh token expired for the profile <profile>` — if so, the user still needs `tibcop login`. The
  generated `register-dp.sh` will be near-empty (just the "Refreshing token..." echo) when this happens.
- **Cluster access for the kubectl/helm steps.** Run `tp_kube_check` and show the user the active
  kubectl context. Preflight points `KUBECONFIG` at `$TP_KUBECONFIG` when that is set; otherwise the
  current kubectl context is used. Make sure it is the **data-plane cluster** before anything that
  changes it — a wrong (e.g. local/default) context returns plausible but wrong data. Managed clusters
  (EKS/AKS/GKE) usually need a cloud CLI login first; how to obtain a kubeconfig is covered by the
  `tibco-platform-connect` skill.
- If your agent runs commands in a sandbox, network access to the cluster (and to the cloud CLI's
  credential cache under your home directory) may be blocked — ask the user to allow the command to run
  outside the sandbox (or run it themselves).

## Step 2 — Register a new k8s data plane (only if requested + kube access)
**Naming:** the DP **display name** may contain `_`/uppercase (e.g. `Sales_Integration`), but the
**namespace** and **service account** must be valid k8s names — lowercase, hyphens, no underscores
(e.g. `sales-integration-ns`, `sales-integration-sa`).

**Confirm first:** show the user the target Control Plane (the `$PLATFORM_BASE_URL` host), the DP
name, namespace, service account and the kubectl context from `tp_kube_check`.

`--onlyPrintScripts` only calls the CP API (registers the DP record + emits the helm script); it does
NOT touch the cluster yet. Useful flags: `--cluster-scoped-permissions`, `--fluent-bit`.
```bash
tibcop refresh-token --profile "$TP_CLI_PROFILE"
tibcop tplatform:register-k8s-dataplane --onlyPrintScripts \
  --name="$DP_NAME" --description="$DESC" --namespace="$NS" \
  --service-account-name="$SA" --cluster-scoped-permissions --fluent-bit \
  --profile "$TP_CLI_PROFILE" > register-dp.sh
```
**Show the script before running, but REDACT secrets** — it embeds the container-registry password
*and* the tibtunnel `accessKey`:
```bash
sed -E 's/(password=)[^ ]*/\1<REDACTED>/g; s/(accessKey=)[^ ]*/\1<REDACTED>/g' register-dp.sh
```
Then run it against the cluster confirmed with `tp_kube_check` (see the sandbox note in Step 1):
```bash
bash register-dp.sh        # creates the namespace + installs dp-configure-namespace & dp-core-infrastructure
```
New data planes install the **latest** infra charts the CP offers — no upgrade needed afterward.

**Readiness comes in two waves — don't declare done on wave 1.** `register-dp.sh` installs only the
*base* infra (namespace + `dp-configure-namespace` + `dp-core-infrastructure` → pods `cpdpproxy`,
`provisioner-agent`, `tp-tibtunnel`). Those go Ready in ~1 min, **but the DP is still `red`** at that
point. Once the tibtunnel connects (`tibtunnel-connected:true`), the **CP auto-pushes a second wave**
of infra into the same namespace — the o11y/monitoring stack: `o11y-service`, `otel-*` collectors,
`jaeger-allinone`, `tp-dp-monitor-agent`, `tp-cp-proxy`. The DP **stays red (with tunnel already
connected) for ~1–3 min** while those images pull, then flips **green**. `tp-dp-monitor-agent`
restarting once or twice before settling is normal.

Therefore: **`kubectl wait` on the namespace right after `register-dp.sh` is NOT sufficient** — it
only sees wave 1 and passes while the DP is still red. The authoritative readiness signal is the **CP
status going green**, which accounts for wave 2. Poll it:
```bash
for i in $(seq 1 12); do
  s=$(tp_mcp cp listDataplanes '{"dataPlaneName":["'"$DP_NAME"'"]}' \
      | python3 -c "import sys,json;d=json.load(sys.stdin)['response'][0];print(d['status'],d['tibtunnel-connected'])")
  echo "poll $i: $s"; [ "$s" = "green True" ] && break; sleep 20
done
```
> If your agent limits how long a command may run, run the loop in the background if your agent
> supports that and read its output, otherwise do single `tp_mcp` checks after a wait (or ask the user
> to run the loop in their own terminal). Optional cross-checks: `tibcop tplatform:validate
> --type=dataplane -n "$DP_NAME" -s green` (also `exists` / `tunnel_ok`), and `kubectl get pods -n
> "$NS"` to watch wave 2.

**After the DP is green, delete `register-dp.sh`** (it holds the tibtunnel access key).

## Step 3 — Create resource instances (prereq for capabilities)
Each capability needs a **storage class** and an **ingress controller** resource instance. Get the
data plane id first: `tp_mcp cp listDataplanes '{"dataPlaneName":["<data-plane-name>"]}'` →
`data-plane-id`. Also **check for existing instances first** (a re-run, or an auto-created namespace
RI) to avoid duplicates: `tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"]}'`.

**Discover valid cluster values before choosing** (example values such as `gp2`/`nginx` may not
exist on the target cluster). With cluster access (see Step 1):
```bash
kubectl get storageclass        # e.g. ebs-gp3 / efs-sc / gp2
kubectl get ingressclass         # e.g. traefik / nginx / alb
kubectl get ingress -A -o custom-columns='NS:.metadata.namespace,HOSTS:.spec.rules[*].host'  # find the real DNS domain
```
The simplest correct choice is to **mirror an existing healthy data plane on the same cluster**
(several DPs can share one cluster, separated by namespace — check its PVCs
`kubectl get pvc -n <namespace> -o custom-columns='NAME:.metadata.name,SC:.spec.storageClassName'`
and its ingress hosts).

> **Choosing values — a layout that works** (when there is no sibling DP to mirror):
> - **Integration storage:** one RWX/shared class (e.g. `efs-sc` on EKS) — Flogo, BW6 and BW5 share
>   **ONE** storage RI.
> - **Developer Hub DB storage:** an RWO block class (e.g. `gp2` / `ebs-gp3`).
> - **Ingress class:** the **same** class for *every* capability, incl. Developer Hub (see the
>   ingress-class warning below).
> - **FQDNs:** one per capability, e.g. `<dp-prefix>-<cap>.<your-dp-domain>`. With external-dns, any
>   host under the zone is published automatically from the ingress controller's load balancer. Don't
>   reuse a sibling DP's FQDNs — give each DP its own prefix.
> - Each DP also gets an internal `tibco-dp-<data-plane-id>` (haproxy) ingress class — that is CP
>   infra, not for capabilities.
>
> ⚠️ CP 1.22 docs: TIBCO **no longer officially supports or recommends NGINX Ingress Controller**
> (removed from TIBCO Operated CP). If an existing cluster's DNS/load-balancer routing is built on
> `nginx`, mirroring it keeps capabilities reachable — but tell the user it is deprecated. For a
> **new** cluster, prefer `traefik` (or HAProxy / Gateway API) and tell the user why.

Prefer MCP. **Tool names matter:** storage is `createStorageClass`; ingress is `manageIngressController`
(NOT `createIngressController` — that tool does not exist; omit `resource-instance-id` to create):
```bash
# storage class
tp_mcp cp createStorageClass '{"data-plane-id":"<data-plane-id>","name":"<RIName>","description":"Storage","storage-class-name":"<storage-class-name>"}'
# ingress controller (one per capability, each with its own fqdn)
tp_mcp cp manageIngressController '{"data-plane-id":"<data-plane-id>","name":"<RIName>","description":"Ingress","ingress-controller":"<traefik|nginx>","ingress-class-name":"<traefik|nginx>","fqdn":"<host>.<your-dp-domain>"}'
```
Both return `{"response":{"resource_instance_id":"<id>"}}` — capture that id directly. List back if needed:
```bash
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["STORAGE_CLASS"]}'
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["INGRESS_CONTROLLER"]}'
```
Storage strategy that works on EKS: **`efs-sc`** (RWX, shared) for the Flogo/BW6/BW5 **integration
storage** (they share ONE storage RI), **`gp2`** for the Developer Hub DB. CLI fallback:
`tibcop tplatform:create-storage-resource-instance` /
`tibcop tplatform:create-ingress-resource-instance`.

> ⚠️ **Zonal block storage (`gp2`/`ebs-gp3`, Azure Disk, GCE PD) — check free CPU in the *target
> zone*, not cluster totals.** Such a PV is pinned (node-affinity) to one availability zone; a
> StatefulSet pod using it (Developer Hub **postgres**, EMS) can stay `Pending` forever if that zone's
> nodes are CPU-full, **even when the cluster has ample free CPU in another zone** — the zonal volume
> can't move. Without a cluster autoscaler this can strand the Hub indefinitely. Before provisioning a
> capability with zonal RWO storage, verify the volume's zone has headroom:
> `kubectl describe nodes -l topology.kubernetes.io/zone=<zone> | grep -A2 "Allocated resources"`
> (>200m free). Where the chart allows, prefer a regional class (e.g. `efs-sc`, no zone pin) to avoid
> the deadlock.

> ⚠️ **Ingress class must match where the FQDN's DNS actually routes.** Give the Developer Hub the
> **same ingress class as the working integration capabilities** — do **not** default the Hub to a
> different class. Clusters running **external-dns** publish each host's A record from that ingress's
> `status.loadBalancer`; if the DP's DNS only resolves capability FQDNs to one controller's load
> balancer (say `nginx`), a Hub provisioned on another class (`traefik`) is served by the wrong
> controller (which has no rule for it) → a **404 from that controller**. Verify before choosing:
> ```bash
> dig +short <hub-fqdn>                         # the IP(s) the browser will hit
> kubectl get ingress -n <namespace> -o wide    # which load balancer each class's ingresses use
> dig +short <that-class's-LB-hostname>         # match the hub-fqdn IPs to a class's LB
> ```
> Pick the class whose load balancer the FQDN resolves to (mirror a working sibling capability). To
> diagnose an existing 404, use the `tibco-root-cause-analysis` skill.

> ⚠️ **FQDN must be exactly ONE DNS label under the wildcard cert's base domain**, or the browser
> shows **"insecure"**. Clusters commonly terminate TLS with a wildcard cert like
> `*.<your-dp-domain>`, which matches **one** label only. So `devhub-x.<your-dp-domain>` ✓ is covered,
> but `devhub-x.dev-hub.<your-dp-domain>` ✗ (extra `.dev-hub.` label) is **not** — TLS name mismatch.
> Check the cert's base domain and pick a single-label host:
> ```bash
> echo | openssl s_client -connect <any-existing-host>:443 -servername <any-existing-host> 2>/dev/null \
>   | openssl x509 -noout -ext subjectAltName        # e.g. *.<your-dp-domain>
> ```
> Mirror a working sibling's FQDN shape.

> ⚠️ **`PUT …/capabilities/<capability-instance-id>/update` silently rewrites fields you did not
> touch.** Re-pointing a capability's ingress RI via `/update` makes the CP re-render the whole
> recipe, and its update path writes `baseUrl` with a **doubled slash** — `https://<fqdn>//tibco/hub`
> (the initial *provision* path does not). The CP stores that string as `tibcoHubBaseAppUrl` and the
> **CP's Developer Hub menu opens it verbatim → blank page**, even though the app itself is fine.
> Observed behaviour: reproducible on every attempt, and `/update` **cannot** fix it since it is the
> cause; only delete + re-provision clears it. So **after every `/update`, verify before declaring
> done**:
> ```bash
> # CP-side: the URL the CP UI will actually open
> tp_api GET "/cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB" | grep -o 'https://[^"]*'
> # DP-side: diff the re-rendered values against the clean initial install
> diff <(helm get values <release> -n <namespace> --revision 1) <(helm get values <release> -n <namespace>)
> ```
> A `//` after the host = hit. Don't dismiss it as cosmetic — it surfaces later as a user-facing
> outage (blank page from the CP's Developer Hub link).

## Step 4 — Provision capabilities
**Confirm first:** echo the CP host, data plane, capability, resource-instance ids and FQDN back to
the user. Inspect the exact schema any time with: `tp_mcp cp --schema manageCapabilityFlogo`.

> **Renamed in CP 1.19:** the tools are `manageCapability{Flogo,BWCE,BW5CE,TIBCOHUB}` —
> **`provisionCapability*` no longer exists**. One tool both provisions and updates: omit
> `capability-instance-id` to create a new instance, pass it to update an existing one. There is also
> `manageCapabilityInstance` for upgrade/refresh.

**Flogo / BW6 / BW5** (same shape; `path-prefix` like `/tibco/flogo/<version>`):
```bash
tp_mcp cp manageCapabilityFlogo '{
  "data-plane-id":"<data-plane-id>",
  "provision-schema":{
    "storage-class-resource-instance-id":"<storage-RI-id>",
    "ingress-controller-resource-instance-id":"<ingress-RI-id>",
    "path-prefix":"/tibco/flogo/<version>",
    "fluentbit-sidecar-enabled":true
  }
}'
```
(Use `manageCapabilityBWCE` (BW6) / `manageCapabilityBW5CE` (BW5) likewise. To **update** an existing
instance, add `"capability-instance-id":"<capability-instance-id>"` and drop
`storage-class-resource-instance-id` — the schema says it is required for provisioning and "must not
be provided for update".)

Each `manageCapability*` returns `{"response":{"capabilityInstanceId":"<id>","releasesStatus":[…]}}`
with the deployed helm releases — capture the `capabilityInstanceId`. New capabilities come up on the
data plane's current version (e.g. 1.22.0); no upgrade step is needed.

**Capabilities with no MCP tool (CP 1.22).** The 1.22 provisioning `capabilityId` enum is
`BWCE, BW5CE, FLOGO, TIBCOHUB, EMS, AS, HAWKCONSOLE, BWADAPTER`, but only the first four have a
`manageCapability*` tool. Provision **EMS** with `tibcop` (see *EMS via the CLI* below) or REST.
Provision **AS** (ActiveSpaces) over **REST only**, because `tibcop` 1.21 `-c` has no `AS`. `tp_api`
uses the same bearer token:
```bash
tp_api POST "/cp/api/v1/data-planes/<data-plane-id>/capabilities/AS" '{
  "capability-version":"<version>",
  "provision-schema":{
    "msg-data-resource-instance-id":"<storage-RI-id>","log-data-resource-instance-id":"<storage-RI-id>",
    "as":{"msgData":{"storageName":"<block-storage-class>","storageType":"storageClass"},
          "logData":{"storageName":"<block-storage-class>","storageType":"storageClass"},
          "numCopysets":1,"numProxies":2}}}'
```
(Not yet verified end-to-end — check the body against the spec before running. AS needs an
**In-Product license file** on the DP, and its backing storage can't change after install. Remove it
with `tp_api DELETE "/cp/api/v1/data-planes/<data-plane-id>/capabilities/instances/<capability-instance-id>"`.)
Body shapes: `asCapabilityProvisionSchema` / `emsCapabilityProvisionSchema` in
`control-plane-api-122.json` of the Platform API specs
(https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122).
`HAWKCONSOLE`/`BWADAPTER` are Control Tower infra capabilities. **`EMSMCP` (EMS MCP Server) and
`INFRAMCPSERVER` (Platform Infra MCP Server)** are in the capability catalog and on the UI's
*Provision a capability* page, but they are in **no** REST enum, `tibcop` option or MCP tool. Treat
them as **UI-only** (Data Plane → Provision a capability). EMSMCP needs EMS ≥ 1.21. INFRAMCPSERVER is
namespace-scoped read-only by default; cluster scope needs `--set rbac.infraMcpClusterScoped=true` on
the DP's `dp-configure-namespace` helm command. All provision/update/upgrade bodies also accept an
optional `provisioner-recipe` object (1.19+), forwarded unchanged to the concrete-recipe API.

**EMS prerequisite: activation.** EMS needs activation on the data plane *before* provisioning:
an **Activation Server URL** (DP-level or global) **or** a **DP license file**. On CP 1.22 a DP
without either fails *hard* (observed behaviour):
1. The `msg-ems-tp` pre-install hook `<ems-name>-preinstall-1` exits 1 with *"EMS Requires
   Dataplane Activation to be configured"* (`backoffLimit: 0`).
2. Helm fails, and the CP uninstalls the EMS **and** msg-gateway releases, leaving no capability
   instance.
3. The CLI only shows `504 Gateway Time-out` + tibcop's `TypeError: first argument must be a
   string…` (or, when the hook fails fast, `CP-20000 … Failed to provision chart(s): [ <ems-name>-<id>]`
   — same cause).

Earlier releases came up with the EMS server stuck red instead. **Check activation first:**
- CP side: `tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["ACTIVATION_SERVER"]}'`
  for the DP, and without the DP filter (`'{"resourceType":["ACTIVATION_SERVER"]}'`) to also see
  subscription-scoped (global) ones.
- Cluster side: activation by license file is present when
  `kubectl get secret cp-license-file-secret -n <namespace>` exists.

If none exists, create an activation server with the MCP tool `createActivationServer` (`name`,
`url`, optional `data-plane-id`; omit it for subscription scope), or with REST
`tp_api POST "/cp/api/v1/data-planes/<data-plane-id>/resources/instances/ACTIVATION_SERVER" '<body>'`
(`activationServerSchema`; `/cp/api/v1/resources/instances/ACTIVATION_SERVER` for subscription
scope). The `/license` endpoints upload license *files*; they are not the activation URL — but a DP
license file is the other way to activate EMS (the `msg-ems-tp` chart takes
`global.cp.resources.activationServer.url` **or** mounts the DP's `cp-license-file-secret`). A freshly
registered DP typically has **no** activation until a URL or license file is added. License files
have no `tibcop` command: use the CP UI (*Data Plane → Activation*) or
`PUT /cp/api/v1/data-planes/<data-plane-id>/license`. The CP deploys an uploaded DP license file as
helm release `tp-dp-license-file-<data-plane-id>` (chart `tp-dp-license-file`, owned by the
provisioner-agent), which creates `cp-license-file-secret` in the DP namespace independently of any
capability — so the secret is the check for "license uploaded".

**If no activation is configured, do not provision EMS** (it would fail and roll back). Tell the
user and ask how to proceed: add an activation server (above), upload a DP license file (CP UI), or
skip EMS. Re-check after they say it is done. In a non-interactive run, stop with an error instead.
If kubectl can't reach the DP namespace, the license-file status is *unknown* — say so and rely on
the CP-side check.
See [[tibco-platform-docs]] *EMS: Provisioning the TIBCO Enterprise Message Service
Capability*.

**EMS via the CLI** (`tibcop` ≥ 1.21 supports `--capability EMS`):
```bash
tibcop tplatform:create-activation-server-resource-instance --dataplane-name "$DP" --name "$ACT_NAME" --url "$ACTIVATION_URL" --scope DATAPLANE --profile "$TP_CLI_PROFILE"
#   …or link an existing global one: tibcop tplatform:link-resource-instance-to-dataplane --dataplane-name "$DP" --resource-type ACTIVATION_SERVER --resource-instance-id "$ACT_ID" --profile "$TP_CLI_PROFILE"
tibcop tplatform:provision-capability --dataplane-name "$DP" --capability EMS \
  --msg-data-resource-instance-id "$MSG_RI" --log-data-resource-instance-id "$LOG_RI" \
  --ems-name "$EMS_NAME" --ems-use dev --ems-sizing small \
  --ems-msg-storage-name ebs-gp3 --ems-msg-storage-type storageClass \
  --ems-log-storage-name ebs-gp3 --ems-log-storage-type storageClass --profile "$TP_CLI_PROFILE"
```
- **Always pass the storage types.** In the chart an empty `storageType` falls back to `emptyDir`
  (non-persistent) for message data and `useMsgData` for logs. Valid values: `storageClass` (a PVC per
  pod, block storage like `ebs-gp3`/`gp2`) or `sharedStorageClass` (one shared PVC — RWX only, e.g.
  `efs-sc`; an EBS class here leaves the pods Pending). The storage can't be changed after install.
- `--ems-name` must be a DNS label (it builds k8s names and the `EMS_TCP_URL`). The CP instance is
  named **`<ems-name>-<ems-use>`** (e.g. `orders-ems-dev`) and its `capability` is `EMS`, so look it
  up by `capability == "EMS"`, not by `name == "EMS"` (as works for Flogo/BW).
  ⚠️ On 1.22 the CP **drops `--ems-use`**: the request carried `use: dev`, but the rendered values
  had `ems.use: ""`. The 1.22 `emsCapabilityProvisionSchema` only declares `ems.name`/`ems.sizing`.
  A CLI-provisioned instance may therefore be plain `<ems-name>`; match both names.
- **The provision POST is synchronous** (msg-gateway install ≈30 s, then the EMS chart), so the
  CP front gateway can return **504** while the DP is still installing. After a 504, read back
  with `list-capability-instances`. If nothing appears, check the DP namespace events and the
  provisioner-agent log (`kubectl logs deploy/provisioner-agent -c provisioner-agent -n <namespace> | grep -i ems`)
  for the real helm error.
- `--ems-use prod` was rejected by the 1.21 CP (PCP-24555). The 1.22 release notes list it as closed.
- `tibcop tplatform:delete-capability-instance --id EMS` deletes by capability *type* (one EMS per DP
  assumed); the chart's post-delete hook removes the EMS PVCs.

**TIBCO Developer Hub** uses the **same ingress class as the integration capabilities** (see the
ingress-class warning in Step 3; do not default it to a different class). It needs a Kubernetes
secret named `tibco-hub-secrets` in the namespace first (requires kube access). A secret holding only
`GITHUB_TOKEN` is a placeholder — a real working Hub typically uses more keys (`AUTH_GITHUB_CLIENT_ID`,
`AUTH_GITHUB_CLIENT_SECRET`, `GITHUB_TOKEN`, `JENKINS_TOKEN`, …, whatever its configuration
references). **Best path: copy the known-good secret from an existing Developer Hub namespace on the
same cluster** (never print the values):
```bash
kubectl get secret tibco-hub-secrets -n <existing-devhub-namespace> -o json \
  | python3 -c "import sys,json;s=json.load(sys.stdin);s['metadata']={'name':'tibco-hub-secrets','namespace':'<namespace>'};print(json.dumps(s))" \
  | kubectl apply -n <namespace> -f -
```
If there is no existing Hub to copy from, have the user put the real values in a local file that is
kept out of version control (e.g. a gitignored `tibco-hub-secrets.env` with `KEY=value` lines) and
create the secret from it without echoing the values:
```bash
kubectl create secret generic tibco-hub-secrets -n <namespace> --from-env-file=<path-to-gitignored-env-file>
```
Then provision:
```bash
tp_mcp cp manageCapabilityTIBCOHUB '{
  "data-plane-id":"<data-plane-id>",
  "provision-schema":{
    "ingress-controller-resource-instance-id":"<ingress-RI-id>",
    "storage-class-resource-instance-id":"<storage-RI-id>",
    "configuration":{"developer-hub-name":"<devhub-instance-name>"},
    "advanced":{"kubernetes-secret-object":"tibco-hub-secrets"}
  }
}'
```
CLI fallback for any capability: `tibcop tplatform:provision-capability --dataplane-name <data-plane-name>
--capability <FLOGO|BWCE|BW5CE|TIBCOHUB|EMS> --storage-resource-instance-id ... --ingress-resource-instance-id ...`
(check `tibcop tplatform:provision-capability --help` for the exact flags of your `tibcop` version;
EMS takes msg/log storage RIs instead — see above).

## Step 5 — Wait & confirm
Wait for the workloads, then confirm status via MCP (simplest, no CLI needed):
```bash
kubectl wait --for=condition=Ready pods --all -n "<namespace>" --timeout=240s       # Hub+postgresql take longest
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'          # check version + status:green per capability
```
(CLI alternative: `tibcop tplatform:validate --type capability --dataplane-id="$DPID" --id "$CAPID" --state green --profile "$TP_CLI_PROFILE"`.)
Report endpoints: Developer Hub at `https://<fqdn>/tibco/hub/`; Flogo docs at
`https://<fqdn><path-prefix>/public/dp/docs`. Note `dp-bwce-mon:absent` on a BW6 (`BWCE`) instance is
normal (optional sub-service).

**Verify the endpoint over real DNS, not just CP status.** CP `green` only means the pods/services are
healthy — it does **not** prove the ingress/DNS/TLS path works. Curl the public URL through real DNS
**without `-k`** so a cert problem surfaces:
```bash
curl -sS -o /dev/null -w "http=%{http_code} ssl_verify=%{ssl_verify_result}\n" "https://<fqdn>/tibco/hub/"
# want: http=200 ssl_verify=0
```
- `http=404` (from nginx/traefik) → ingress-class ↔ DNS mismatch (Step 3 ingress-class warning).
- `ssl_verify=1` / `curl (60)` name mismatch → FQDN nested too deep for the wildcard cert (Step 3 FQDN
  warning). Note `-k` would hide this — don't use it here.
- For anything else, hand over to the `tibco-root-cause-analysis` skill.

## Guardrails
- **Read-only first; confirm before every state-changing call.** Echo the target CP host, data plane,
  kubectl context and the resolved names/ids/FQDNs back to the user first.
- Never print the token. **Never print secrets** — redact `register-dp.sh` before showing it (registry
  password, tibtunnel access key), never show helm commands that embed credentials, copy the Hub
  secret without echoing values, and delete `register-dp.sh` once the DP is up.
- **Check for an existing DP/instances before creating** (`listDataplanes`, `listResourceInstances`,
  `listCapabilityInstances`). Re-running registration is idempotent (`helm upgrade --install`), but
  don't create duplicate resource instances. A DP whose infra pods are much older than your `helm`
  run means it was registered earlier — reconcile, don't assume fresh.
- The upgrade flow is a separate skill — see `tibco-upgrade` for bumping versions after install.
- This skill is install-focused. For removals use the `tibco-teardown` skill, which confirms every
  destructive step. Its capability-deletion step (`deleteCapabilityInstanceInsideDataPlane`) also
  covers removing a single capability without unregistering the data plane.
- If kube access is missing, proceed only with capability provisioning into existing data planes and
  tell the user new-data-plane registration and the Developer Hub secret step are skipped.
