<!--
  TIBCO Platform RCA report template.
  Copy to ./tibco-rca-reports/<YYYY-MM-DD>-<short-slug>.md in the user's workspace (or a folder the
  user names) — never into the skill folder. Replace every <placeholder>.
  Reports usually contain environment names (CP host, data planes, namespaces, hostnames, ids):
  do not commit them to public repositories. Redact tokens, passwords, tibtunnel keys and
  `global.cp.secrets.iat` from all pasted output.
-->
# RCA — <short title>

| | |
|---|---|
| **Date** | <YYYY-MM-DD> |
| **Reported by** | <reporter> |
| **Control Plane** | <your-cp-host> (CP version <x.y.z>) |
| **Data plane** | <data-plane-name> (`<data-plane-id>`) |
| **Capability / resource** | <capability> (`<capability-instance-id>`) |
| **Namespace** | <namespace> |
| **Severity** | <user-facing outage / degraded / cosmetic> |
| **Status** | <resolved / mitigated / open> |
| **Known pattern** | <pattern name from references/known-failure-patterns.md, or "new"> |

## Symptom
<What the user saw, verbatim. URL, exact error + which server emitted it, CP error code, when it started,
what changed recently.>

## Investigation
<Layer-by-layer bisection. For each step: the check, the command, the trimmed output (secrets
redacted), and what it ruled in/out. Include the side-by-side working-path comparison.>

## Root cause
<One sentence: cause + mechanism, separated from the symptom. Then a short paragraph of detail.
Mark which parts are proven and which are inferred.>

**Contributing / red-herring factors:** <transient errors, stale caches, etc. — and why they were NOT the cause.>

## Fix
<What was done (or proposed). The options table with the chosen one marked. Exact steps taken.>

| # | Option | Effect | Trade-off | Verdict |
|---|--------|--------|-----------|---------|
| 1 | <option> | <effect> | <trade-off> | <recommended / rejected> |

## Verification
<End-to-end proof the symptom is gone: the same path that failed now succeeds. Commands + output.>

## Skill updates
<Any skill whose guidance this root cause contradicts, and the proposed (or applied) edit. A proposed
new entry for known-failure-patterns.md, if this is a new reusable failure mode. "None" if not applicable.>

## Prevention / follow-ups
<Durable rule to avoid recurrence; any monitoring/alerts or open items.>
