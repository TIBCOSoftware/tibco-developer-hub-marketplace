---
name: tibco-deploy-on-prem
description: Install TIBCO Platform (TP) on-prem — Control Plane plus an optional auto-provisioned Data Plane — to the current local Kubernetes cluster (Docker Desktop, kind, minikube, k3s/k3d, MicroK8s, OpenShift) using the headless installer from the public TIBCOSoftware/platform-provisioner repo and the production container registry. Use when asked to "deploy tp", "install tp", "deploy tibco platform", "install tibco platform on-prem", "set up a local TIBCO Platform", or to troubleshoot a stalled platform-provisioner on-prem install.
---

# Deploy TIBCO Platform On-Prem

## Overview
Install TIBCO Platform to the default Kubernetes cluster using the public `TIBCOSoftware/platform-provisioner` repo with production registry. No GitHub token required.

## Execution Steps

When this skill is invoked, follow these steps **in order**. Run the commands in a shell. For
credentials or multi-line input, do **not** use a multiple-choice / form-style question — print
what's needed and wait for the user to reply in chat.

Ask the user before any state-changing step (helm installs, `kubectl` changes, the installer run)
and show them the active kubectl context in that confirmation.

> If your agent runs commands in a sandbox, network access to the local Kubernetes API
> (`dial tcp 127.0.0.1:<port>: operation not permitted`), the Helm chart repo and the container
> registries may be blocked — ask the user to allow `kubectl`, `helm` and the installer to run
> outside the sandbox (or run them themselves).

### Step 1: Check Kubernetes context

Run `kubectl config current-context` and `kubectl get nodes` to show the current cluster. Auto-detect `TP_K8S_CLUSTER_TYPE_CODE` from the context name:

| Context contains | Code | Type |
|-----------------|------|------|
| `k3s` / `k3d` | 1 | k3s |
| `openshift` / `ocp` | 2 | OpenShift |
| `docker-desktop` | 3 | Docker Desktop |
| `minikube` | 4 | minikube |
| `kind` | 5 | kind |
| `microk8s` | 6 | MicroK8s |

If the context doesn't match any pattern, ask the user to select the cluster type. Also set `TP_K8S_INGRESS_TYPE_CODE` — **ask** if they want nginx (1), traefik (2), or nginx gateway fabric (3). Default is `2` (traefik).

### Step 2: Select TP version

Resolve the **latest stable versions** from the public `TIBCOSoftware/tp-helm-charts` repo automatically. First add the Helm repo, then query for each chart filtering out pre-release versions:

```bash
helm repo add tp-public https://tibcosoftware.github.io/tp-helm-charts 2>/dev/null
helm repo update tp-public

for chart in tibco-cp-base tibco-cp-bw tibco-cp-flogo tibco-cp-devhub tibco-cp-messaging tibco-cp-hawk tibco-cp-addon-eventprocessing tibco-cp-ai-agent; do
  ver=$(helm search repo "tp-public/${chart}" --versions -o json | \
    yq -r '.[].version' | grep -vE '(-|\.)(alpha|beta|rc|dev)' | sort -V | tail -1)
  echo "${chart}: ${ver:-(not found)}"
done
```

Map the resolved versions to `GUI_CP_PLATFORM_*` variables:

| Variable | Chart name |
|----------|-----------|
| `GUI_CP_PLATFORM_TIBCO_CP_BASE_VERSION` | `tibco-cp-base` |
| `GUI_CP_PLATFORM_INTEGRATION_BW_VERSION` | `tibco-cp-bw` |
| `GUI_CP_PLATFORM_INTEGRATION_FLOGO_VERSION` | `tibco-cp-flogo` |
| `GUI_CP_PLATFORM_TIBCOHUB_VERSION` | `tibco-cp-devhub` |
| `GUI_CP_PLATFORM_MESSAGING_VERSION` | `tibco-cp-messaging` |
| `GUI_CP_PLATFORM_HAWK_VERSION` | `tibco-cp-hawk` |
| `GUI_CP_PLATFORM_EVENTPROCESSING_VERSION` | `tibco-cp-addon-eventprocessing` |
| `GUI_CP_PLATFORM_AI_AGENT_VERSION` | `tibco-cp-ai-agent` |

> **Observed with the 1.19 chart line:** `tibco-cp-ai-agent` had **no chart published** in
> `tp-public` (the `helm search` returns zero versions) and `tibco-cp-addon-eventprocessing` topped
> out at **1.17.0** while the rest were at 1.19.x. When a chart resolves to `(not found)`, **omit its
> `GUI_CP_PLATFORM_*` variable entirely** and let the install script use its own default — do not
> pass an empty string.

Show the resolved versions and tell the user: "These latest stable versions will be used. If you want custom versions, paste them now as `VAR=value` lines. Otherwise, type `ok` to continue." Don't use a multiple-choice question here — wait for chat input.

### Step 3: Collect credentials

