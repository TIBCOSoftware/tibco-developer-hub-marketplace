# TIBCO Platform — Cheat Sheet (CP 1.22.0)

_Curated quick-reference. For detail, load the relevant `chapters/<slug>.md`._
_Facts below are from the CP 1.22.0 docs + the Platform APIs 1.22 specs; re-check them
on the next doc drop (this block is hand-maintained in `scripts/extract_docs.py`)._

## Capability IDs
| ID | Capability |
|----|------------|
| `FLOGO` | Integration — Flogo |
| `BWCE` | BusinessWorks 6 (Containers) |
| `BW5CE` | BusinessWorks 5 (Containers) |
| `TIBCOHUB` | TIBCO Developer Hub |
| `EMS` | Enterprise Message Service (needs an **activation URL** on the DP before provisioning) |
| `AS` | ActiveSpaces (provisionable since 1.19; ActiveSpaces 5.2.0) |
| `HAWKCONSOLE`, `BWADAPTER` | Control Tower INFRA components, installed on demand (1.22) |

Also in 1.22: the **EMS MCP** capability (needs an EMS capability ≥ 1.21), **TESSA™** (the
TIBCO Enterprise Smart System Agent; OpenAI or Amazon Bedrock) and **MCP Hub** (Preview).

## Data-plane provisioning order
1. Register the data plane (helm: `dp-configure-namespace` + `dp-core-infrastructure`).
2. Create resource instances: a **storage class** and an **ingress controller**
   (EMS also needs the DP's activation server URL configured first).
3. Provision the capability (infra components deploy into the cluster).

## Version compatibility (1.22 migration notes)
- Upgrade the **Control Plane first**, then the data plane (infrastructure components), then
  each capability.
- From 1.18 on, capability version X.Y needs data plane infra ≥ X.Y **and** CP ≥ X.Y
  (Flogo, BW5CE, BW6, Developer Hub, EMS, ActiveSpaces).
- EMS capability upgrades are limited to n-2 versions (e.g. 1.10.0 → 1.12.0).

## Ingress (1.22)
NGINX Ingress Controller support was **removed from TIBCO Operated Control Plane**, and TIBCO
no longer officially supports or recommends it for CP / data planes. It is still selectable as
an ingress-controller type for self-managed setups. Traefik, HAProxy and the Traefik Gateway
API implementation remain supported.

## tibcop CLI essentials
| Action | Command |
|--------|---------|
| Initialize / authenticate a profile | `tibcop initialize` (alias `tibcop init`) |
| Log in (existing profile) | `tibcop login --profile <name>` |
| Register a k8s data plane (print scripts) | `tibcop tplatform:register-k8s-dataplane --onlyPrintScripts` |
| Register a Control Tower data plane | `tibcop tplatform:register-control-tower-dataplane` |

## New in CP 1.22 (vs 1.21)
- Infrastructure-component **recipe customization** (CPU/memory/storage YAML editor per DP).
- On-demand install of Control Tower infra components (Hawk Console, BW Adapter).
- **Application Operator** permission: start/stop/restart/scale apps and edit env vars, but not
  delete them; can be namespace-scoped.
- Download application logs (History as text/CSV, real-time as text) from the UI.
- BW5 on-prem via Control Tower: REST under `/cp/bw5/v1/ct` + read-only BW MCP tools.
- BW5CE/BW6: *Instance Count* and *App Status* alert categories. BW5CE gets Hawk method API.
- Flogo: `password` type for engine variables; connector supplements in `build-tp-deployment` ZIPs.
