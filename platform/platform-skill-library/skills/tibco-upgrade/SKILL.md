---
name: tibco-upgrade
description: Upgrade TIBCO Platform data-plane infrastructure and/or capability instances (Flogo, BW6 (capability BWCE), BW5 (capability BW5CE), TIBCO Developer Hub, EMS) to a newer version (e.g. 1.18 → 1.19). Use when the user wants to upgrade/bump a capability or a data plane to a newer release. Enforces the platform's "infra first, then capability" order, runs the required helm upgrade commands on the cluster, and verifies. Asks before every state-changing step and needs Kubernetes access for the infra helm step.
---

# TIBCO Platform Upgrade

Interactive, **state-changing** skill. Upgrades a data plane's shared infrastructure and its
capability instances to a newer platform version. Always confirm the plan before each write.

> 📖 **Docs reference** — background and exact chart names in the [[tibco-platform-docs]] skill:
> *Upgrades* (covers `upgrading-tibco-control-plane`, `upgrading-capability-charts`, and the
> per-capability `upgrading-*-chart` pages). Match the topic in that skill's chapter index.

## Why this is multi-stage (read first)
The platform enforces **infra-first ordering**. The Control Plane itself must already be on the
target version; a capability (e.g. Developer Hub) can then only be upgraded once the data plane's
shared infra is on the target version. The full flow is:

0. **Control Plane** on the target version (done by whoever operates the CP — SaaS CPs are upgraded
   by TIBCO; for a self-hosted CP see *Upgrades → upgrading-tibco-control-plane* in
   [[tibco-platform-docs]]). This skill does not upgrade the CP.
1. **Infra helm upgrade on the cluster** — `dp-configure-namespace` + `dp-core-infrastructure`
   charts. Requires Kubernetes access. The CP hands you the exact `helm` commands.
2. **Register the infra upgrade** — `PUT …/upgrade` then bumps the infra capabilities
   (CPPROXY, INTEGRATIONCORE, MONITORINGAGENT, O11Y) on the CP side.
3. **Upgrade each capability instance** — `PUT …/capabilities/{id}/upgrade` (no more helm needed).

If you call step 2 before step 1, the API returns `CP-10500` ("infrastructure upgrade is pending").

## Mechanism
Connection setup (base URL, token, CLI profile, kubeconfig) is handled by the
`tibco-platform-connect` skill — see it if anything below is not configured.

The data-plane upgrade endpoints are **REST only** — there are no MCP tools for
`PUT /cp/api/v1/data-planes/{dpId}/upgrade` or `GET /cp/api/v1/data-planes/{dpId}/commands/upgrade`.
Call them with `tp_api` (from `tibco-platform-connect`; it sends `$PLATFORM_TOKEN` to
`$PLATFORM_BASE_URL`, so no `tibcop` login is needed). The capability upgrade
`PUT /cp/api/v1/data-planes/{dpId}/capabilities/{capabilityInstanceId}/upgrade` is REST as well; on CPs
whose ControlPlaneMcp exposes `manageCapabilityInstance` you may use that instead (see below).
Use `tp_mcp cp …` for the read-side checks (`listDataplanes`, `listCapabilityInstances`,
`getCapabilitiesMetadata`). If your agent has the MCP server connected natively, call the tool of the
same name with the same JSON arguments (e.g. Claude Code exposes it as
`mcp__ControlPlaneMcp__listDataplanes`); otherwise use `tp_mcp`.

Reference spec: `control-plane-api-122.json` in
https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122
(the three upgrade endpoints are marked `x-since: 1.17.0` there; `commands/{operation}` accepts
`delete`, `upgrade`, `upgradeSecondaryNamespace`, `refreshSecondaryNamespace`).

**Since CP 1.19:** a fourth operation, `PUT …/data-planes/{dpId}/capabilities/{capabilityInstanceId}/refresh`
— re-applies the capability's recipe at its *current* version (no version bump). It **is** exposed via
MCP as `manageCapabilityInstance` ("upgrade or refresh": pass `capability-version` to upgrade, omit
it to refresh). Use refresh when a capability's rendered config has drifted (helm repo updated,
activation server or license file changed), not to change versions. Provision/update/upgrade bodies
also accept an optional `provisioner-recipe` object, forwarded as-is to the concrete-recipe API.