Required:
1. `GUI_TP_LICENSE_FILE_PATH` — Full (absolute) path to the `.bin` license file
2. `GUI_CP_CONTAINER_REGISTRY_USERNAME` — JFrog registry username
3. `GUI_CP_CONTAINER_REGISTRY_PASSWORD` — JFrog registry password

**Check what is already set before prompting** — often nothing needs to be pasted. The credentials
may already be exported in the user's environment or kept in their `tibco-platform.env`, which is
loaded by the connection helper of the `tibco-platform-connect` skill:
```bash
source <skills-dir>/tibco-platform-connect/scripts/preflight.sh   # loads tibco-platform.env if present
# warnings about PLATFORM_BASE_URL / PLATFORM_TOKEN are expected here — no Control Plane exists yet
[ -n "${GUI_TP_LICENSE_FILE_PATH:-}" ]           && echo "license file:      $GUI_TP_LICENSE_FILE_PATH" || echo "license file:      MISSING"
[ -n "${GUI_CP_CONTAINER_REGISTRY_USERNAME:-}" ] && echo "registry username: set"                     || echo "registry username: MISSING"
[ -n "${GUI_CP_CONTAINER_REGISTRY_PASSWORD:-}" ] && echo "registry password: set"                     || echo "registry password: MISSING"
```
**Never echo the password** — report it only as `set` / `MISSING`.

For anything missing, print the list of needed variables and wait for the user to reply in chat as
`VAR=value` lines. Recommend that they put the password in their `tibco-platform.env` (or export it
in their own terminal) rather than pasting it into the chat; if they do paste it, never repeat it
back.

After receiving, **validate** that the license file exists using `test -f`. If it doesn't exist, report the error and ask again.

### Step 4: Feature flags

Print the following and tell the user to paste overrides as `VAR=value` lines, or type `ok` to use
defaults. Don't use a multiple-choice question here.

```
The following feature flags control what gets installed. Defaults shown below.
To change any, paste the variable(s) as VAR=value lines. Type "ok" to use defaults.

GUI_TP_AUTO_ACTIVE_USER=true
GUI_TP_AUTO_ENABLE_DP=true
GUI_TP_AUTO_ENABLE_CONFIG_O11Y=true
GUI_TP_AUTO_ENABLE_FLOGO=true
GUI_TP_AUTO_ENABLE_BWCE=true
GUI_TP_AUTO_ENABLE_BW5CE=false
GUI_TP_AUTO_ENABLE_TIBCOHUB=false
GUI_TP_AUTO_ENABLE_EMS=false
GUI_TP_AUTO_ENABLE_BMDP=false
GUI_TP_AUTO_IS_ENABLE_RVDM=true
GUI_TP_AUTO_IS_ENABLE_EMSDM=true
GUI_TP_AUTO_IS_ENABLE_BW6DM=true
GUI_TP_AUTO_ENABLE_O11Y_WIDGET=true
GUI_TP_AUTO_ENABLE_E2E_TEST=false
GUI_TP_AUTO_USE_CLI=true
```

The variable names keep the platform's capability IDs: `GUI_TP_AUTO_ENABLE_BWCE` provisions the
**BW6** capability, `GUI_TP_AUTO_ENABLE_BW5CE` the **BW5** capability, and
`GUI_TP_AUTO_ENABLE_TIBCOHUB` **TIBCO Developer Hub** on the auto-provisioned data plane.

If user sets `GUI_TP_AUTO_ENABLE_DP=false`, all DP-related flags are ignored (CP-only install).

### Step 5: Check prerequisites

Run a check for required tools: `docker`, `helm`, `kubectl`, `yq`, `mkcert`. Report which are OK and which are missing. If any are missing, stop and tell the user what to install.

### Step 6: Confirm and run

Show a summary of all collected settings, then ask the user to confirm before proceeding:
- Cluster context and type
- TP version
- License file path
- Registry URL and username (mask password with `****`)
- Feature flags (only non-default values)
- Domain (`TP_TOP_DOMAIN`, default: `tp.localhost`)

After confirmation, run the installation. It takes a long time (tens of minutes up to an hour or
more), so run it in the background if your agent supports that, otherwise tell the user to run it in
their own terminal. The command downloads the script from the public repo and runs it.

If the credentials are already in the environment (Step 3), do **not** re-type them into the
command — keep the password out of the transcript and just export the existing variables
(`export GUI_TP_LICENSE_FILE_PATH GUI_CP_CONTAINER_REGISTRY_USERNAME GUI_CP_CONTAINER_REGISTRY_PASSWORD`),
then drop those three lines from the block below:

