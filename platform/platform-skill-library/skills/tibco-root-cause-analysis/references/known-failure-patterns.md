# Known failure patterns — TIBCO Platform

Distilled from real root-cause investigations. Each entry is generic and reusable: match the
**Symptoms**, run the read-only **How to confirm** checks to prove it (never assume), then propose
the **Fix** and apply it only on explicit user confirmation, via the owning skill
(`tibco-provision` / `tibco-upgrade` / `tibco-teardown`).

Conventions used below:
- `source <skills-dir>/tibco-platform-connect/scripts/preflight.sh` first; it provides `tp_mcp`,
  `tp_api`, `tp_cli_check` and `tp_kube_check`. If your agent has the MCP servers connected natively,
  call the tool of the same name with the same JSON arguments instead of `tp_mcp`.
- Run `tp_kube_check` and confirm the kubectl context is the data-plane cluster before any `kubectl`.
- Placeholders: `<data-plane-name>`, `<data-plane-id>`, `<capability-instance-id>`, `<namespace>`,
  `<hub-fqdn>`, `<your-dp-domain>`, `<release>`, `<pod>`, `<node>`, `<pv-name>`, `<zone>`,
  `<lb-hostname>`, `<LB_IP>`, `<ems-name>`.
- Steps marked **(mutating)** change the platform or the cluster — show the user the target CP host
  (`$PLATFORM_BASE_URL`), data plane and kubectl context, and get confirmation first.
- Redact tokens, registry passwords, tibtunnel keys and `global.cp.secrets.iat` from any output you
  keep.

## Index