**CLI alternative** (needs a live `tibcop` profile — check with `tp_cli_check`, see
`tibco-platform-connect`): `tibcop` exposes
`tplatform:upgrade-dataplane` (`-o, --onlyPrintScripts` is meant to print the helm commands without
executing them — a preview of step 1) and `tplatform:upgrade-capability --capability-instance-id <id>
--capability-version <v>` (step 3). The read-only way to fetch the commands from the CLI is
`tibcop tplatform:list-dataplane-commands --name <data-plane-name> --operation upgrade --json --profile "$TP_CLI_PROFILE"`.
Two cautions: the printed upgrade scripts **embed the registry password** (never let them reach the
transcript), and `--onlyPrintScripts` on `unregister-dataplane` is known to perform the real
operation (see the `tibco-teardown` skill) — do not assume the flag is side-effect-free; prefer the
pure-`GET` commands API. REST remains the default path here since it needs no CLI login.

## Step 0 — Ask what to upgrade
Ask the user. Gather:
1. **Which data plane** (`tp_mcp cp listDataplanes '{}'` to offer choices) → its `data-plane-id`.
2. **What**: a specific capability (e.g. Developer Hub), several, or "everything on this data plane".
3. **Target version** (default: the `latest-version-available` reported per capability).
4. **Kubernetes access?** — required for the infra helm step. Without it you can still upgrade a
   *capability* **iff** the infra is already on the target version; otherwise stop and tell the user
   the infra helm step needs a cluster operator.

## Step 1 — Preflight & current state
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads PLATFORM_BASE_URL / PLATFORM_TOKEN / TP_*; defines tp_mcp, tp_api, tp_kube_check
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'   # current versions + status
tp_mcp cp getCapabilitiesMetadata '{}'                                       # which versions exist
```
Confirm the data plane is green / tunnel-connected before upgrading. Echo back the target CP host
(from `$PLATFORM_BASE_URL`), the resolved `data-plane-id`, capability `capability-instance-id`(s), and
current → target versions.

> ⚠️ **An upgrade is a pod-recycle event — check in-zone headroom first for zonal RWO storage.**
> The capability upgrade in Step 4 makes helm **recreate the StatefulSet pod** (Developer Hub
> postgres, EMS). A pod on a zonal block-storage PV (e.g. AWS EBS `gp2`/`gp3`, Azure Disk, GCE PD)
> keeps its CPU reservation only while it is Running; once evicted it must re-win a slot **in its
> volume's availability zone**, and on a packed cluster without an autoscaler it can lose that race
> and stay `Pending` indefinitely — cluster-*total* free CPU tells you nothing. Observed behaviour:
> Developer Hub postgres pods stranded `Pending` after a 1.19 upgrade, and the same zonal deadlock
> recurs on later pod recycles.
> Before upgrading such a capability, check which class its storage RI uses and, if zonal, verify the
> volume's zone has room:
> ```bash
> tp_mcp cp listResourceInstances '{"resourceType":["STORAGE"]}'      # block (EBS/Disk/PD) = zonal; RWX file (e.g. EFS) = regional, safe
> kubectl get pv <pv> -o jsonpath='{.spec.nodeAffinity}'              # the zone the volume is pinned to
> kubectl describe nodes -l topology.kubernetes.io/zone=<zone> | grep -A2 "Allocated resources"   # need >200m free
> ```
> If the zone has no headroom, free a slot **before** starting the upgrade — afterwards the capability
> is already down.

## Step 2 — Infra upgrade on the cluster (needs kube access)
First probe whether infra is already current:
```bash
tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/upgrade" '{}'
```
- If it returns **success** → infra is already current (this call doubles as Step 3); skip to Step 4.
- If it fails with **`CP-10500`** ("infrastructure upgrade is pending") → fetch and run the helm
  commands, then do Step 3.

Set up cluster access. How to obtain a kubeconfig for the data-plane cluster (including any
cloud-provider login such as `aws sso login`, `az login`, `gcloud auth login`) is covered by the
`tibco-platform-connect` skill. Then verify you are on the right cluster and **show the context to
the user**:
```bash
[ -n "${TP_KUBECONFIG:-}" ] && export KUBECONFIG="$TP_KUBECONFIG"   # else the current kubectl context is used
tp_kube_check                                   # prints the active context and checks the cluster answers
kubectl get ns <namespace>                      # the data plane's namespace must exist on this cluster
```
> If your agent runs commands in a sandbox, network access to the cluster / registries (and the
> cloud CLI's credential cache, e.g. `~/.aws/cli/cache`) may be blocked — ask the user to allow the
> command to run outside the sandbox (or run it themselves).

Fetch the commands. **The response embeds a container-registry credential inline in the helm
`--set ...password=` flag** — never print it, never echo the response, and don't run this with
`set -x`. Execute programmatically by id instead of pasting:
```bash
# Command ids: K8s_HELM_REPO_AUTH | K8S_UPGRADE_RBAC (dp-configure-namespace) | K8S_UPGRADE_DP_CORE_INFRASTRUCTURE
get_cmd() {  # $1 = command id
  tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade" \
    | python3 -c "import sys,json;print([c['cmd'] for c in json.load(sys.stdin)['response'] if c['id']=='$1'][0])"
}
# Safe to show: the ids and descriptions only
tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade" \
  | python3 -c "import sys,json;[print(c['id'],'-',c.get('description','')) for c in json.load(sys.stdin)['response']]"