```bash
export GUI_TP_LICENSE_FILE_PATH="..." \
  GUI_CP_CONTAINER_REGISTRY_USERNAME="..." \
  GUI_CP_CONTAINER_REGISTRY_PASSWORD="..." \
  TP_K8S_CLUSTER_TYPE_CODE="..." \
  TP_K8S_INGRESS_TYPE_CODE="..." \
  GUI_CP_STORAGE_CLASS="nfs" \
  GUI_TP_AI_ENABLE_O11Y_MCP_SERVER="false" \
  GUI_TP_AUTO_STORAGE_CLASS="nfs" \
  GUI_CP_PLATFORM_TIBCO_CP_BASE_VERSION="..." \
  GUI_CP_PLATFORM_INTEGRATION_BW_VERSION="..." \
  GUI_CP_PLATFORM_INTEGRATION_FLOGO_VERSION="..." \
  GUI_CP_PLATFORM_TIBCOHUB_VERSION="..." \
  GUI_CP_PLATFORM_MESSAGING_VERSION="..." \
  GUI_CP_PLATFORM_HAWK_VERSION="..." \
  GUI_CP_PLATFORM_EVENTPROCESSING_VERSION="..." \
  GUI_CP_PLATFORM_AI_AGENT_VERSION="..." \
  GUI_TP_AUTO_ACTIVE_USER="..." \
  GUI_TP_AUTO_ENABLE_DP="..." \
  GUI_TP_AUTO_ENABLE_CONFIG_O11Y="..." \
  GUI_TP_AUTO_ENABLE_FLOGO="..." \
  GUI_TP_AUTO_ENABLE_BWCE="..." \
  GUI_TP_AUTO_ENABLE_BW5CE="..." \
  GUI_TP_AUTO_ENABLE_TIBCOHUB="..." \
  GUI_TP_AUTO_ENABLE_EMS="..." \
  GUI_TP_AUTO_ENABLE_BMDP="..." \
  GUI_TP_AUTO_IS_ENABLE_RVDM="..." \
  GUI_TP_AUTO_IS_ENABLE_EMSDM="..." \
  GUI_TP_AUTO_IS_ENABLE_BW6DM="..." \
  GUI_TP_AUTO_ENABLE_O11Y_WIDGET="..." \
  GUI_TP_AUTO_ENABLE_E2E_TEST="..." \
  GUI_TP_AUTO_USE_CLI="..." \
  TP_AUTOMATION_SCRIPT_OPTIONS="1" && \
mkdir -p tp && \
 curl -fsSL -o tp/tp-install-on-prem.sh \
   "https://raw.githubusercontent.com/TIBCOSoftware/platform-provisioner/main/docs/recipes/k8s/on-prem/scripts/headless/tp-install-on-prem.sh" && \
chmod +x tp/tp-install-on-prem.sh && \
cd tp && ./tp-install-on-prem.sh 2>&1 | tee install.log
```

Tell the user the deployment is running in the background (check progress with
`tail -n 30 tp/install.log`), or — if they are running it in their own terminal — ask them to tell
you when it finishes.

### Step 7: Save log and show summary

After the installation completes:

1. Check for report files: `ls ./tp/report/`
2. Read the file `./tp/report/report.txt` and display its content
3. Also run verification commands:
   ```bash
   kubectl get pods -A | grep -E "tp-|tibco-|ingress"
   kubectl get ingress -A
   ```
4. Extract and show the actual `CP Login URL` from `report.txt` — do NOT hardcode the URL. Only show it when `report.txt` exists:
   ```bash
   grep "CP Login URL" ./tp/report/report.txt
   ```

## Prerequisites
- Kubernetes cluster running and set as default context (`kubectl config current-context`)
- `docker`, `helm`, `kubectl`, `yq` (v4), `mkcert` installed

### Gotchas
- **License path must be absolute.** The script `cd`s into `./tp/` before running, so a relative
  `GUI_TP_LICENSE_FILE_PATH` (e.g. `./licenses/tp.bin`) resolves against the wrong directory.
  Always expand it to an absolute path before exporting.
- **Credentials may already be set.** They may be exported in the user's environment or kept in
  their `tibco-platform.env` (loaded by
  `source <skills-dir>/tibco-platform-connect/scripts/preflight.sh`). Check
  `GUI_TP_LICENSE_FILE_PATH` / `GUI_CP_CONTAINER_REGISTRY_USERNAME` /
  `GUI_CP_CONTAINER_REGISTRY_PASSWORD` before prompting — often nothing needs to be pasted. Make sure
  they are **exported** in the same shell that runs the installer (a variable set without `export`
  is not inherited by the script). Never echo the password.
- **A command sandbox blocks the local Kubernetes API** (`dial tcp 127.0.0.1:<port>: operation not
  permitted`) and the chart/registry hosts. If your agent runs commands in a sandbox, ask the user to
  allow `kubectl`, `helm repo`, and the install script itself to run outside the sandbox (or run them
  themselves).
- **`mkcert` is the prerequisite most often missing** on macOS — `brew install mkcert`. Note that
  `mkcert -install` **cannot complete from the agent's non-interactive shell**: creating the CA works,
  but adding it to the macOS system trust store shells out to `sudo security add-trusted-cert`, which
  needs a real terminal (`sudo: a terminal is required to read the password`). The install still
  succeeds with an untrusted CA — only browser trust for the CP URL is affected — so run
  `brew install mkcert` and `mkcert -install`, then ask the user to run `mkcert -install` in their
  own terminal for the trust step.
