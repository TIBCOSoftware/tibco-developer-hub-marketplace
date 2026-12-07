---
name: tibco-observability
description: Monitor and analyze TIBCO Platform apps (BW6, Flogo, BW5 Containers) via the Observability MCP server — app health analysis, metrics queries (CPU/memory/errors/latency), threshold-violation detection, performance-degradation checks, charts, and dashboards. Use when the user asks about app health/performance, metrics, why an app is slow or using too much CPU/memory, errors, or wants a chart/dashboard. Read/monitor focused; needs no Kubernetes access.
---

# TIBCO Observability

Wraps `ObservabilityMcp` (`/o11y/mcp` under `$PLATFORM_BASE_URL`). Uses the Control Plane metrics
backend — **no Kubernetes access required**. App and data-plane identifiers can be names or ids
(auto-resolved by the server).

> 📖 **Docs reference** — for metric/dashboard concepts and what each signal means, consult the
> [[tibco-platform-docs]] skill: *Observability in TIBCO Control Plane* and *Monitoring*. Match the
> topic in that skill's chapter index.

## How to call (hybrid)
Connection setup (Control Plane URL + token) is handled by the `tibco-platform-connect` skill. If your
agent has the `ObservabilityMcp` server connected natively, call the tool of the same name with the
same JSON arguments (e.g. Claude Code exposes it as `mcp__ObservabilityMcp__analyze_application`).
Otherwise use `tp_mcp` in a shell:
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh
tp_mcp o11y <tool> '<json-args>'          # server "o11y"
tp_mcp o11y --list                        # all tools on the server
tp_mcp o11y --schema analyze_application   # inspect a tool's schema
```
Native tools are available only if the user connected the MCP servers in their agent (see
`tibco-platform-connect`); `tp_mcp` works everywhere. Most analysis tools wrap their parameters in a
`request` object — see examples below.

## Common tasks

**1. App health analysis** (`analyze_application`) — one-call CPU/memory/errors/latency + health score + recommendations:
```bash
tp_mcp o11y analyze_application '{"request":{"app_id":"<app name or id>","app_type":"bwce","data_plane":"<data-plane-name or id>","time_range":"1h"}}'
```
`app_type` ∈ `bwce|flogo|bw5ce` (`bwce` = BW6 apps, `bw5ce` = BW5 Containers apps); `time_range` ∈
`1h|6h|1d|7d|30d`; omit `data_plane` to span all permitted planes.

**2. Find threshold violations** (`detect_violations`) — apps exceeding CPU/memory/exec-time/request-rate limits:
```bash
tp_mcp o11y detect_violations '{"request":{ ... }}'   # use --schema detect_violations for exact fields
```

**3. Performance degradation over time** (`detect_performance_degradation`) — period-over-period via PromQL offset.

**4. Custom metric queries** (`query_metrics`) — shortcuts or custom PromQL with validation. Inspect with `--schema query_metrics`.

**5. List available metrics**
```bash
tp_mcp o11y metrics_list_all '{}'
tp_mcp o11y metrics_list_by_capability '{"capability":"BWCE"}'   # capability ID: BWCE (BW6) / FLOGO / BW5CE
```

**6. Charts** (rendered server-side, returned as image data — prefer `chart_render`):
```bash
tp_mcp o11y chart_render '{"metric":"k8s_container_cpu_limit_utilization_ratio","app_id":"<app>","capability":"bwce","time_window":"1h","chart_type":"line"}'
```
`chart_dashboard` builds multi-panel comparisons; `chart_before_after` / `chart_violations` for specific cases.

**7. Dashboards** (persisted platform dashboards): `dashboard_create`, `dashboard_get`, `dashboard_add_card`, `dashboard_delete`.

## Workflow guidance
- If the user names an app, start with `analyze_application` for the summary + health score, then
  drill into `query_metrics`/`chart_render` for specifics.
- If the user asks "what's unhealthy across the platform", use `detect_violations` first.
- Discover valid metric names with `metrics_list_by_capability` before building a custom query/chart.
- Report the health score, the top contributing metric, and any server recommendations concisely.

## What the o11y backend does *not* cover
- **No infrastructure / Kubernetes metrics.** `query_metrics` accepts raw `custom_promql`, but
  `kube_*`, `container_*` and `node_*` series all return `result: []` — the data-plane observability
  stack carries **app/capability metrics only**. It is **not** a substitute for `kubectl` when
  diagnosing pod scheduling (`Pending` pods), PVCs, node capacity or restarts — use the
  `tibco-kubernetes-inspect` skill for that (it needs cluster access).
- Consequently, an alert such as "pod `Pending` for more than 15 minutes"
  (`kube_pod_status_phase{phase="Pending"}`) needs a **cluster-side** Prometheus/monitoring stack; it
  cannot be built on `ObservabilityMcp`.
- Data-plane/capability *status* (green/amber/red, tibtunnel connectivity) comes from the Control
  Plane, not from o11y — use `tibco-platform-overview` (`listDataplanes` / `listCapabilityInstances`).

## Notes
- Read-only by default. `dashboard_create/add_card/delete` change state — confirm with the user
  (show the target Control Plane host from `$PLATFORM_BASE_URL`) before creating/deleting dashboards.
- Never print `PLATFORM_TOKEN`. To find app/data-plane names, the `tibco-platform-overview` skill
  (`listApps`/`listDataplanes`) can help.
- For a root-cause investigation that spans more than metrics (routing, DNS/TLS, cluster placement),
  hand over to the `tibco-root-cause-analysis` skill.
