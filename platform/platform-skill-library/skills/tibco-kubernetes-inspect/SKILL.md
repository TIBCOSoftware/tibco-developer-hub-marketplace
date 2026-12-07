---
name: tibco-kubernetes-inspect
description: Inspect TIBCO Platform data planes at the Kubernetes cluster level — pods, deployments, namespaces, events, helm releases, PVCs, nodes and resource requests for capability/app workloads. Use when the user wants to see what is actually running in the cluster, debug a red/unhealthy data plane or capability, check pod status/restarts, investigate Pending pods, or look at namespaces. Read-only by default. Always asks first whether the user has Kubernetes access, since that is not always the case.
---

# TIBCO Kubernetes Inspection

Looks at the data-plane cluster directly with `kubectl` (and read-only `helm`). Complements
`tibco-platform-overview` (which is Control-Plane-side) by showing the real workloads.
Works with any Kubernetes distribution (EKS, AKS, GKE, OpenShift, on-prem…).

> 📖 **Docs reference** — for the expected cluster topology and infra components, consult the
> [[tibco-platform-docs]] skill: *Setting up Kubernetes Infrastructure*, *Requirements and
> Prerequisites*, and *Managing Data Planes*. Match the topic in that skill's chapter index.

## Step 0 — Ask about Kubernetes access (required)
**Before doing anything**, ask the user whether they have access to the data-plane Kubernetes
cluster. Many users do not. If they say no, stop and suggest `tibco-platform-overview` /
`tibco-observability` instead (those use the Control Plane API and need no cluster access).

