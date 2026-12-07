---
name: tibco-root-cause-analysis
description: Investigate the ROOT CAUSE of a TIBCO Platform issue (capability/app unreachable, 404/502/503/504, red data plane, pod crashloop or Pending, ingress/DNS/TLS faults, provisioning or unregister failures) and write a structured RCA report into the user's workspace. Read-only diagnosis by default — isolates the failing layer (app → routing/ingress → load balancer → DNS → CP/infra), matches known failure patterns, distinguishes the true root cause from the symptom, proposes fixes, and records skill-guidance gaps. Use when the user asks "why is X broken / failing / 404ing", "investigate", "root cause", or "RCA".
---

# TIBCO Platform Root Cause Analysis

Methodical, **read-only-by-default** diagnostic skill. The goal is to find the *real* cause of an
issue (not just the surface symptom), prove it, propose the fix, and **write a report** into the
user's workspace (see Step 5). Applying the fix is a separate, explicit step — hand it to
`tibco-provision`, `tibco-upgrade`, or `tibco-teardown`, or do it only after the user confirms.

> 📖 **Docs reference** — to confirm intended behaviour while diagnosing, consult the
> [[tibco-platform-docs]] skill: *Setting up Kubernetes Infrastructure*, *Managing Data Planes*,
> *Observability in TIBCO Control Plane*, *Monitoring*, and *Security Guide* (ingress/TLS/network
> policies). Match the topic in that skill's chapter index.

> 🧭 **Known failure patterns** — `references/known-failure-patterns.md` (next to this file) holds
> distilled, reusable patterns from past investigations (Developer Hub 404/503/TLS/`//` URL, red DP
> after capability delete, CPU over-reservation, zonal-PV ↔ zone-CPU deadlock, unregister failures,
> EMS without activation). Check it in Step 1 — many symptoms match an existing pattern, which gives
> you the confirming commands and the fix directly.

## Operating principles
- **Read-only until proven.** Diagnosis uses reads (`tp_mcp ... list*`, `tp_api GET`, `curl GET`,
  `kubectl get`, `dig`, `openssl s_client`). Do **not** change anything to "see if it helps" —
  confirm the cause first, then propose.
- **Symptom ≠ root cause.** A 404 from nginx is a symptom; "the capability's ingress is on a class
  the DNS doesn't route to" is the cause. Keep asking "but *why*" until the answer is actionable.
- **Isolate by layer, top-down or bottom-up.** Most platform issues live in one of five layers
  (below). Bisect: prove which layers are healthy, and the fault is in the first one that isn't.
- **Prove it.** Every conclusion needs evidence — a status field, an HTTP code, a resolved IP, a pod
  state. Reproduce the symptom and reproduce the *working* path side-by-side.
