---
name: tibco-teardown
description: Tear down / remove a TIBCO Platform data plane — optionally clean its apps, builds and capabilities, fetch the cluster cleanup commands via the read-only commands API, unregister it from the Control Plane, and run the helm/kubectl cleanup on the cluster. Use when the user wants to delete, remove, unregister, decommission or tear down a data plane. Operates on exactly ONE explicitly-confirmed data plane; confirms before every destructive step; needs Kubernetes access for the cluster cleanup.
---

# TIBCO Platform Data-Plane Teardown

Interactive, **destructive** skill. Removes a single data plane: optionally cleans its workloads
(apps → builds → capabilities), then unregisters it from the Control Plane and removes its helm
releases + namespace from the cluster.

## ⚠️ Rule #1 — one data plane, explicitly confirmed
This skill **only ever touches the single data plane the user confirms**. Before any destructive
call you MUST:
1. Resolve the target to a concrete **name + `data-plane-id` + namespace** (`tp_mcp cp listDataplanes '{}'`).
2. Echo those three back — together with the Control Plane host (from `$PLATFORM_BASE_URL`) and, for
   cluster steps, the active kubectl context — and ask the user for an explicit **yes**. Quote the
   exact name.
3. Scope every command with that one id / namespace. **Never** loop over data planes, never use a
   wildcard, never act on a DP the user didn't name. If the user's session is pinned to a specific
   DP, refuse to touch any other.

## ⚠️ Rule #2 — never "preview" with `tibcop ... --onlyPrintScripts`
`tibcop tplatform:unregister-dataplane --onlyPrintScripts` is **NOT read-only** — it performs the
Control-Plane-side unregister even though it claims to "only print scripts". Do not use it to fetch
commands. Use the commands API in Step 3 instead, which is a pure `GET` (CLI equivalent, also
read-only: `tibcop tplatform:list-dataplane-commands --name <data-plane-name> --operation delete --json --profile "$TP_CLI_PROFILE"`).
It also **exits 0 when the unregister fails** and prints `Deleting data plane failed` on stdout
(the CP error only shows with `--debug`). Never pipe its stdout into a script you run, and judge
success only by
`tibcop tplatform:validate --type=dataplane -n <data-plane-name> -s not-exists --profile "$TP_CLI_PROFILE"`
(rc 0 = gone). If you script the CLI unregister, always follow it with that check rather than
trusting the exit code.

## ⚠️ Rule #3 — fetch the cleanup commands BEFORE unregistering
The commands endpoint (`GET …/commands/delete`) only works while the DP still exists on the CP.
Once unregistered it returns **404** and you've lost the namespace/release names. Always do Step 3
before Step 4.

## Mechanism
Connection setup (base URL, token, CLI profile, kubeconfig) is handled by the
`tibco-platform-connect` skill — see it if anything below is not configured.

- **Reads & CP unregister** → MCP (`tp_mcp cp listDataplanes`, `listCapabilityInstances`,
  `deleteDataPlane`). If your agent has the ControlPlaneMcp server connected natively, call the tool
  of the same name with the same JSON arguments (e.g. Claude Code exposes it as
  `mcp__ControlPlaneMcp__deleteDataPlane`); otherwise use `tp_mcp`.
- **Cleanup commands** → REST only, no MCP tool:
  `tp_api GET "/cp/api/v1/data-planes/{dpId}/commands/delete"` (bearer `$PLATFORM_TOKEN`).
  Returns `{response:[{cmd,id,description}, …]}` — typically `K8S_UNINSTALL_DP_CORE_INFRASTRUCTURE`,
  `K8S_DELETE_RBAC` (dp-configure-namespace), `K8S_DELETE_NAMESPACE`. These carry **no secrets**, so
  they're safe to print and show the user. Spec: `control-plane-api-122.json` in
  https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122
  (`/cp/api/v1/data-planes/{dataPlaneId}/commands/{operation}`, operation = `delete`; x-since 1.5.0).
- **Data-plane license** (CP 1.19+) → REST `GET | PUT | DELETE /cp/api/v1/data-planes/{dpId}/license`
  (and `GET …/license-metadata`). Only needed if an unregister keeps failing (Step 4).