## Step 1 — Load the helpers and check the cluster connection
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # exports KUBECONFIG=$TP_KUBECONFIG if set
tp_kube_check                     # prints the active kubectl context and verifies the cluster answers
kubectl get ns                    # sanity check: the data-plane namespaces should be listed
```
Show the printed context to the user and confirm it is the **data-plane cluster**. If there is no
working kubeconfig (no context, timeout, auth error), report it plainly and stop — then point the user
to the `tibco-platform-connect` skill, which has kubeconfig examples for EKS, AKS, GKE and generic
clusters. Do not guess another kubeconfig unless the user points you to one.

- **Silent-fallback trap.** If `TP_KUBECONFIG` is unset or wrong, `kubectl` quietly uses the current
  default context — often a local cluster (`docker-desktop`, `kind`, `minikube`, …) — and returns
  *plausible but wrong* data (no data-plane namespaces, unfamiliar storage classes). Always check the
  context from `tp_kube_check` before trusting any numbers. If `TP_KUBE_CONTEXT` is set, preflight
  warns on a mismatch.
- **Handing a command to the user?** Give **one command on one line**, with any env prefix directly
  on the `kubectl` call (e.g. `KUBECONFIG=<path> kubectl get pods -n <namespace>`). A compound
  `A && VAR=… kubectl …` line can get split when pasted, and `kubectl` then runs against the wrong
  cluster.
- If your agent runs commands in a sandbox, network access to the cluster (and to cloud credential
  caches) may be blocked — ask the user to allow the command to run outside the sandbox (or run it
  themselves).

## Step 2 — Map data plane → namespace
The cluster namespaces correspond to data planes. Get the mapping from the Control Plane (natively via
the `listDataplanes` tool if your agent has `ControlPlaneMcp` connected, otherwise):
```bash
tp_mcp cp listDataplanes '{}'      # each item has data-plane-name + namespace[]
```
Use the `namespace` array of the data plane the user cares about. Notes:
- `registered-region` on a data plane is the **CP record region**, not the cluster's region — don't
  infer the cluster location from it.
- Several data planes can share one cluster (one namespace each). Cluster-wide capacity problems then
  hit all of them at once — check `kubectl get pods -A` before concluding a fault is per-DP.

## Step 3 — Inspect
Scope every command with `-n <namespace>`:
```bash
kubectl get pods -n <namespace> -o wide
kubectl get deploy,sts,svc,ingress -n <namespace>
kubectl describe pod <pod> -n <namespace>                     # for crashloops / pending pods
kubectl logs <pod> -n <namespace> --tail=100 [-c <container>]
kubectl get events -n <namespace> --sort-by=.lastTimestamp | tail -30
helm list -n <namespace>                                      # infra + capability releases (read-only)
# resource requests/limits per pod:
kubectl get pods -n <namespace> -o custom-columns='NAME:.metadata.name,CPU_REQ:.spec.containers[*].resources.requests.cpu,MEM_REQ:.spec.containers[*].resources.requests.memory'
```
Useful selectors:
```bash
kubectl get pods -A --field-selector status.phase=Pending          # every Pending pod, all namespaces
kubectl get pods -A --field-selector spec.nodeName=<node>          # who runs on (and reserves) a node
kubectl get pods -n <namespace> --show-labels                      # discover labels, then filter with -l
kubectl get pods -n <namespace> -l app.kubernetes.io/instance=<helm-release>
kubectl get nodes -L topology.kubernetes.io/zone                   # nodes with their zone/AZ
kubectl describe nodes -l topology.kubernetes.io/zone=<zone> | grep -A5 "Allocated resources"
```
Capability helm releases embed the capability instance id (e.g. `tibco-developer-hub-<capability-instance-id>`),
so `helm list` + the CP's `listCapabilityInstances` ids map releases to capabilities.

### Baseline: what an empty data plane runs
A capability-less Kubernetes data plane still runs **9 base infra deployments** in its namespace:
`tp-tibtunnel`, `tp-dp-monitor-agent`, `provisioner-agent`, `cpdpproxy`, `tp-cp-proxy`,
`o11y-service`, `otel-userapp`, `otel-userapp-metrics`, `jaeger-allinone`. That set is the baseline —
anything beyond it is a capability or an app. Use it to confirm "this DP genuinely has no apps" or
that a deprovision completed cleanly (no capability pods / helm releases left). Typical infra helm
releases: `dp-configure-namespace`, `dp-core-infrastructure`, `tp-cp-proxy`, `tp-dp-monitor-agent`,
`o11yservice`, `jaeger`, `otel-*`.

### A new data plane turns green in two waves
Registration installs only the *base* infra (`dp-configure-namespace` + `dp-core-infrastructure` →
`cpdpproxy`, `provisioner-agent`, `tp-tibtunnel`). Those go Ready in about a minute, **but the DP is
still red**. Once the tibtunnel connects (`tibtunnel-connected: true`), the CP pushes a **second wave**
(o11y/monitoring: `o11y-service`, `otel-*`, `jaeger-allinone`, `tp-dp-monitor-agent`, `tp-cp-proxy`);
the DP stays red for a few minutes while those images pull, then flips green. So a `kubectl wait` on
the namespace right after registration is **not** a readiness check — the CP status going green is.
`tp-dp-monitor-agent` restarting once or twice at start-up is normal.

### Reading CP status against the cluster
- **`tibtunnel-connected: false` ⇒ CP capability status is stale.** If the `tp-tibtunnel` pod itself
  is Pending/crashing, the CP keeps showing the last-heard (possibly green) status. Verify the pods
  directly; don't trust green capabilities on a disconnected DP.
- **Red DP with tunnel connected and most capabilities green** ⇒ a single-capability fault; drill
  into that capability's pods.
- **Red DP right after deleting its last capabilities** ("At least one Capability Not Found") while
  only the 9 baseline deployments remain ⇒ stale health entry in `tp-dp-monitor-agent`; it usually
  does not self-heal. The fix is a restart of that deployment — a **mutating** action, see Notes.
- **Capability provisioning failed / CP returned 504** ⇒ look at `*-preinstall` hook jobs in the
  namespace events (`BackoffLimitExceeded`) and the provisioner-agent log:
  `kubectl logs deploy/provisioner-agent -n <namespace> -c provisioner-agent --tail=200`.
- The per-DP ingress class `tibco-dp-<data-plane-id>` (haproxy) is CP-internal infra — not a class
  for capabilities.

### A `Pending` pod — run this sequence, in this order
The most common cluster fault in practice. `Pending` is never a pod problem — it is a *placement*
problem, so do not read logs (there are none):
```bash
kubectl describe pod <pod> -n <namespace> | grep -A3 FailedScheduling   # 1. the scheduler's own verdict
```
Read the verdict literally — it names each exclusion and how many nodes hit it, e.g.
`0/5 nodes are available: 2 Insufficient cpu, 3 node(s) didn't match PersistentVolume's node affinity`.
If a **PersistentVolume node affinity** term appears, the pod is pinned to one zone by a zonal RWO
volume (block storage such as AWS EBS `gp2`/`gp3`, Azure Disk, GCE Persistent Disk; regional/file
storage such as EFS, Azure Files or Filestore never does this) — so **only that zone's capacity counts**:
```bash
kubectl get pvc -n <namespace>                                     # 2. Bound? (Pending PVC = a different fault)
kubectl get pv <pv-name> -o jsonpath='{.spec.nodeAffinity}'        # 3. which zone the volume is pinned to
kubectl get nodes -L topology.kubernetes.io/zone                   # 4. how many nodes are even in that zone
kubectl describe node <node-in-that-zone> | grep -A5 "Allocated resources"
kubectl get pods -A --field-selector spec.nodeName=<node>          # 5. who is holding the reservation
```
Then compare **requests vs actual usage** — the scheduler counts *requests*, and on platform clusters
the gap can be enormous (e.g. ~14,000m CPU reserved vs ~300m used), so a "full" node is usually full
of phantom reservation, not load:
```bash
kubectl top nodes          # needs metrics-server
```
Report the smallest eviction that frees enough: prefer a **stateless, ReplicaSet-owned pod with no
PVC** (it reschedules elsewhere immediately) — e.g. one of two co-located replicas of a controller
without pod anti-affinity. Never `kubectl delete` a PVC to unstick a pod — that destroys capability
data. Cluster-total free CPU is meaningless for a zonal pod; say so rather than reporting it. Durable
fixes (more in-zone capacity, a zone-balanced autoscaler, right-sizing requests) are cluster-admin
work; see `<skills-dir>/tibco-root-cause-analysis/references/known-failure-patterns.md`
(patterns 4–6).

## Output
- Summarize pod health per namespace: Running / Pending / CrashLoopBackOff counts, restart hotspots.
- For a red/amber data plane, correlate failing pods to the capability and surface the key event/log line.
- Keep raw dumps short — extract the signal.

## Notes
- **Read-only by default.** Do **not** `kubectl delete/apply/scale/patch/rollout restart` or
  `helm upgrade/uninstall` unless the user explicitly asks. Before any such command, run
  `tp_kube_check` and show the user the **kubectl context, namespace and the exact command**, and get
  confirmation (those belong to provisioning/remediation, not inspection).
- Capability and o11y pods are deployed and reconciled by the platform — raw `kubectl` edits to their
  resources/replicas get reverted. Durable changes go through `tibco-provision` / `tibco-upgrade`.
- Never print `PLATFORM_TOKEN` or secret values: list secrets by name only (no `-o yaml` on a
  Secret), and redact `global.cp.secrets.iat` and registry credentials from `helm get values` output.
- The ObservabilityMcp metrics backend has no `kube_*`/`node_*`/`container_*` metrics, so it cannot
  replace `kubectl` for scheduling, PVC or capacity questions.