- **Close the loop.** When the root cause is wrong or missing guidance in a skill (e.g. a default
  that doesn't fit this cluster), say so in the report's "Skill updates" section (see Step 6).

## The five layers (bisect these)
| # | Layer | Healthy looks like | Tools |
|---|-------|--------------------|-------|
| 5 | **App / capability** | pods Running+Ready; CP service status green | `tp_mcp cp listCapabilityInstances`, `kubectl get pods`, `kubectl logs` |
| 4 | **In-cluster routing (ingress object)** | ingress exists, right class, right path/rewrite, backend svc+port correct; TLS cert matches the host | `kubectl get ingress -o yaml`, `kubectl get svc`, `kubectl get ingressclass`, `openssl s_client` |
| 3 | **Load balancer** | the class's controller has a cloud/external load balancer; ingress `status.loadBalancer` populated | `kubectl get ingress -o jsonpath=.status.loadBalancer`, `kubectl get svc -A \| grep LoadBalancer` |
| 2 | **DNS** | host resolves to the *correct* load balancer's current IPs (external-dns, if used, syncs from ingress status) | `dig +short <host>`, `dig +short <lb-hostname>` |
| 1 | **CP / data-plane infra** | DP green, tibtunnel-connected, infra pods healthy, cluster has schedulable capacity | `tp_mcp cp listDataplanes`, `kubectl get pods -A`, `kubectl describe nodes` |

## Step 0 — Preflight & capture the symptom
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads PLATFORM_* + tp_mcp / tp_api / tp_kube_check
```
If the connection isn't configured (no `PLATFORM_BASE_URL` / `PLATFORM_TOKEN`, or no kubeconfig for
cluster checks), see the `tibco-platform-connect` skill. If your agent has the MCP servers connected
natively, call the tool of the same name with the same JSON arguments (e.g. Claude Code exposes
`mcp__ControlPlaneMcp__listDataplanes`); otherwise use `tp_mcp` as shown here.

Record verbatim from the user: the **URL / resource**, the **exact error** (HTTP code + which server
emitted it — nginx vs traefik vs app error pages differ; CP error codes such as `CP-30000`), when it
started, and what changed recently (upgrade, `/update`, node recycle, capability delete…).
Pin the **data plane + capability + namespace** (`tp_mcp cp listDataplanes '{}'`).

## Step 1 — Match known patterns, reproduce, and find the working counterpart
First skim the index of `references/known-failure-patterns.md`; if a pattern's symptoms match, run its
*How to confirm* checks — but still prove it with evidence, don't assume.

Reproduce the failure non-destructively, and — crucially — find a path that *works* to compare:
```bash
H="<host>"
curl -sk -D - "https://$H/<path>" 2>&1 | grep -iE '^HTTP|^server:|404|503|nginx|traefik' | head
# Compare against a sibling capability on the same DP that works (e.g. Flogo if the Hub is broken).
```
The **server banner on the error page** is the single biggest clue: an `nginx` 404 for a host whose
capability is registered on `traefik` (or vice-versa) means the request is hitting the wrong
controller → a class/DNS mismatch, not an app outage. An `nginx` **503** means the right ingress
matched but has **no ready endpoints** → the fault is in the pods (layer 5/1), not in routing.

## Step 2 — Bisect the layers
Work the table above until one layer fails. The highest-leverage checks for routing issues:

**App alive? (layer 5)** — if the CP service status is green, the app is up; the fault is below it.
```bash
tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'   # per-service status
```
A `403 CP-20101 / CP-20100` ("You don't have Capability Manager permission for this Data Plane") means
the token lacks a role on that DP — not that the DP is empty. Fall back to `listDataplanes`'
`capabilities[]` and the cluster.

**Which load balancer does the ingress actually use vs where DNS points? (layers 2–4)** — the classic split.
Run `tp_kube_check` first and confirm the context is the data-plane cluster (if your agent runs
commands in a sandbox, cluster/network access may be blocked — ask the user to allow the command to
run outside the sandbox, or to run it themselves):
```bash
kubectl get ingress -n <namespace> -o wide                                 # CLASS + ADDRESS (LB) per host
kubectl get ingress <ingress> -n <namespace> -o jsonpath='{.spec.ingressClassName}{"\n"}{.status.loadBalancer.ingress}'
dig +short <host>                                                          # what the browser resolves to
dig +short <the-ingress-class-lb-hostname>                                 # the class's real LB IPs
```
If `dig <host>` ≠ the LB IPs of the class the capability is registered on → **DNS/class mismatch**.
Prove it by hitting each LB directly with the Host header (bypasses DNS):
```bash
curl -sk -o /dev/null -w "%{http_code}\n" --resolve "$H:443:<LB_IP>" "https://$H/<path>"
```
A 200 via one LB and 404 via the other is the smoking gun. (Cloud LB IPs rotate — always re-`dig` the
LB hostname for *current* IPs before testing; a timeout usually means a stale IP, not a real fault.)

**TLS "insecure" / `curl: (60)`? (layer 4)** — check the served certificate's SAN against the host:
```bash
openssl s_client -connect "$H:443" -servername "$H" </dev/null 2>/dev/null | openssl x509 -noout -subject -dates -ext subjectAltName
curl -s -o /dev/null -w "http=%{http_code} ssl_verify=%{ssl_verify_result}\n" "https://$H/<path>"   # 0 = trusted
```

**Pending / unschedulable pods? (layer 1)** — follow the `Pending` sequence in the
`tibco-kubernetes-inspect` skill (scheduler verdict → PVC/PV zone → in-zone node capacity → requests
vs usage). The ObservabilityMcp backend has no `kube_*`/`node_*` metrics, so this needs `kubectl`.

**What does the CP think the capability is?** The subscription-scoped endpoint returns the CP-stored
URL and the rendered helm values the CP ships to the data plane (redact `global.cp.secrets.iat` before
pasting anything):
```bash
tp_api GET "/cp/api/v1/capabilities/instances?capabilityId=<CAPABILITY_ID>"   # e.g. TIBCOHUB → tibcoHubBaseAppUrl, concreteRecipe
```
The DP-scoped instance endpoint and MCP `listCapabilityInstances` return neither field. Comparing
instances with identical inputs but different rendered output tells a **CP code-path** problem apart
from a **data** problem.

## Step 3 — Name the root cause
State it in one sentence, mechanism included, separating cause from symptom. Note any contributing
factors (e.g. transient CP `504`/`CP-30000` write errors are usually backend hiccups, not the cause —
say so explicitly so they don't muddy the report). Mark clearly which parts are **proven** and which
are **inferred**.

## Step 4 — Propose fixes (don't apply yet)
Give the options as a table with trade-offs and a recommendation. Prefer the fix that aligns the
resource with how *this* cluster already behaves (e.g. match the working siblings) over changing
shared infra/DNS. Applying the fix is the relevant skill's job; if the user says go, drive it through
`tibco-provision` / `tibco-upgrade` / `tibco-teardown` and **re-verify** end-to-end (Step 1 path).

## Step 5 — Write the report
Reports are **never** written inside the skill folder (the skill may be installed read-only, e.g. in
`~/.agents/skills`). Write to the user's current workspace:

```
./tibco-rca-reports/<YYYY-MM-DD>-<short-slug>.md      # or a folder the user names
```
Create the folder if needed, and base the report on `<skills-dir>/tibco-root-cause-analysis/reports/_TEMPLATE.md`
(read it and copy its structure). Fill every section; embed the actual evidence (commands + trimmed
output, secrets redacted). If the case matches a pattern in `references/known-failure-patterns.md`,
name it. End with a **Skill updates** section listing any skill whose guidance the root cause
contradicts (see Step 6).

Reports usually contain environment names (CP host, data planes, namespaces, hostnames, ids) —
**remind the user not to commit them to public repositories** (suggest adding `tibco-rca-reports/`
to `.gitignore` if the workspace is a git repo).

## Step 6 — Close the loop on the skills
If the root cause was (or could have been) prevented by better skill guidance, record the proposed
change in the report's **Skill updates** section. If the user maintains their own editable copy of the
skill library, offer to make the edit there (after confirmation); otherwise suggest it to the library
maintainers. If the case is a new, reusable failure mode, propose a new entry for
`references/known-failure-patterns.md` in the same generic format (no environment names). Example:
a skill recommending `traefik` for the Developer Hub on a cluster whose DNS only routes to the nginx
load balancer → "give the Hub the same ingress class as its working siblings" (pattern *Developer
Hub nginx 404*). A good RCA leaves the library smarter.

## Guardrails
- **Read-only by default.** No `kubectl apply/delete/rollout restart`, no `provision*`, no
  `manageIngressController` writes, no `tp_api PUT/POST/DELETE` during diagnosis. Propose; apply only
  on explicit confirmation, via the owning skill, after showing the target CP host
  (`$PLATFORM_BASE_URL`), data plane and kubectl context.
- **Never print the token or secrets.** Redact bearer tokens, registry passwords, tibtunnel keys,
  `global.cp.secrets.iat`, and secret values out of any command output you paste into the report.
- **One data plane / capability in scope** — don't wander into other DPs (respect any session pin).
- **Evidence or it didn't happen.** No conclusion without a command + output that proves it.
- **Distinguish transient from causal.** CP `504` / `CP-30000 internal error` on writes are often
  flaky-backend noise; verify by retry/read-back before blaming them.
- **A 504 on capability provisioning: look at the DP side.** The CP's provision POST waits for the
  helm installs on the DP, so the gateway can time out while the real error is a failed helm hook.
  Check the DP namespace events (`*-preinstall` jobs, `BackoffLimitExceeded`) and the
  provisioner-agent log (`install failed …`). Hook pod logs are often deleted by the rollback. The
  hook script survives in the release object the provisioner-agent logs at `handlers/release.go`
  (`hooks[].manifest`). See pattern *EMS provisioning fails without activation* in
  `references/known-failure-patterns.md`.
- **Treat CP-generated values that disagree with their inputs as defects**, even if nothing is visibly
  broken yet (pattern *Developer Hub `//` baseUrl after `/update`*).
