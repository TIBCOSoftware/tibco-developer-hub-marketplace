# tibco-deploy-on-prem — Deploy TIBCO Platform On-Prem

Agent skill to deploy TIBCO Platform (TP) on-prem to a Kubernetes cluster using the public `TIBCOSoftware/platform-provisioner` repo with the production JFrog registry. It works with any AI agent that supports Agent Skills.

## Quick Start

1. Make sure your Kubernetes cluster is running and set as the default context
2. Have your JFrog registry credentials and `.bin` license file ready — ideally already exported in your
   shell or stored in your `tibco-platform.env` (see the `tibco-platform-connect` skill), so you don't
   have to paste the password into the chat
3. Ask your agent to "deploy TIBCO Platform on-prem", or invoke the `tibco-deploy-on-prem` skill

The skill will:
- **Auto-detect** the cluster type (Docker Desktop, minikube, kind, k3s, OpenShift, MicroK8s)
- **Resolve latest stable chart versions** from the public `TIBCOSoftware/tp-helm-charts` Helm repo (filtering out alpha/beta/rc pre-releases)
- **Collect credentials** — license file path, JFrog registry username and password (reuses values already set in your environment or `tibco-platform.env`; never echoes the password)
- **Configure feature flags** — BW6, BW5, Flogo, TIBCO Developer Hub, Data Plane, O11y, etc.
- **Run the headless installer** in the background with progress monitoring (or hand you the command to run in your own terminal if your agent can't run long background jobs)

## Prerequisites

- Kubernetes cluster running (`kubectl config current-context`)
- `docker`, `helm`, `kubectl`, `yq` (v4), `mkcert` installed
- JFrog registry credentials (`GUI_CP_CONTAINER_REGISTRY_USERNAME`, `GUI_CP_CONTAINER_REGISTRY_PASSWORD`)
- TIBCO Platform license file (`.bin`)

## How It Works

1. Downloads `tp-install-on-prem.sh` from the public [TIBCOSoftware/platform-provisioner](https://github.com/TIBCOSoftware/platform-provisioner) repo
2. The script generates provisioning recipes and runs them via the platform-provisioner Docker image
3. Installs 3rd-party infra (cert-manager, traefik, PostgreSQL, NFS), then Control Plane charts, then optionally Data Plane and O11y

## Version Resolution

Chart versions are resolved dynamically at runtime using `helm search repo` against the public Helm repo:

```bash
helm repo add tp-public https://tibcosoftware.github.io/tp-helm-charts
helm search repo "tp-public/<chart>" --versions -o json | \
  yq -r '.[].version' | grep -vE '(-|\.)(alpha|beta|rc|dev)' | sort -V | tail -1
```

Charts resolved: `tibco-cp-base`, `tibco-cp-bw`, `tibco-cp-flogo`, `tibco-cp-devhub`, `tibco-cp-messaging`, `tibco-cp-hawk`, `tibco-cp-addon-eventprocessing`, `tibco-cp-ai-agent`.

### Officially Released Versions

#### 1.15.0 component versions

| Variable | Version |
|----------|---------|
| `GUI_CP_PLATFORM_TIBCO_CP_BASE_VERSION` | `1.15.0` |
| `GUI_CP_PLATFORM_INTEGRATION_BW_VERSION` | `1.15.0` |
| `GUI_CP_PLATFORM_INTEGRATION_FLOGO_VERSION` | `1.15.0` |
| `GUI_CP_PLATFORM_TIBCOHUB_VERSION` | `1.15.0` |
| `GUI_CP_PLATFORM_MESSAGING_VERSION` | `1.15.31` |
| `GUI_CP_PLATFORM_HAWK_VERSION` | `1.15.31` |
| `GUI_CP_PLATFORM_EVENTPROCESSING_VERSION` | `1.15.0` |
| `GUI_CP_PLATFORM_AI_AGENT_VERSION` | `~1.16.0-0` |

#### 1.14.0 component versions

| Variable | Version |
|----------|---------|
| `GUI_CP_PLATFORM_TIBCO_CP_BASE_VERSION` | `1.14.0` |
| `GUI_CP_PLATFORM_INTEGRATION_BW_VERSION` | `1.14.0` |
| `GUI_CP_PLATFORM_INTEGRATION_FLOGO_VERSION` | `1.14.0` |
| `GUI_CP_PLATFORM_TIBCOHUB_VERSION` | `1.14.0` |
| `GUI_CP_PLATFORM_MESSAGING_VERSION` | `1.13.15` |
| `GUI_CP_PLATFORM_HAWK_VERSION` | `1.14.4` |
| `GUI_CP_PLATFORM_EVENTPROCESSING_VERSION` | `1.12.0` |
| `GUI_CP_PLATFORM_AI_AGENT_VERSION` | `~1.14.0-0` |

## Configuration

| Variable | Default | Description |
|----------|---------|-------------|
| `TP_TOP_DOMAIN` | `tp.localhost` | Top-level domain for TP (the CP lands on `cp1-my.${TP_TOP_DOMAIN}`) |
| `TP_K8S_CLUSTER_TYPE_CODE` | (auto-detect) | 1=k3s, 2=OpenShift, 3=Docker Desktop, 4=minikube, 5=kind, 6=MicroK8s |
| `TP_K8S_INGRESS_TYPE_CODE` | `2` | 1=nginx, 2=traefik, 3=nginx gateway fabric |
| `GUI_CP_CONTAINER_REGISTRY` | `csgprduswrepoedge.jfrog.io` | Production container registry |
| `GUI_CP_CONTAINER_REGISTRY_REPOSITORY` | `tibco-platform-docker-prod` | Registry repository path |

## Clean Up

```bash
helm list -A | grep -E "tp-|tibco-"
kubectl delete namespace tp-system tibco-system 2>/dev/null
rm -rf ./tp/
```