| # | Pattern | Typical symptom | Failing layer |
|---|---------|-----------------|---------------|
| 1 | [Developer Hub nginx 404 — ingress class ≠ class DNS routes to](#1-developer-hub-nginx-404--ingress-class--class-dns-routes-to) | Hub URL → `404 Not Found / nginx`; Hub green in CP | DNS ↔ ingress class |
| 2 | [Developer Hub "insecure" — FQDN too deep for the wildcard cert](#2-developer-hub-insecure--fqdn-too-deep-for-the-wildcard-cert) | Browser "not secure"; `curl: (60) … no alternative certificate subject name` | TLS (ingress) |
| 3 | [Data plane red after deleting its last capabilities](#3-data-plane-red-after-deleting-its-last-capabilities) | DP red, "At least one Capability Not Found", `capabilities: []` | CP health rollup |
| 4 | [Shared-cluster CPU exhaustion from over-reserved requests](#4-shared-cluster-cpu-exhaustion-from-over-reserved-requests) | Several DPs amber/red, `tibtunnel-connected: false`, `Unschedulable` | Cluster capacity |
| 5 | [Developer Hub Postgres unschedulable — zonal PV ↔ zone CPU deadlock](#5-developer-hub-postgres-unschedulable--zonal-pv--zone-cpu-deadlock) | TIBCOHUB red, `postgresql … Unschedulable`, backend `Init:0/2` | Cluster placement |
| 6 | [Zonal-PV deadlock recurrence after a node recycle (Hub 503)](#6-zonal-pv-deadlock-recurrence-after-a-node-recycle-hub-503) | Hub URL(s) → `503 / nginx`; Pending for days | Cluster placement |
| 7 | [Developer Hub `//tibco/hub` after a capability `/update`](#7-developer-hub-tibcohub-after-a-capability-update) | CP menu opens `https://<hub-fqdn>//tibco/hub` → blank page | CP code path |
| 8 | [Data-plane unregister fails right after removing EMS](#8-data-plane-unregister-fails-right-after-removing-ems) | DP still registered, red, half-deleted; `Deleting: command not found` | CP delete workflow + CLI |
| 9 | [EMS provisioning fails without activation (504 + tibcop TypeError)](#9-ems-provisioning-fails-without-activation-504--tibcop-typeerror) | `504 Gateway Time-out` + `TypeError …`, or `CP-20000`; no instance left | Capability (helm hook) |

At the end: [General lessons](#general-lessons-across-patterns).

---

## 1. Developer Hub nginx 404 — ingress class ≠ class DNS routes to

**Symptoms**
- `https://<hub-fqdn>/tibco/hub` returns `<center>404 Not Found</center><hr><center>nginx</center>`.
- The CP shows the Developer Hub instance and both services (`postgresql`, `tibco-developer-hub`)
  **green**. Sibling capabilities on the same data plane (Flogo, BW6, BW5) work.
- The Hub's ingress resource instance uses a different controller (e.g. `traefik`) from the siblings
  (e.g. `nginx`).

**Root cause**
The Hub's ingress was provisioned on an ingress class whose load balancer the cluster's DNS does
**not** route the host to. With external-dns, A records follow each ingress's `status.loadBalancer`,
but the zone / record setup on the cluster may effectively send the host to another controller's LB
(often the one every other capability uses). The request reaches a controller with no rule for the
host → default-backend 404. The app, its database and its own ingress are healthy — it is a routing
/ class mismatch, not an outage.

**How to confirm**
```bash
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'        # Hub + services green
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["INGRESS_CONTROLLER"]}'
#   → compare the Hub RI's ingress-controller with the working siblings'
kubectl get ingress -n <namespace> -o wide                     # CLASS + ADDRESS (LB) per host
dig +short <hub-fqdn>                                          # where the browser goes
dig +short <lb-hostname>                                       # repeat for each class's LB
curl -sk -o /dev/null -w "%{http_code}\n" --resolve "<hub-fqdn>:443:<LB_IP>" "https://<hub-fqdn>/tibco/hub/"
#   → 200 via the Hub's own class LB, 404 via the LB DNS points at = proven
kubectl get deploy -A | grep -i external-dns                   # is external-dns driving the records?
```
A record that *looks* like a static wildcard can actually be external-dns syncing per ingress — the
record moves when the ingress changes class.

**Fix**
| Option | Action | Trade-off |
|---|---|---|
| **A (recommended)** | Move the Hub onto the class DNS routes to (the siblings' class) | No DNS change; consistent with siblings |
| B | Add a DNS record pointing `<hub-fqdn>` at the Hub's class LB | Needs write access to the DNS zone |

Option A steps **(mutating, via `tibco-provision`)**:
1. An RI linked to a capability can't be edited in place (`CP-30200`), so create a **new** ingress RI
   on the target class. Two RIs may share an FQDN as long as only one is linked.
2. Re-point the Hub: `PUT /cp/api/v1/data-planes/<data-plane-id>/capabilities/<capability-instance-id>/update`
   with the TIBCOHUB provision schema — same storage RI, same Hub name, same secret, **ingress = the
   new RI** (e.g. `tp_api PUT "/cp/api/v1/data-planes/<data-plane-id>/capabilities/<capability-instance-id>/update" @hub-update.json`).
   The CP redeploys the Hub helm release.
3. The chart renders class-appropriate annotations itself (nginx: `rewrite-target=/$1`,
   `use-regex=true`, path `/tibco/hub/(.*)`; traefik uses a strip-prefix middleware) — which is why
   hand-patching `ingressClassName` on the ingress object does not work.
4. external-dns follows the new ingress status (expect a short propagation lag).
5. Delete the orphaned old RI.
6. Then check pattern 7 — `/update` re-renders the whole recipe.

Transient `504` / `CP-30000` on these writes are usually backend hiccups — retry and read back.

**Prevention**
- Give the Developer Hub the **same ingress class as the working capabilities** on the data plane
  unless you've confirmed DNS routes its host to another controller's LB. Verify with `dig <host>` vs
  the class's LB IPs before declaring a Hub done.
- Post-provision gate: `curl https://<hub-fqdn>/tibco/hub/` through real DNS must return 200.
- Note: the CP 1.22 docs state TIBCO no longer officially supports or recommends the NGINX Ingress
  Controller. On existing clusters, match how DNS already routes; for new clusters prefer `traefik` or
  Gateway API.

---

## 2. Developer Hub "insecure" — FQDN too deep for the wildcard cert

**Symptoms**
- Browser shows the Hub as "not secure". `curl` without `-k` fails:
  `curl: (60) SSL: no alternative certificate subject name matches target host name '<hub-fqdn>'`.
- With `-k` the Hub returns 200 — app, ingress and DNS are fine; the certificate is valid and not
  expired.
- The FQDN has an extra label, e.g. `<name>.<extra>.<your-dp-domain>`, while working siblings use
  `<name>.<your-dp-domain>`.

**Root cause**
The ingress has no `spec.tls`, so the controller serves its default **wildcard** certificate
`*.<your-dp-domain>`. A TLS wildcard matches exactly **one** DNS label (RFC 6125 / browser behaviour):
`<name>.<your-dp-domain>` is covered, `<name>.<extra>.<your-dp-domain>` is not → name mismatch.

**How to confirm**
```bash
openssl s_client -connect <hub-fqdn>:443 -servername <hub-fqdn> </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName          # SAN: DNS:*.<your-dp-domain>
curl -s  -o /dev/null -w "http=%{http_code} ssl_verify=%{ssl_verify_result}\n" "https://<hub-fqdn>/tibco/hub/"
curl -sk -o /dev/null -w "http=%{http_code}\n"                                "https://<hub-fqdn>/tibco/hub/"
kubectl get ingress -n <namespace> -o jsonpath='{range .items[*]}{.metadata.name}{" tls="}{.spec.tls}{"\n"}{end}'
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["INGRESS_CONTROLLER"]}'   # fqdn depth vs siblings
```

**Fix**
| Option | Action | Trade-off |
|---|---|---|
| **A (recommended)** | New ingress RI with a single-label FQDN `<name>.<your-dp-domain>` → `/update` the Hub → delete the old RI (same flow as pattern 1, **mutating**) | Existing wildcard covers it immediately; zero cert work |
| B | Issue a certificate for the deeper name (`*.<extra>.<your-dp-domain>` or the exact host) and attach it via `spec.tls` / cert-manager | Keeps the FQDN; needs cert issuance infrastructure |

Re-verify: `ssl_verify=0` without `-k`. After `/update`, check pattern 7.

**Prevention**
- Read the cluster's wildcard SAN (`openssl s_client` against any existing capability host) and keep
  every capability FQDN **exactly one label** under that base domain.
- Health checks should assert `ssl_verify=0`, not just HTTP 200 with `-k`.

---

## 3. Data plane red after deleting its last capabilities

**Symptoms**
- Right after deleting all capability instances from a Kubernetes data plane, `listDataplanes` shows
  `"status": "red"`, `"message": "At least one Capability Not Found…"`, `"tibtunnel-connected": true`,
  `"capabilities": []`.
- `listCapabilityInstances` for that DP returns `[]`.

**Root cause**
A Control-Plane health-rollup artifact: the data-plane health monitor (`tp-dp-monitor-agent`) still
tracks a just-removed capability and reports it as "Capability Not Found", which dominates the
rollup. The cluster-side deprovision completed cleanly. Cosmetic, but observed **not** to self-heal
within ~15 minutes.

**How to confirm**
```bash
tp_mcp cp listDataplanes '{"dataPlaneName":["<data-plane-name>"]}'           # red, tunnel connected, capabilities []
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'  # []
kubectl get pods -n <namespace>     # only the 9 baseline infra deployments, nothing stuck Terminating
helm list -n <namespace>            # no capability releases left
```
The 9 baseline deployments of an empty DP: `tp-tibtunnel`, `tp-dp-monitor-agent`,
`provisioner-agent`, `cpdpproxy`, `tp-cp-proxy`, `o11y-service`, `otel-userapp`,
`otel-userapp-metrics`, `jaeger-allinone`. An empty capability list alone does not cause red — other
DPs with zero capabilities (e.g. Control Tower data planes) can be green.

**Fix**
| Option | Action | Trade-off |
|---|---|---|
| **Restart the monitor (recommended)** | `kubectl rollout restart deploy/tp-dp-monitor-agent -n <namespace>` **(mutating)** | A cluster write; DP goes green on the next poll |
| Wait | Re-check `listDataplanes` later | Observed not to clear within a reasonable window |
| Re-provision a capability | via `tibco-provision` | Defeats the purpose of the cleanup |

**Prevention**
- When stripping a data plane that will be kept, expect this red; judge health by tibtunnel +
  core-infra pods, not the aggregate colour, and restart `tp-dp-monitor-agent` instead of waiting.
- First `kubectl` calls timing out right after connecting are often endpoint latency — retry before
  calling it a cluster fault.

---

## 4. Shared-cluster CPU exhaustion from over-reserved requests

**Symptoms**
- Several data planes that share one cluster turn amber/red at the same time; `tibtunnel-connected:
  false` on some of them.
- Capability status: `Deployment does not have minimum availability` / `MinimumReplicasUnavailable`
  with `PodScheduled: Unschedulable` (not CrashLoop, not image pull).
- Some DPs still show **green** capabilities — stale, because their own `tp-tibtunnel` pod is Pending.
- A wave of Pending pods across namespaces, typically shortly after a node scale-down or node recycle.

**Root cause**
The cluster ran out of schedulable CPU **requests** (nodes ~99% requested) after the node count
dropped, with no autoscaler to add capacity. The scheduler counts requests, not usage — and platform
pods reserve far more than they use. Defaults observed in the upstream charts
(`TIBCOSoftware/tp-helm-charts`) versus real usage:

| Chart | default `requests.cpu` | `limits.cpu` | observed use |
|---|---|---|---|
| `flogoprovisioner` | `"2"` | `"4"` | ~1m |
| `bwprovisioner` | `500m` | `"1"` | ~1m |
| `opentelemetry-collector` | `250m` (= limit) | `250m` | ~1m |
| `jaeger` all-in-one | `256m` | `500m` | a few m |

A Pending `tp-tibtunnel` severs CP connectivity, so the CP's view of that DP freezes. Co-tenant DPs
are not independently broken; they share one capacity-starved cluster.

**How to confirm**
```bash
kubectl get pods -A --field-selector status.phase=Pending
kubectl get events -n <namespace> | grep FailedScheduling      # 0/N nodes are available: N Insufficient cpu
kubectl describe nodes | grep -A6 "Allocated resources"        # CPU requests per node
kubectl get nodes -o custom-columns=NAME:.metadata.name,CREATED:.metadata.creationTimestamp   # recently recycled?
kubectl top nodes; kubectl top pods -n <namespace>             # requests ≫ usage?
kubectl get pods -A | grep -iE 'cluster-autoscaler|karpenter'  # any autoscaler?
tp_mcp cp listDataplanes '{}'                                  # which DPs share the symptom; tibtunnel-connected
```

**Fix**
| # | Option | Effect | Trade-off |
|---|---|---|---|
| 1 | **Right-size CPU requests** (low request, keep a generous limit) on over-reserved pods | Addresses the actual cause | Platform-managed — see below; raw `kubectl` edits get reconciled away |
| 2 | Add nodes | Clears Pending immediately | Pays for idle capacity; masks the over-reservation |
| 3 | Enable a cluster autoscaler | Self-heals future churn | Setup effort |
| 4 | Trim the o11y stack on test data planes | Frees some CPU | Loses tracing there |

Where requests can be overridden:
- **DP-infra charts** (`opentelemetry-collector`, `jaeger`, `o11y-service`, `dp-core-infrastructure`)
  are installed by the helm command the CP gives at registration/upgrade → override with your own
  values file.
- **Capability provisioner charts** (`flogoprovisioner`, `bwprovisioner`) are deployed by the
  provisioner-agent when the capability is provisioned → tunable only if the provisioning schema
  exposes a `resources` override (`tp_mcp cp --schema manageCapabilityFlogo`); otherwise it's an
  upstream chart-default change or a request to TIBCO.

**Prevention**
- Run a cluster autoscaler.
- Before provisioning capabilities, check `kubectl describe nodes | grep -A6 "Allocated resources"`;
  if CPU requests are above ~85%, add capacity first.
- Treat `tibtunnel-connected: false` as "CP status is stale" — verify pods directly.

---

## 5. Developer Hub Postgres unschedulable — zonal PV ↔ zone CPU deadlock

**Symptoms**
- DP red: "At least one Capability in DP is running with Errors…" (the CP may truncate the message),
  but `tibtunnel-connected: true` and the other capabilities green.
- TIBCOHUB red: `postgresql: PodScheduled: Unschedulable`; `tibco-developer-hub:
  MinimumReplicasUnavailable`; backend pod stuck `Init:0/2` (init containers `check-db-ready`, then
  `restore-data`). The Hub URL may return an nginx 503.
- The postgres pod has been `Pending` for hours or days.

**Root cause**
The Hub's postgres StatefulSet uses a **zonal RWO block volume** (e.g. AWS EBS `gp2`/`gp3`, Azure
Disk, GCE PD), pinned by PV node affinity to one zone. Every node in that zone is saturated on CPU
*requests*, while the spare CPU sits in other zones the volume cannot use. Without a zone-aware
autoscaler the pod stays Pending forever; the backend blocks on `check-db-ready`, so the capability
and the DP read red.

A node recycle does **not** restore the previous state: zone balance is not preserved, every pod is
rescheduled in a first-fit race that the zone-restricted pod tends to lose, and over-reservation
makes the zone look full while idle (see pattern 4). Node **count** is not the variable — in-zone
schedulable room for a zonal pod is.

**How to confirm**
```bash
kubectl describe pod <postgres-pod> -n <namespace> | grep -A3 FailedScheduling
#   0/N nodes are available: X Insufficient cpu, Y node(s) didn't match PersistentVolume's node affinity
kubectl get pvc -n <namespace>                                  # Bound (a Pending PVC is a different fault)
kubectl get pv <pv-name> -o jsonpath='{.spec.nodeAffinity}'     # → topology.kubernetes.io/zone In [<zone>]
kubectl get nodes -L topology.kubernetes.io/zone
kubectl describe nodes -l topology.kubernetes.io/zone=<zone> | grep -A5 "Allocated resources"
kubectl get pods -A --field-selector spec.nodeName=<node>       # who holds the in-zone reservation
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["STORAGE_CLASS"]}'
#   → capabilities on regional/RWX storage green, capabilities on zonal RWO storage red = strong signal
```
Cluster-total free CPU is meaningless here — say so rather than reporting it.

**Fix**
| # | Option | Effect | Trade-off |
|---|---|---|---|
| 1 | **Free the postgres request (e.g. 200m) on an in-zone node** by evicting one stateless, ReplicaSet-owned pod with no PVC **(mutating)** | postgres schedules in-zone; Hub comes up; no data loss | Tactical — only lasts until the next recycle |
| 2 | **Add a node in that zone** / zone-balanced autoscaler | Durable | Cluster-admin / cloud-side change, cost |
| 3 | Rebuild the volume in another zone (delete the PVC) | Uses existing spare CPU | **Destroys the Hub database** — only if disposable, and only via re-provision, never by hand |
| 4 | Right-size requests of in-zone pods (via provisioning/DP config) | Frees in-zone CPU | Slower; platform-managed |
| 5 | Move Hub postgres to regional storage (new storage RI + re-provision) | Removes the zone pin | Rebuilds the DB; validate postgres on network file storage (latency/locking) first |

Before evicting, verify the target: volumes are only configMaps/secrets/emptyDir (no PVC) and the
owner is a ReplicaSet. The scheduler then binds postgres to the freed slot and the evicted pod lands
on an emptier node.

**Prevention**
- Zone-balanced autoscaling or per-zone node pools — the single durable fix.
- Before provisioning, upgrading or reviving a capability with a zonal RWO PVC (Developer Hub
  postgres, EMS), check free CPU **in the PV's zone**. A helm upgrade recreates StatefulSet pods and
  can strand them the same way.
- Prefer regional storage where the chart allows it.

---

## 6. Zonal-PV deadlock recurrence after a node recycle (Hub 503)

**Symptoms**
- One or more Developer Hubs (possibly on several data planes sharing the cluster) return
  `503 Service Temporarily Unavailable` from **nginx**, with the ingress's own HSTS header → the
  ingress matched but has **no ready endpoints**. This is categorically different from the 404 of
  pattern 1 — don't reopen the ingress-class question.
- Those DPs read red; other capabilities on the same cluster stay green.
- postgres pods Pending for many days; FailedScheduling repeats (`x1000+ over Nd`) with
  `preemption: … No preemption victims found … Preemption is not helpful`.

**Root cause**
Pattern 5 came back because only the tactical fix had been applied. After a node recycle the PV's
zone was left with a single node, fully requested — a large part of it by two replicas of a cluster
controller (e.g. a storage CSI controller requesting 3 × 200m = 600m per replica) **co-located on the
same node for lack of pod anti-affinity** (so they also provide no real HA). Actual cluster CPU usage
was ~1%.

Red herrings seen with this pattern:
- An **upgrade** around the same time — compare pod age with the upgrade and node-creation time; if
  the pods were Pending before the upgrade, it is not the trigger.
- "The storage class no longer provisions" — ruled out when the PVCs are `Bound`.
- Several DPs failing together looks cluster-wide — check whether only the workloads with the zonal
  dependency fail.

**How to confirm**
All checks of pattern 5, plus:
```bash
kubectl get pods -A --field-selector spec.nodeName=<node> \
  -o custom-columns='NS:.metadata.namespace,POD:.metadata.name,CPU_REQ:.spec.containers[*].resources.requests.cpu'
kubectl get deploy <controller> -n kube-system -o jsonpath='{.spec.template.spec.affinity}'   # empty = nothing keeps replicas apart
kubectl get nodes -L topology.kubernetes.io/zone               # nodes per zone; AGE shows a recent recycle
kubectl get pods -n <namespace>                                # AGE of the Pending pods vs upgrade / node age
kubectl top nodes
```

**Fix**
1. **(mutating)** Evict one of the co-located controller replicas (stateless, ReplicaSet-owned, no
   PVC): it is recreated on an idle node, freeing enough in-zone CPU for every stranded postgres pod.
   Expect a brief pause of that controller's control-plane functions; existing volume mounts are
   unaffected. Hubs go 503 → 200; CP status may pass through amber while health catches up.
2. Durable: add pod anti-affinity to that controller **through its addon/helm values** (not by hand),
   add in-zone headroom / a zone-balanced autoscaler, right-size requests (pattern 4).
3. Tear down broken leftover test data planes rather than repairing them (via `tibco-teardown`).

**Prevention**
- Two tactical evictions are the signal to do the durable work.
- Watch **zone topology**, not node count.
- Audit CPU requests platform-wide — every new capability inherits the inflation.
- Alert on Pending pods (e.g. `kube_pod_status_phase{phase="Pending"}` for > 15 min). This needs a
  cluster-side Prometheus: the data-plane observability stack (ObservabilityMcp) has no
  `kube_*`/`node_*`/`container_*` metrics.

---

## 7. Developer Hub `//tibco/hub` after a capability `/update`

**Symptoms**
- Control Plane → **Developer Hub** opens `https://<hub-fqdn>//tibco/hub` → a **blank white page**
  (HTTP 200, nothing renders). Removing the extra slash in the address bar loads the Hub normally.
- The CP shows the Hub and both services green; `curl https://<hub-fqdn>/tibco/hub` → 200. Silent —
  no health check catches it.
- The instance has been through a capability `/update` (e.g. an ingress re-point, patterns 1/2).

**Root cause**
The CP's capability-`/update` path re-renders the whole recipe and writes the Hub's `app.baseUrl`,
`backend.baseUrl` and the CP-stored `tibcoHubBaseAppUrl` with a **doubled path separator**, from
individually clean inputs (`fqdn` without trailing slash, `pathPrefix: /tibco/hub`). The initial
provision path composes the same URL correctly. The value is **stored, not derived**, so it persists
until the instance is re-provisioned. nginx merges the slashes and serves `index.html`, but the
browser keeps `//tibco/hub`, which does not match the SPA's router basename `/tibco/hub` → nothing
renders. (Observed reproducibly on CP 1.18 with chart `tibco-developer-hub` 1.18.x; the exact join
logic is inferred, not visible.) The doubled `backend.baseUrl` may also affect backend-absolute URLs
such as OAuth callbacks — unverified.

**How to confirm**
```bash
tp_api GET "/cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB"
#   compare tibcoHubBaseAppUrl across instances: identical inputs, different output ⇒ the CP wrote it
#   (the DP-scoped instance endpoint and MCP listCapabilityInstances don't return this field)
helm history <release> -n <namespace>
diff <(helm get values <release> -n <namespace> --revision 1) \
     <(helm get values <release> -n <namespace> --revision 2)    # baseUrl changed though not requested
#   redact global.cp.secrets.iat before keeping any of this output
```

**Fix**
| Option | Action | Assessment |
|---|---|---|
| **A** | Ask TIBCO support to fix the `/update` composition and provide a repair path for `tibcoHubBaseAppUrl` | The only non-disruptive fix; no public API writes that field |
| B | Delete and re-provision the Hub **(mutating, destructive)** | Known to clear it; recreates the Hub (and its database) |
| C | Re-run `/update` | **Rejected** — `/update` is the cause |
| D | `helm upgrade` with a corrected `baseUrl` | **Ineffective** — the CP menu reads the CP-stored value, and the next CP deploy reverts it |

Workaround: remove the extra slash in the browser.

**Prevention**
- Treat capability `/update` as a **full recipe re-render**, not a targeted patch. After every
  `/update`, diff `helm get values` against the previous revision and re-check `tibcoHubBaseAppUrl`.
- A CP-generated value that disagrees with its own inputs is a defect even when nothing looks broken
  yet — record it, don't defer it as "cosmetic".

---

## 8. Data-plane unregister fails right after removing EMS

**Symptoms**
- The EMS capability delete succeeds; an unregister started seconds later prints
  `✖ Unregistering the dataplane <data-plane-name>...`. A script that executes tibcop's
  `--onlyPrintScripts` output then fails with `line 1: Deleting: command not found`.
- The data plane is still listed, **red**, with no capabilities; NAMESPACE / STORAGE_CLASS resource
  instances remain.
- On the cluster only `cpdpproxy`, `provisioner-agent` and `tp-tibtunnel` run; `helm list` shows
  `dp-configure-namespace`, `dp-core-infrastructure` and a (re-installed) `tp-dp-license-file-…`
  release.

**Root cause**
*Likely, not proven:* the CP data-plane delete workflow started while the CP was still finishing work
for the removed capability / DP license file. A concurrent recipe push re-installed the license-file
release during teardown, and the delete workflow failed after already removing most infra releases —
leaving the DP registered, red and half-deleted.

Contributing CLI behaviour:
- `tibcop tplatform:unregister-dataplane` prints its failure text on **stdout** and **exits 0**.
- `--onlyPrintScripts` is **not** read-only — it performs the unregister. Executing its stdout as a
  script runs the error message as a command, hiding the real failure.

**How to confirm**
```bash
tibcop tplatform:validate --type=dataplane -n <data-plane-name> -s not-exists --profile "$TP_CLI_PROFILE"   # rc≠0 ⇒ still registered
tp_mcp cp listDataplanes '{"dataPlaneName":["<data-plane-name>"]}'
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"]}'
kubectl logs deploy/provisioner-agent -n <namespace> -c provisioner-agent --tail=300
#   timeline: license-file uninstall → tp-cp-proxy → o11y/otel/jaeger → a new recipe re-installs the
#   license file → tp-dp-monitor-agent uninstall → nothing more
helm list -n <namespace>
```

**Fix** (all **mutating**, via `tibco-teardown`)
1. Fetch the cluster cleanup commands **read-only first** — they are only available while the DP
   still exists: `tibcop tplatform:list-dataplane-commands --name <data-plane-name> --operation delete --json --profile "$TP_CLI_PROFILE"`
   or `tp_api GET "/cp/api/v1/data-planes/<data-plane-id>/commands/delete"`.
2. After a pause, retry the unregister with `--debug` to capture the CP's real error; decide success
   only with `validate -s not-exists`.
3. Still failing → **Force Delete Data Plane** in the CP UI, then run the cleanup `helm uninstall` /
   `kubectl delete ns` commands.
4. Force delete fails too → remove the DP license first (CP UI *Activation*, or
   `tp_api DELETE "/cp/api/v1/data-planes/<data-plane-id>/license"`), then retry.

**Prevention**
- After deleting capabilities (especially EMS on a DP with a license file), wait until
  `list-capability-instances` is empty plus a settle delay (e.g. 60 s) before unregistering.
- Never use a tibcop command's stdout as a script and never trust its exit code for unregister —
  verify with `validate`. In automation, run only whitelisted `helm uninstall …` / `kubectl delete ns …`
  lines as argument arrays (no `eval` / `source`), and retry with a pause.

---

## 9. EMS provisioning fails without activation (504 + tibcop TypeError)

**Symptoms**
- `tibcop tplatform:provision-capability --capability EMS … --debug` shows
  `Error Response "<html>…<h1>504 Gateway Time-out</h1>…</html>"` followed by
  `TypeError: first argument must be a string or instance of Error` — or the CP returns
  `CP-20000 Provisioning capability failed … Failed to provision chart(s)`.
- The data plane stays green; afterwards **no** EMS capability instance exists.
- Namespace events: `tp-msg-gateway-preinstall` Completed, `<ems-name>-preinstall-1`
  `BackoffLimitExceeded`, an uninstall job, `tp-msg-gateway-0` Killing.

**Root cause**
The data plane has **no activation**:
- no `ACTIVATION_SERVER` resource instance (DP-scoped or global) → the rendered `TIBEMS_LICENSE` is
  empty, and
- no DP license file → no `cp-license-file-secret` to mount at `/boot-activation`.

The `msg-ems-tp` pre-install hook then prints `EMS Requires Dataplane Activation to be configured,
Exiting.` and exits 1; the job has `backoffLimit: 0`, helm fails the install, and the CP rolls back
both the EMS and the msg-gateway releases. A freshly registered data plane (especially one
registered via CLI/scripts) has no activation until one is added.

Red herrings:
- **The 504 is a symptom.** The CP's `POST …/capabilities/EMS` is synchronous (msg-gateway install,
  then EMS); the front gateway gives up before the DP reports the hook failure. Even a successful
  install can outlast it — always read back the instance list or the cluster after a 504.
- **The tibcop `TypeError`** is a CLI error-formatter bug on HTML (non-JSON) error bodies (observed
  with tibcop 1.21) — cosmetic.
- **`--ems-use` dropped** (CP 1.22: the EMS provision schema declares only `ems.name` and
  `ems.sizing`) — unrelated, but a CLI-provisioned instance may be named `<ems-name>` rather than
  `<ems-name>-<ems-use>`.
- Fluent Bit `Domain name not found`, a few `tp-dp-monitor-agent` restarts, HPA "no metrics" warnings
  — noise.

**How to confirm**
```bash
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'     # no EMS instance left
kubectl get events -n <namespace> --sort-by=.lastTimestamp | grep -iE 'preinstall|BackoffLimit|uninstall'
kubectl logs deploy/provisioner-agent -n <namespace> -c provisioner-agent --tail=300 | grep -iE 'install failed|pre-install|DELETE /v1/releases'
#   the hook pod log is deleted by the rollback; the hook script survives in the release object the
#   provisioner-agent logs at handlers/release.go (hooks[].manifest)
kubectl get secrets -A --field-selector metadata.name=cp-license-file-secret      # names only — which DPs have a license file
tp_mcp cp listResourceInstances '{"dataPlaneName":["<data-plane-name>"],"resourceType":["ACTIVATION_SERVER"]}'
```

**Fix** (needs an activation artefact only the user has; all **mutating**, via `tibco-provision`)
| # | Option | Trade-off |
|---|---|---|
| **1** | **Upload a DP license file** before provisioning EMS: CP UI *Data Plane → Data Plane configuration → Activation → In-Product Activation* (or *Use Global License File*), or REST `PUT /cp/api/v1/data-planes/<data-plane-id>/license` (multipart, CP 1.19+): `curl -sS -X PUT -H "Authorization: Bearer $PLATFORM_TOKEN" -F "file=@<license-file>.bin" "$PLATFORM_BASE_URL/cp/api/v1/data-planes/<data-plane-id>/license"` | Scriptable via REST; `tibcop` has no license-file command. The CP deploys it as helm release `tp-dp-license-file-<data-plane-id>`, which creates `cp-license-file-secret` |
| 2 | Create a DP-scoped `ACTIVATION_SERVER` RI with a TIBCO Activation Service URL (`tibcop`, or REST `POST /cp/api/v1/data-planes/<data-plane-id>/resources/instances/ACTIVATION_SERVER`) | Needs a reachable activation service |
| 3 | Link a **global** `ACTIVATION_SERVER` RI (`tibcop tplatform:link-resource-instance-to-dataplane --dataplane-name <data-plane-name> --resource-type ACTIVATION_SERVER --resource-instance-id <id>`), or switch the DP to a global license file (UI) | One-time setup for future data planes |

Verify: re-run the EMS provisioning; the pre-install job log prints `Using in-product activation…` or
`Using provided TIBEMS_LICENSE…`; the instance reaches green
(`tibcop tplatform:validate --type capability … --state green`).

**Prevention**
- Activate every data plane that will get EMS (license file or activation-service URL) **before**
  provisioning it. Automation should check for an `ACTIVATION_SERVER` RI or `cp-license-file-secret`
  first, and after a 504 poll `list-capability-instances` for a few minutes before declaring failure.

---

## General lessons across patterns
- **Read the error page's server banner and status.** nginx 404 = no rule for the host on that
  controller (routing/DNS); nginx 503 = rule matched, no ready endpoints (pods/placement).
- **`tibtunnel-connected: false` ⇒ CP status is stale.** Verify pods on the cluster.
- **A red DP with tunnel up and most capabilities green** is a single-capability fault — drill into
  `listCapabilityInstances`.
- **Transient CP `504` / `CP-30000`** on writes are usually backend hiccups — retry and read back
  before blaming them. A 504 on provisioning means "read back", not "failed".
- **`CP-30200`**: an RI linked to a capability can't be edited — create a new RI and re-point.
- **403 `CP-20101` / `CP-20100`** on capability reads = missing Capability Manager role on that DP,
  not an empty DP.
- **Capability `/update` re-renders the full recipe** — diff helm values afterwards.
- **The scheduler counts requests, per zone.** Cluster-total free CPU and `kubectl top` usage are not
  schedulable capacity for a pod with a zonal volume.
- **Platform-managed pods are reconciled** — raw `kubectl` edits to their resources get reverted;
  change them through provisioning / DP configuration values.
- **Cloud LB IPs rotate and external-dns lags** — re-`dig` LB hostnames before `--resolve` tests and
  allow propagation time after an ingress change.