- **Chart versions are not all in lockstep.** Asking for "1.19" resolves to `1.19.0` for
  `tibco-cp-base`/`-bw`/`-flogo`/`-devhub` but `1.19.23` for `tibco-cp-messaging`/`-hawk`, and
  `tibco-cp-addon-eventprocessing` has no 1.19 line at all. Resolve each chart independently rather
  than applying one version string across the board, and tell the user which charts lag.

## Folder Structure

The script downloads into a `./tp/` directory:

```
./tp/
  tp-install-on-prem.sh      # downloaded from public GitHub
  generate-recipe.sh          # downloaded by tp-install-on-prem.sh
  adjust-recipe.sh            # downloaded by tp-install-on-prem.sh
  adjust-ingress.sh           # downloaded by tp-install-on-prem.sh
  update-recipe-tokens.sh     # downloaded by tp-install-on-prem.sh
  run.sh                      # downloaded by tp-install-on-prem.sh
  01-tp-on-prem.yaml          # generated recipe (3rd-party infra)
  02-tp-cp-on-prem.yaml       # generated recipe (Control Plane)
  03-tp-adjust-dns.yaml       # generated recipe (DNS adjustment)
  04-tp-adjust-resource.yaml  # generated recipe (resource cleanup)
  05-tp-auto-deploy-dp.yaml   # generated recipe (Data Plane / subscriptions)
  06-tp-o11y-stack.yaml       # generated recipe (O11y stack)
  07-tp-bw5-stack.yaml        # generated recipe (BW5 stack)
  tp-cert.pem                 # generated TLS cert
  tp-key.pem                  # generated TLS key
  report/                     # installation report
    report.txt                # summary report
```

## Configuration

Key environment variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `TP_TOP_DOMAIN` | `tp.localhost` | Top-level domain for TP. Verified against the installer (`TP_TOP_DOMAIN:-"tp.localhost"`); the CP lands on `cp1-my.${TP_TOP_DOMAIN}` and the generated cert covers `*.${TP_TOP_DOMAIN}`, `*.cp1-my.…` and `*.cp1-tunnel.…` |
| `TP_K8S_CLUSTER_TYPE_CODE` | (auto detect) | 1=k3s, 2=OpenShift, 3=Docker Desktop, 4=minikube, 5=kind, 6=MicroK8s |
| `TP_K8S_INGRESS_TYPE_CODE` | `2` | 1=nginx, 2=traefik, 3=nginx gateway fabric |
| `TP_AUTOMATION_SCRIPT_OPTIONS` | `1` | run.sh choice: 1=full, 2=3rd-party, 3=CP, 4=DP, 5=O11y, 8=BW5 |
| `GUI_CP_CONTAINER_REGISTRY` | `csgprduswrepoedge.jfrog.io` | Container registry URL |
| `GUI_CP_CONTAINER_REGISTRY_REPOSITORY` | `tibco-platform-docker-prod` | Registry repository |
| `GUI_CP_CONTAINER_REGISTRY_USERNAME` | (required) | Registry username |
| `GUI_CP_CONTAINER_REGISTRY_PASSWORD` | (required) | Registry password |
| `GUI_TP_LICENSE_FILE_PATH` | (required) | Path to .bin license file |
| `GUI_CP_STORAGE_CLASS` | `hostpath` (**set to `nfs`**) | Storage class for the CP. The default is RWO-only and **cannot** satisfy `control-plane-pvc`'s ReadWriteMany — see Troubleshooting. |
| `GUI_TP_AUTO_STORAGE_CLASS` | `hostpath` (**set to `nfs`**) | Same for the auto-provisioned data plane. |

## Troubleshooting

### Check installation report
The script generates a report in `./tp/report/report.txt`.

### CP stuck: ~20 pods `Pending`, jobs `DeadlineExceeded`, `secret ... not found`
**The single most likely cause of a stalled CP install.** The generated
`02-tp-cp-on-prem.yaml` sets `GUI_CP_STORAGE_CLASS: "hostpath"` (line ~103), but `control-plane-pvc`
requests **ReadWriteMany** and `hostpath` (rancher.io/local-path) is **RWO-only**:
```
ProvisioningFailed: failed to provision volume with StorageClass "hostpath":
  NodePath only supports ReadWriteOnce and ReadWriteOncePod (1.22+) access modes
```
~20 CP pods mount that PVC, so the whole Control Plane sits `Pending`. The recipe only validates that
the storage class **exists** (line ~367), never that it supports the requested access mode — so it
fails silently at provision time. Diagnose with `kubectl -n cp1-ns describe pvc control-plane-pvc`.

Cascading symptoms that are **not** separate faults — do not chase them:
- Jobs (`tp-cp-core-security-certs`, …) go `Failed` / `DeadlineExceeded` because their pods never start.
- Pods that *do* have images fail `CreateContainerConfigError: secret "pengine-postgres-credential"
  not found`, because the secret is created by one of those blocked jobs.