- **Cluster cleanup** → `helm uninstall` + `kubectl delete ns`, run against the data-plane cluster
  (`$TP_KUBECONFIG` if set, else the current kubectl context).

## Step 0 — Preflight & identify the target
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads PLATFORM_BASE_URL / PLATFORM_TOKEN / TP_*; defines tp_mcp, tp_api, tp_kube_check
tp_mcp cp listDataplanes '{}'                  # pick the target → data-plane-id + namespace[]
```
Confirm the resolved **name / id / namespace** with the user (Rule #1). Also ask up front:
- **Clean first?** — gracefully delete apps/builds/capabilities (Step 1), or skip straight to removal
  (the namespace delete in Step 6 wipes all workloads anyway; cleaning is for an orderly audit trail).
- **Kubernetes access?** — required for Steps 5–6. Without it you can still do Steps 1–4 (clean +
  CP unregister), but tell the user the cluster will keep the helm releases + namespace until an
  operator runs the Step 3 commands.

## Step 1 — (optional) Clean workloads
Order of removal: **apps → builds → capabilities**, per capability on the DP. Confirm before each delete.
```bash
DP=<data-plane-id>
# Apps (stop = scale 0, then delete). Flogo:
tp_mcp flogo flogo_get_apps_deployed_for_build '{"baseInput":{"dataPlaneId":"'$DP'"},"buildId":"<build-id>"}'
tp_mcp flogo flogo_delete_app  '{"baseInput":{"dataPlaneId":"'$DP'"},"appId":"<app-id>","appName":"<app-name>"}'
tp_mcp flogo flogo_delete_app_build '{"baseInput":{"dataPlaneId":"'$DP'"},"buildId":"<build-id>"}'
# BW (capabilityId BWCE = BW6, BW5CE = BW5):
tp_mcp bw bw_delete_app       '{"baseInput":{"dataPlaneId":"'$DP'","capabilityId":"BW5CE"},"appId":"<app-id>","appName":"<app-name>"}'
tp_mcp bw bw_delete_app_build '{"baseInput":{"dataPlaneId":"'$DP'","capabilityId":"BW5CE"},"buildId":"<build-id>"}'
```
> **CP 1.19 adds a bulk build cleanup** — `DELETE /v1/dp/builds` on all three capability APIs
> (`ageInDays` + `mode` ∈ `tag` | `untag` | `cleanup`; BW6/BW5CE also take `bulk`, Flogo does not).
> `tag` marks unused builds older than `ageInDays`, `cleanup` deletes everything so tagged, and builds
> carrying `DoNotDelete` are always skipped. **Not for teardown** — it is age-based, not DP-scoped, so
> it can hit builds on data planes you are not tearing down. Delete builds one by one as above; reach
> for `/v1/dp/builds` only when the user explicitly asks to prune old builds.

Then delete each capability instance:
```bash
tp_mcp cp listCapabilityInstances '{"dataPlaneId":["'$DP'"]}'    # get capability-instance-id(s)
tp_mcp cp deleteCapabilityInstanceInsideDataPlane '{"data-plane-id":"'$DP'","capability-instance-id":"<capability-instance-id>"}'
```
Verify the DP shows `capabilities: []` before moving on (cosmetic — Step 6 would remove them regardless).

> **Note (keeping a k8s DP after stripping all capabilities).** If the user is removing all
> capabilities but *keeping* the data plane (not unregistering), a `host-cloud-type: k8s` DP will
> show `status: red` with `message: "At least one Capability Not Found"` even though the deprovision
> succeeded — it's a CP health-rollup artifact (a stale reference to a just-deleted capability), not
> a fault. Confirm health by tibtunnel + core-infra pods, not the aggregate color. It does **not**
> self-heal in a reasonable window (~15 min observed); clear it with `kubectl rollout restart
> deploy/tp-dp-monitor-agent -n <namespace>` (DP goes green on the next poll). (Control-tower DPs with
> zero capabilities stay green, so empty-list alone isn't the trigger.)

## Step 2 — Final confirmation
Re-state the target (CP host / DP name / id / namespace) and that the next steps **unregister it from
the CP and delete its namespace from the cluster — irreversible**. Require an explicit yes.

## Step 3 — Fetch the cleanup commands (read-only — do this BEFORE Step 4)
```bash
tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/delete" \
  | python3 -c "import sys,json;[print(c['id'],'->',c['cmd']) for c in json.load(sys.stdin)['response']]"