eval "$(get_cmd K8s_HELM_REPO_AUTH)"                  # helm repo add/update — harmless, no cluster impact
eval "$(get_cmd K8S_UPGRADE_RBAC)"                    # helm upgrade dp-configure-namespace
eval "$(get_cmd K8S_UPGRADE_DP_CORE_INFRASTRUCTURE)"  # helm upgrade dp-core-infrastructure
```
Run them **in that order**, confirming with the user before the two `helm upgrade`s (they touch
shared infra used by *all* capabilities on the data plane). Then wait for rollout:
```bash
kubectl wait --for=condition=Ready pods --all -n <namespace> --timeout=180s
```

## Step 3 — Register the infra upgrade
Re-call the data-plane upgrade now that the charts are upgraded:
```bash
tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/upgrade" '{}'
```
Expect `"Upgrade initiated for N capability(ies)"` with CPPROXY/INTEGRATIONCORE/MONITORINGAGENT/O11Y
moving to the target version and an empty `failedCapabilities`.

## Step 4 — Upgrade the capability instance(s)
For each target capability instance id:
```bash
tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/capabilities/<capability-instance-id>/upgrade" \
  '{"capability-version":"<target-version>"}'
```
(MCP equivalent where available: `tp_mcp cp manageCapabilityInstance '{"data-plane-id":"<data-plane-id>","capability-instance-id":"<capability-instance-id>","capability-version":"<target-version>"}'`.)

This redeploys the capability's helm release for you (no manual helm needed — the CP drives it;
the provisioner chart, e.g. `flogoprovisioner`/`bwprovisioner`/`bw5provisioner`, bumps to the
target). Each call returns `"Successfully upgraded capability instance …"` and takes ~15s.

**Batch / "upgrade the rest of the data plane".** Once infra is current (Steps 2–3 done once, or
already on the target), every remaining capability upgrades through *this step only* — Steps 2–3 do
**not** repeat. Loop over the instance ids (capability IDs: `FLOGO`, `BWCE` = BW6, `BW5CE` = BW5):
```bash
for entry in "FLOGO:<capability-instance-id>" "BW5CE:<capability-instance-id>" "BWCE:<capability-instance-id>"; do
  name="${entry%%:*}"; capid="${entry##*:}"
  echo "=== upgrading $name ($capid) -> <target-version> ==="
  tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/capabilities/${capid}/upgrade" \
    '{"capability-version":"<target-version>"}'; echo ""
done
```
Get the ids from `listCapabilityInstances` (`capability-instance-id`). EMS upgrades the same way
(its `latest-version-available` may differ — check the catalog; it's not always on the same train).

## Step 5 — Verify
```bash
helm list -n <namespace>                                  # chart/app version bumped, STATUS deployed
kubectl get pods -n <namespace> | grep <capability>       # fresh pod Running & Ready
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'   # version == target, status green
```
**Developer Hub:** also check the URL the CP's Developer Hub menu opens. The capability `/update`
path is known to write `baseUrl` with a **doubled slash** (`https://<fqdn>//tibco/hub`), which the CP
stores as `tibcoHubBaseAppUrl` and opens verbatim → blank page; a later CP-driven redeploy such as an
upgrade **carries the bad value forward** rather than repairing it. A `//` after the host = hit (fix
and background in the `tibco-provision` skill):
```bash
tp_api GET "/cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB" | grep -o 'https://[^"]*'
```
Report: per-capability current → new version, status, and any capability left on the old version.

## Guardrails
- **Confirm before every state-changing call** — echo the CP host, resolved ids and current→target
  versions first.
- **Never print the token, and never print the helm commands verbatim** (they carry a live registry
  credential). Run them by id as shown.
- Infra upgrade affects **all** capabilities on the data plane, not just the one requested — say so.
- Order is fixed: Control Plane → data-plane infra (helm, then `PUT …/upgrade`) → capabilities.
  Registering the infra upgrade before the helm step answers `CP-10500`.
- If the data plane is red / tunnel-disconnected, fix that first (`tibco-kubernetes-inspect`) — don't
  upgrade a degraded plane.
- No rollback endpoint exists; treat upgrades as forward-only and verify health after each stage.