**Fix — set the RWX-capable class before deploying.** The installer deploys `nfs-server-provisioner`
precisely for this, giving an `nfs` class. NFS serves RWO too, so it is strictly safer:
```bash
export GUI_CP_STORAGE_CLASS="nfs"        # 02-tp-cp-on-prem.yaml — CP
export GUI_TP_AUTO_STORAGE_CLASS="nfs"   # 05-tp-auto-deploy-dp.yaml — DP has the same latent issue
```
Leave `01-tp-on-prem.yaml` on `hostpath` — its volumes are RWO and bind correctly.

With `nfs` set, `control-plane-pvc` binds **RWX** immediately and the CP pods proceed straight to
`ContainerCreating`/`Running` — confirmed end-to-end on Docker Desktop.

If the recipes are already generated, edit those two lines and re-run. **Do not hand-patch the PVC
while `helm --wait` is running** — `storageClassName` is immutable, so it means delete + recreate, and
helm reads the claim in that gap and aborts the release with `persistentvolumeclaims
"control-plane-pvc" not found`. Recover with:
```bash
helm uninstall platform-base -n cp1-ns --wait
# fix GUI_CP_STORAGE_CLASS in 02-tp-cp-on-prem.yaml, then
./run.sh 1     # idempotent; already-deployed 3rd-party releases are skipped fast
```

### `tibco-cp-bw` fails (Apple Silicon / arm64)
**Observed on CP 1.19.0 / arm64.** The release times out at its `--timeout 1h`, but the timeout is
the *symptom*. Four **`tci-bw-adapter-*`** images (`adadb`, `adfiles`, `adr3`, `adtuxedo`) publish
manifest lists containing **amd64 only**, so they can never be pulled on an arm64 node:
```
docker pull …/tci-bw-adapter-adr3:7.3.2.v39.1-tci-2.0
# Error: no matching manifest for linux/arm64/v8 in the manifest list entries
```
Note containerd reports these misleadingly as `unexpected EOF`, the *same* message as the generic
slow-pull problem — only `docker pull` (or a manifest inspect) reveals the real reason. Check
architecture before assuming a pull is merely slow:
```bash
docker manifest inspect <img> | python3 -c "import json,sys; d=json.load(sys.stdin); print(sorted({m['platform']['architecture'] for m in d.get('manifests',[])}))"
```
The ~75 `tci-bw-plugin-*` images are **single-manifest** (no platform negotiation) and pull normally —
only the four adapters are hard-blocked.

Those adapters are pulled by `tp-cp-bw5ce-utilities-adapters-extract-job`, i.e. by the **BW5**
(`BW5CE`) utilities. Disabling the BW5 utilities therefore removes the only impossible images. Two
independent recipe bugs make that harder than it looks:

1. **A separate variable controls it.** `GUI_CP_INSTALL_PLATFORM_INTEGRATION_BW5CE_UTILITIES`
   (line ~156) defaults to `true` and is **not** governed by `GUI_TP_AUTO_ENABLE_BW5CE`. Setting the
   latter to `false` does nothing here.
2. **The helm condition is quoted** (line ~693): `enabled: "${CP_INSTALL_PLATFORM_INTEGRATION_BW5CE_UTILITIES}"`
   renders the *string* `"false"`, which helm cannot evaluate — hence
   `Condition path 'bw5ce-utilities.enabled' ... returned non-bool value`, and the subchart installs
   regardless of the value. **Remove the quotes** or the flag is inert.

```bash
export GUI_CP_INSTALL_PLATFORM_INTEGRATION_BW5CE_UTILITIES="false"
# and in 02-tp-cp-on-prem.yaml, unquote both …_BWCE_UTILITIES and …_BW5CE_UTILITIES conditions
```

The CP does **not** depend on `tibco-cp-bw` — the UI is fully usable while this release is `failed`,
and `./run.sh 1` retries a failed release cleanly with no uninstall.

### Login succeeds but the CP returns 401 "User having email:'…' does not exist"
The user reaches the IdP, can log in and even change their password, then lands on
`/tsc/error/401` showing their own name/email. **Authentication worked; authorization did not** —
the identity exists in the IdP but the Control Plane has no account for it.

Cause: **`05-tp-auto-deploy-dp.yaml` never ran.** It creates the subscription and provisions/activates
the admin user. A failure earlier in `run.sh 1` (most often `tibco-cp-bw`) prints `Failed to deploy CP.`
and **aborts the whole chain**, so recipes 03–07 are silently skipped — the CP comes up perfectly
usable-looking but with no accounts at all.