```
Show the user the returned commands verbatim. Expected (namespace substituted by the CP):
```
helm uninstall -n <namespace> dp-core-infrastructure
helm uninstall -n <namespace> dp-configure-namespace
kubectl delete ns <namespace>
```
If the user only asked to **get the commands** (not run them), stop here and hand them over.

## Step 4 — Unregister from the Control Plane
```bash
tp_mcp cp deleteDataPlane '{"data-plane-id":"<data-plane-id>"}'          # add "force":true only if caps remain
```
Returns `Capability '<ID>' deleted successfully` / a delete confirmation. After this the DP drops out
of `listDataplanes` and the `/commands/delete` endpoint 404s — which is why Step 3 came first.
> CP unregister does **not** clean the cluster; the helm releases + namespace stay until Step 6.

> **Wait after removing capabilities, and verify.** The CP keeps cleaning up after it reports a
> capability deleted. Observed behaviour: an unregister started ~11 s after an EMS delete (on a DP
> with a license file) failed *mid-way* — the CP had already uninstalled the license-file,
> `tp-cp-proxy`, o11y/otel/jaeger and `tp-dp-monitor-agent` releases, and a separate recipe push
> re-installed the license file during the delete. The DP was left registered, **red** and
> half-deleted. So wait ~60 s after the last capability delete, then confirm the DP is gone
> (`listDataplanes` / `validate -s not-exists`). If it's still there, retry after a pause. If it
> keeps failing, use `force` (UI: *Force Delete Data Plane*), and the cluster cleanup still
> applies. If that fails too, the next suspect is the DP license: remove it first (UI Activation,
> or `tp_api DELETE "/cp/api/v1/data-planes/<data-plane-id>/license"` — confirm first; `GET` the same
> path to see what is installed), then retry the unregister.

## Step 5 — Cluster access (needs kube access)
How to obtain a kubeconfig for the data-plane cluster (including any cloud-provider login such as
`aws sso login`, `az login`, `gcloud auth login`) is covered by the `tibco-platform-connect` skill.
Point kubectl at the DP cluster and confirm it's the right one — **show the context to the user**:
```bash
[ -n "${TP_KUBECONFIG:-}" ] && export KUBECONFIG="$TP_KUBECONFIG"   # else the current kubectl context is used
tp_kube_check                             # prints the active context and checks the cluster answers
helm list -n <namespace>                  # confirms dp-core-infrastructure + dp-configure-namespace exist
```
> If your agent runs commands in a sandbox, network access to the cluster API (and the cloud CLI's
> credential cache) may be blocked — ask the user to allow the command to run outside the sandbox
> (or run it themselves).

## Step 6 — Run the cleanup (irreversible — confirm)
Run the Step 3 commands in order. They carry no secrets, so run them plainly:
```bash
helm uninstall -n <namespace> dp-core-infrastructure
helm uninstall -n <namespace> dp-configure-namespace
kubectl delete ns <namespace>
```

## Step 7 — Verify
```bash
kubectl get ns <namespace>                 # expect: NotFound
helm list -n <namespace>                   # expect: empty
tp_mcp cp listDataplanes '{"dataPlaneId":["<data-plane-id>"]}'   # expect: response: []
```
Report: CP unregistered ✓, helm releases uninstalled ✓, namespace deleted ✓.

## Guardrails
- **One data plane only, confirmed by name + id + namespace.** Never touch another DP. (Rule #1)
- **Confirm before every destructive call** — deletes, license removal, unregister, helm uninstall,
  namespace delete. Show the CP host, DP and kubectl context in the confirmation.
- **Never** `tibcop … --onlyPrintScripts` to preview — it unregisters for real, and exits 0 even when it fails. (Rule #2)
- **Fetch `/commands/delete` before unregistering** — it 404s afterward. (Rule #3)
- CP unregister ≠ cluster cleanup — both are required for a full teardown; say which were done.
- Never print the token. The delete commands themselves are secret-free (unlike upgrade) and may be shown.
- Teardown is forward-only — there is no rollback. Verify before declaring done.