Confirm from the database before touching anything (postgres lives in `tibco-ext`; note the tables
are in a schema **named after the database**, not `public`, so qualify them or you get
`relation "v2_users" does not exist`):
```bash
PGPW=$(kubectl -n tibco-ext get secret postgresql -o jsonpath='{.data.postgres-password}' | base64 -d)
kubectl -n tibco-ext exec postgresql-0 -- env PGPASSWORD="$PGPW" psql -U postgres -d cp1_tscutdb \
  -c "SELECT email, firstname FROM cp1_tscutdb.v2_users;" \
  -c "SELECT count(*) FROM cp1_tscutdb.v2_accounts;" \
  -c "SELECT count(*) FROM cp1_tscutdb.v2_subscriptions;"
```
Only `tp-cp-system-user@cloud.com` with 0 accounts / 0 subscriptions confirms this diagnosis. There
is no data to lose in that state.

Fix: run just the subscription step — `./run.sh 4` (option 4 = deploy CP subscription). It does not
need the BW capability.

**Password gotcha:** that step drives a *browser login* as `CP_ADMIN_EMAIL` / `CP_ADMIN_PASSWORD`
(recipe lines ~202-203). If the user already changed the admin password at the forced-change prompt,
the recipe defaults are stale and the step fails to authenticate — pass the current password via
`GUI_CP_ADMIN_PASSWORD` rather than editing the recipe. The IdP identity itself is a key-value row
`/users/<email>` in `cp1_defaultidpdb.data`.

**Password gotcha, in detail.** The IdP store is a key-value table: keys are
`/users/<email>`, `/sessions/<id>`, `/services/tibco-controlplane`. The user row is JSON with
`hashed_password` (80 chars — do not try to forge it), `isActive`, and `linkExpiryTime`. An identity
created by an *uncompleted* signup shows **`isActive: false`**, which is a second reason for the 401.

**Do NOT delete the `/users/<email>` row to "reset" the admin (learned the hard way).**
The `active-user` task in recipe 05 **authenticates as that user before it does anything** — with the
identity gone it fails every retry with:
```
[ERROR] Step 1 /init failed: 401 {"errorCode":"ATMOSPHERE-11004","errorMsg":"User doesn't exists"}
```
Recipe 05 activates and provisions an identity that must already exist; it does not create it. And
restarting `tp-cp-identity-provider` / `tp-identity-management` does **not** re-seed it — the identity
is created by a **helm hook during the `platform-base` install**.

So, when the admin password has been changed, prefer in order:
1. **Pass the current password** — `GUI_CP_ADMIN_PASSWORD='<current-admin-password>' ./run.sh 4`.
   No deletion, no re-install. This is the right answer almost always. (Have the user run it in their
   own terminal, or export the variable there, so the password doesn't land in the agent transcript.)
2. If the identity really must be reset: back up the rows, delete `/users/%` + `/sessions/%`, then
   **re-run `./run.sh 3` first** (recreates the admin via the platform-base bootstrap with the recipe
   password) and only then `./run.sh 4`. Deleting without step 3 leaves the CP with no way in.

   `./run.sh 3` recreates the identity **and** comes back with `isActive: true`, which is healthier
   than the half-finished-signup state. Two practical notes: the `platform-base` upgrade itself takes
   only ~2 min once images are cached, but **option 3 then continues into `tibco-cp-bw`** (up to an
   hour) — kill it once `platform-base` reports `STATUS: deployed` if you only need the identity. And
   the provisioner container has a **fixed name** (`provisioner-pipeline-task`), so two `run.sh`
   invocations cannot overlap; stop the running one (`docker rm -f provisioner-pipeline-task`) before
   starting the next.
```bash
PGPW=$(kubectl -n tibco-ext get secret postgresql -o jsonpath='{.data.postgres-password}' | base64 -d)
kubectl -n tibco-ext exec postgresql-0 -- env PGPASSWORD="$PGPW" psql -U postgres -d cp1_defaultidpdb \
  -tAc "SELECT key||E'\t'||value FROM cp1_defaultidpdb.data;" > idp-backup.tsv && chmod 600 idp-backup.tsv
```
Leave `/services/tibco-controlplane` alone. Your agent's safety / permission checks may refuse a raw
`DELETE` against the database — hand the command to the user to run rather than routing around it.

**Port 443 conflict.** Recipe 05 starts a `kubectl port-forward --address 0.0.0.0 … 443:443` sidecar
so its Playwright browser can reach the CP. On Docker Desktop, Traefik already owns 443, so it
crash-loops with `bind: address already in use`. This is **noisy but not fatal** — Traefik serves the
same hostnames, so the browser still gets through (the run reached the activation step). Do not free
port 443; that would break the CP URLs. If it ever does block, point `GUI_TP_AUTO_LOGIN_URL` /
`GUI_TP_AUTO_ADMIN_URL` at the ingress instead.

### Getting the CP URL before `report.txt` exists
`report/report.txt` is only written at the very end, but the CP is usable as soon as
`platform-base` is `deployed` — capability charts (BW/Flogo) and recipes 03–07 are not
prerequisites for logging in. Derive the URL from the recipe instead of waiting or guessing:
`CP_SERVICE_DNS_DOMAIN = ${CP_INSTANCE_ID}-my.${CP_DNS_DOMAIN}` → with the defaults
(`cp1` + `tp.localhost`) that is `cp1-my.tp.localhost`, and the `router` ingress serves `*.` of it.

**The tenant CP URL contains the subscription host prefix** — do not hand out a bare
`cp.<domain>` guess. `05-tp-auto-deploy-dp.yaml` provisions a subscription named by
`GUI_DP_HOST_PREFIX` (default `cp-sub1`) with user `GUI_DP_USER_EMAIL` (default
`cp-sub1@tibco.com`), and prints the real URL as `CP Login URL:`. Until that recipe runs there is
**no tenant URL at all**, because there is no subscription.

With the installer defaults:

| What | URL | Login |
|------|-----|-------|
| Control Plane (tenant) | `https://cp-sub1.cp1-my.tp.localhost/cp/login` | `cp-sub1@tibco.com` / the recipe default password (`DP_USER_PASSWORD`, set from `GUI_DP_USER_PASSWORD`, in the generated recipe) |
| Admin UI | `https://admin.cp1-my.tp.localhost/admin/login` | `cp-test@tibco.com` / the recipe default password (`CP_ADMIN_PASSWORD`, set from `GUI_CP_ADMIN_PASSWORD`, in the generated recipe) |

The user is forced to change the default password on first login. Point them at the variable in the
generated recipe rather than printing the password.

`https://cp.cp1-my.tp.localhost/` also returns 200 (the router answers the wildcard), which makes it
a **convincing wrong answer** — it is not the tenant entry point. Read the subscription URL from the
recipe output or from `automation/cp-iat` (`sub_url`), or derive it as
`https://${GUI_DP_HOST_PREFIX}.${CP_INSTANCE_ID}-my.${CP_DNS_DOMAIN}/cp/login`. Confirm reachability with
`curl -sS -k -o /dev/null -w '%{http_code}' https://cp.cp1-my.tp.localhost/`.
`*.localhost` resolves to 127.0.0.1 on macOS and Traefik binds 80/443, so no hosts-file edit is
needed — but expect a cert warning until the user runs `mkcert -install` in their own terminal.

### The shell running `run.sh` died — is the install lost?
No. Each recipe runs inside a detached docker container named **`provisioner-pipeline-task`**, which
keeps going after the wrapping shell is killed. Check before doing anything drastic:
```bash
docker ps --format '{{.Names}} {{.Status}}' | grep provisioner
docker logs --tail 20 provisioner-pipeline-task
```
If it is still `Up`, let it finish — starting a second `run.sh` now collides on the helm release.
Wait for it to exit, then re-run `./run.sh 1` to pick up the remaining steps (already-deployed
releases re-apply in seconds):
```bash
while docker ps --format '{{.Names}}' | grep -q '^provisioner-pipeline-task$'; do sleep 10; done
export PIPELINE_CONTAINER_TTY="-i"; ./run.sh 1
```
An occasional empty `helm list -A` right after such a kill is a transient API glitch — re-run it
before concluding anything was lost.

### `rosetta error: failed to open elf at /lib64/ld-linux-x86-64.so.2` (Apple Silicon)
**Observed on CP 1.19.0 / arm64.** The `cp-o11y-mcp-server:754` image publishes a
`linux/arm64` manifest entry that actually contains **x86-64 binaries**. The `o11y-mcp-server`
container in the `o11y-service` pod therefore crashloops forever on Apple Silicon, and because
`helm --wait` blocks on pod readiness, it stalls the whole `platform-base` install until timeout.

Confirm it is the image and not the cluster — this reproduces with no Kubernetes involved:
```bash
docker run --rm --platform linux/arm64 \
  csgprduswrepoedge.jfrog.io/tibco-platform-docker-prod/cp-o11y-mcp-server:754
```
If that prints the same rosetta error, no amount of re-pulling or side-loading will help. Note the
sibling `cp-mcp-server` (web-server pod) is a **different image and works fine** — disable only the
o11y one.

Fix before deploying — it is an optional AI component:
```bash
export GUI_TP_AI_ENABLE_O11Y_MCP_SERVER="false"   # line ~65 of 02-tp-cp-on-prem.yaml
```
To rescue an install already blocked on it, drop the container from the live deployment so
`helm --wait` can finish (index 1 = the mcp sidecar; verify first with
`kubectl -n cp1-ns get deploy o11y-service -o jsonpath='{.spec.template.spec.containers[*].name}'`):
```bash
kubectl -n cp1-ns patch deployment o11y-service --type=json \
  -p='[{"op":"remove","path":"/spec/template/spec/containers/1"}]'
```
**Caveat:** the helm release manifest still contains the container, so a later `helm upgrade` of
`platform-base` reintroduces it. Only the recipe change is durable.

### Slow image pulls: `short read: expected N bytes but got 0: unexpected EOF`
Not an auth failure — a truncated transfer. Confirm with a host-side `docker pull` of the same image:
if that works (it does), the registry and credentials are healthy. containerd is **self-healing**
here — it retries and eventually succeeds — but at roughly **5 minutes per image**, which can blow
the `activeDeadlineSeconds` on CP jobs.

To skip the wait, side-load through Docker (seconds per image) — the kubelet picks them up on its
next backoff retry, since every CP container is `imagePullPolicy: IfNotPresent`. The node container
below, `desktop-control-plane`, is Docker Desktop's built-in cluster node; adjust for kind/minikube
(e.g. `kind-control-plane`, or use `kind load docker-image` / `minikube image load`):
```bash
# collect the images that are actually stuck
kubectl -n cp1-ns get events --field-selector reason=Failed \
  -o custom-columns=MSG:.message --no-headers |
  grep -oE 'csgprduswrepoedge\.jfrog\.io/[^" ]+' | sed 's/"$//' | sort -u > stuck-images.txt

while read -r img; do
  docker pull -q "$img" >/dev/null
  docker save "$img" | docker exec -i desktop-control-plane ctr -n k8s.io images import -
done < stuck-images.txt
```
**Omit `--all-platforms` on `ctr images import`.** With it, every import fails silently — a
`docker save` archive contains only the host platform's layers, so the multi-platform import finds
nothing. Verify a load landed with
`docker exec desktop-control-plane crictl images | grep <name>`.

### `./run.sh: No such file or directory` (after recipes generate fine)
`tp-install-on-prem.sh` downloads five helper scripts from `raw.githubusercontent.com` but only
error-checks the **first** (`generate-recipe.sh`). If a later one — typically `run.sh` (line ~394) —
gets an **HTTP 429** rate-limit, the script continues silently and dies at the very end. Look for a
lone `curl: (56) The requested URL returned error: 429` at the **top** of the output.

Fix without regenerating anything — the recipes, certs and tokens are already correct:
```bash
cd tp
curl -fsSL -o run.sh "https://raw.githubusercontent.com/TIBCOSoftware/platform-provisioner/refs/heads/main/docs/recipes/automation/on-prem/run.sh"
chmod u+x run.sh
./run.sh 1
```
`run.sh` is self-contained (it sets `CURRENT_PATH`, the report mount, and its own pipeline images),
so it can be re-run standalone. Note the installer exits **0 regardless**, because its last stage is
piped into `tee` — never trust the exit code, always read the output.

### `cannot attach stdin to a TTY-enabled container because stdin is not a terminal`
`platform-provisioner.sh` runs `docker run -it`, which fails when there is no TTY (i.e. every
non-interactive/agent shell). It honours an override — set it before calling `run.sh`:
```bash
export PIPELINE_CONTAINER_TTY="-i"   # must be non-empty; "" falls back to the "-it" default
```

### `docker: Error response from daemon: error from registry: denied` on ghcr.io
The provisioner images are **public**, so this is almost always a **stale/revoked credential** cached
for `ghcr.io` that Docker attaches instead of pulling anonymously. Confirm before deleting anything:
```bash
# 1. Is it only ghcr.io? (Docker Hub still works, and other public ghcr images fail too)
docker pull ghcr.io/oras-project/oras:v1.2.0
# 2. Is the registry actually fine anonymously? -> expect HTTP 200
TOKEN=$(curl -fsSL "https://ghcr.io/token?scope=repository:tibcosoftware/platform-provisioner/platform-provisioner:pull&service=ghcr.io" | yq -r .token)
curl -sS -o /dev/null -w "%{http_code}\n" -H "Authorization: Bearer $TOKEN" \
  https://ghcr.io/v2/tibcosoftware/platform-provisioner/platform-provisioner/manifests/1.7.0-on-prem
# 3. Is the stored credential dead? -> 401 from GitHub means revoked, safe to drop
CRED=$(echo ghcr.io | docker-credential-desktop get); S=$(echo "$CRED" | yq -r .Secret)
curl -sS -o /dev/null -w "%{http_code}\n" -H "Authorization: Bearer $S" https://api.github.com/user
```
If (2) is 200 and (3) is 401, run `docker logout ghcr.io` and re-pull. **Verify step 3 first** — a
still-valid token is the user's to keep; `docker logout` deletes the secret from the keychain
irreversibly. Note `docker --config <empty-dir> pull` does **not** bypass this: Docker Desktop's
daemon supplies the credential itself, so an "anonymous" retry fails identically and is not evidence
that credentials are innocent.

### mkcert not installed
```bash
# Linux
curl -JLO "https://dl.filippo.io/mkcert/latest?for=linux/amd64"
chmod +x mkcert-v*-linux-amd64
sudo mv mkcert-v*-linux-amd64 /usr/local/bin/mkcert

# macOS
brew install mkcert
```

### Registry auth issues
Ensure `GUI_CP_CONTAINER_REGISTRY_USERNAME` and `GUI_CP_CONTAINER_REGISTRY_PASSWORD` are set for pulling TP images.

## Clean Up

Destructive — confirm with the user and show the kubectl context first.

```bash
helm list -A | grep -E "tp-|tibco-"
kubectl delete namespace tp-system tibco-system 2>/dev/null
rm -rf ./tp/
```
