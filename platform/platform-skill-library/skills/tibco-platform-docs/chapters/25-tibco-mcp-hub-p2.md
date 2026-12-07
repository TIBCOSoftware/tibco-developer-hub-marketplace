# TIBCO MCP Hub (Part 2)

## Installing TIBCO MCP Hub

TIBCO MCP Hub runs in the Control Plane. You install it by deploying the tibco-cp-mcp-hub chart into the namespace where your Control Plane runs, and then enabling MCP Hub in the TIBCO Control Plane UI. 

You do not install MCP gateways on a Data Plane with Helm. After MCP Hub is installed, you deploy gateways to a Data Plane from the MCP Hub UI, and the Control Plane provisions them for you. A Helm installation of the tp-mcp-gateway chart is needed only for a standalone gateway that runs outside a Data Plane. 

Before you begin 

- Helm 3 and kubectl are configured to access the Control Plane cluster. 

- Your Control Plane runs tibco-cp-base 1.19.0 or later. Earlier versions do not have the setting that shows MCP Hub in the TIBCO Control Plane UI. 

- If you are using a custom container registry, the MCP Hub images are pushed to it. See Pushing Images to Custom Container Registry . 

- Your registry credentials are available in the Control Plane namespace, either as an existing image pull Secret or as the registry username and password that you used for tibco-cp-base . If you installed the Control Plane with a registry username and password, tibco-cp-base has already created an image pull Secret named tibco-container-registry-credentials in the Control Plane namespace. 

Procedure 
- Add the TIBCO Platform Helm repository, or update it if you already added it. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts 
helm repo update tibco-platform 

- Get the values of your Control Plane installation. MCP Hub must use the same instance ID, service account, and container registry as the Control Plane. 

Copy 
helm list -n <cp-namespace> 
helm get values <cp-base-release> -n <cp-namespace> -o yaml 

Replace <cp-base-release> with the name of the release whose chart is tibco-cp-base . The release name is chosen at installation time and can differ from the chart name. 

Note the values of global.tibco.controlPlaneInstanceId , global.tibco.serviceAccount , and the global.tibco.containerRegistry block. 

- Create a values file named mcp-hub-values.yaml with the values from the previous step. Use either secret , or username and password , for the registry credentials. If the Control Plane was installed with a registry username or password, tibco-cp-base has already created a pull Secret named tibco-container-registry-credentials in the Control Plane namespace. If tibco-cp-base created the tibco-container-registry-credentials Secret, set secret: tibco-container-registry-credentials instead of copying the registry password into the file. 

Copy 
global: 
tibco: 
controlPlaneInstanceId: <cp-instance-id> 
serviceAccount: <cp-service-account> 
containerRegistry: 
url: <your-registry-host> 
repository: <your-registry-repository> 
secret: <your-pull-secret-name> 
# Or, instead of secret: 
# username: <registry-username> 
# password: <registry-password> 
mcpHub: 
platformGateway: 
enabled: false 

To review all the values that the chart supports, run: 

Copy 
helm show values tibco-platform/tibco-cp-mcp-hub --version 1.22.0 

Note: The tibco-cp-mcp-hub chart reads the registry and the pull secret only from global.tibco.containerRegistry . It ignores global.cp.containerRegistry.url and global.imagePullSecrets . If you set only those keys, the install succeeds, but the image names have no registry and the pods fail with ImagePullBackOff . 

Note: Always declare global.tibco.mcpHub.platformGateway.enabled , even when it is false . If the key is missing, for example when you upgrade from earlier version with --reuse-values , the chart stops with an error that asks you to set it. 

- Install the tibco-cp-mcp-hub chart into the Control Plane namespace. 

Copy 
helm upgrade --install tibco-cp-mcp-hub tibco-platform/tibco-cp-mcp-hub \ 
--version 1.22.0 \ 
--namespace <cp-namespace> \ 
-f mcp-hub-values.yaml 

Note: On the first installation, the chart generates the encryption key of MCP Hub in the Secret tp-cp-mcp-hub-webserver-encryption-key . MCP Hub uses this key to encrypt the credentials that it stores in the Control Plane database. helm uninstall deletes this Secret. Back it up before you uninstall MCP Hub, and restore it before you install again. Otherwise, MCP Hub cannot decrypt the stored credentials. 

- Enable MCP Hub in the TIBCO Control Plane UI. 

- Export the values of your tibco-cp-base release to a file: 

Copy 
helm get values <cp-base-release> -n <cp-namespace> -o yaml > cp-base-values.yaml 

- In cp-base-values.yaml , set tp-cp-core.web-server.mcpHub.enabled to true . If the key is already present, change its value to true . If it is not present, add it under the existing tp-cp-core: block, as shown in the following example. Do not add a second tp-cp-core: block, and use lowercase true . 

Copy 
tp-cp-core: 
web-server: 
mcpHub: 
enabled: true 

Then upgrade tibco-cp-base with the updated values file, using the same chart version that is already installed: 

Copy 
helm upgrade <cp-base-release> tibco-platform/tibco-cp-base \ 
--version <installed-cp-version> \ 
--namespace <cp-namespace> \ 
-f cp-base-values.yaml 

- Deploy an MCP gateway to a Data Plane from the MCP Hub UI. For more information, see Deploying an MCP Gateway to a Data Plane . 

## Enabling the Platform Gateway (Optional) 

MCP Hub can run its own MCP gateway in the Control Plane namespace. This gateway is called the platform gateway. It runs in Lite mode, connects to MCP Hub over an in-cluster connection, and does not need a Data Plane. The platform gateway is disabled by default. 

Procedure 
- Merge the following into the existing keys of mcp-hub-values.yaml . Do not append it as a new block, because a second global: block replaces the values that you set earlier. Replace <cp-namespace> in the Hub URL with your Control Plane namespace. 

Copy 
global: 
tibco: 
mcpHub: 
platformGateway: 
enabled: true 
cp: 
containerRegistry: 
url: <your-registry-host> 
repository: <your-registry-repository> 
imagePullSecrets: 
- <your-pull-secret-name> 
mcp-hub-webserver: 
backend: 
dialHome: 
enabled: true 
tp-mcp-gateway: 
dialHome: 
hub: 
url: ws://tp-cp-mcp-hub-webserver.<cp-namespace>.svc:3000/api/mcp-hub/dialhome/ws 

Note: The Hub URL must start with ws:// and must include port 3000 . With http:// , the platform gateway cannot connect, and its dialhome-agent container logs malformed ws or wss URL . 

Note: The gateway reads the registry from global.cp.containerRegistry and the pull secrets from global.imagePullSecrets . This is different from MCP Hub, so you must set both blocks. global.imagePullSecrets is a list of bare Secret names, for example - my-secret . If the Control Plane was installed with a registry username or password, tibco-cp-base has already created a pull Secret named tibco-container-registry-credentials in the Control Plane namespace. If tibco-cp-base created the tibco-container-registry-credentials Secret, use that name. On the command line, use --set global.imagePullSecrets[0]=my-secret . Do not use --set global.imagePullSecrets[0].name=my-secret . That form renders an invalid Secret reference, and the pods fail with ImagePullBackOff even though the install succeeds. 

- Run the helm upgrade --install command from step 4 of Installing TIBCO MCP Hub again. 

## Installing a Standalone MCP Gateway 

A standalone gateway runs in any namespace without a Data Plane. You can register it with MCP Hub, or use it on its own. Choose one of the following modes. 

Mode What is deployed Storage 

Lite One pod that runs the gateway and its proxy, with an embedded SQLite database. One ReadWriteOnce volume. 

Full Gateway pods, Redis, a PostgreSQL database (in-cluster or external), and a database migration job. The gateway supports horizontal scaling. ReadWriteOncePod volumes for the in-cluster PostgreSQL and Redis. 

Before you begin 

- An image pull Secret with your registry credentials exists in the target namespace. 

- For Full mode : a storage class for the PostgreSQL and Redis volumes. By default, these volumes use the ReadWriteOncePod access mode, which is enabled by default from Kubernetes 1.27 and GA from 1.29. If your storage class does not support it, set mcp-stack.postgres.persistence.useReadWriteOncePod=false and mcp-stack.redis.persistence.useReadWriteOncePod=false . To use an external PostgreSQL instead, keep the chart defaults and set mcp-stack.postgres.external.host and its credentials. 

Procedure 
- Download and extract the chart. The Lite command uses a values file from the chart. 

Copy 
helm pull tibco-platform/tp-mcp-gateway --version 1.22.0 --untar 

- Install the tp-mcp-gateway chart for your chosen mode. 

Lite mode: 

Copy 
helm upgrade --install mcp-gateway tibco-platform/tp-mcp-gateway \ 
--version 1.22.0 \ 
--namespace <gateway-namespace> \ 
-f tp-mcp-gateway/values-standalone.yaml \ 
--set global.cp.containerRegistry.url=<your-registry-host> \ 
--set global.cp.containerRegistry.repository=<your-registry-repository> \ 
--set global.imagePullSecrets[0]=<your-pull-secret-name> 

Note: values-standalone.yaml turns off the gateway's own authentication ( AUTH_REQUIRED: "false" , MCP_REQUIRE_AUTH: "false" , ALLOW_UNAUTHENTICATED_ADMIN: "true" , ALLOWED_ORIGINS: '["*"]' ). The gateway trusts its network instead. Do not expose it outside a trusted network, and restrict access to it with a NetworkPolicy. 

Full mode, with an in-cluster PostgreSQL: 

Copy 
helm upgrade --install mcp-gateway tibco-platform/tp-mcp-gateway \ 
--version 1.22.0 \ 
--namespace <gateway-namespace> \ 
--set global.cp.containerRegistry.url=<your-registry-host> \ 
--set global.cp.containerRegistry.repository=<your-registry-repository> \ 
--set global.imagePullSecrets[0]=<your-pull-secret-name> \ 
--set haproxy.enabled=false \ 
--set global.tpMcpGateway.discovery.enabled=false \ 
--set mcp-stack.postgres.enabled=true \ 
--set mcp-stack.postgres.external.enabled=false 

Note: In Full mode, the database migration runs as a Helm post-install hook. Do not add --wait or --atomic to this command. With these options, Helm waits for the gateway pods to become ready before it runs the migration, but the pods cannot become ready until the migration completes, and the installation times out. The gateway pods can restart a few times until the migration job completes. 

Note: global.tpMcpGateway.discovery.enabled=false turns off the discovery container, which needs a Data Plane service account. In Full mode, the top-level discovery.enabled key has no effect. 

## Verifying the Installation 

Procedure 
- Check that the release is deployed. 

Copy 
helm status tibco-cp-mcp-hub -n <cp-namespace> 

- Check that the MCP Hub deployment is ready and that its jobs are complete. 

Copy 
kubectl get deploy,jobs,pods -n <cp-namespace> \ 
-l app.kubernetes.io/instance=tibco-cp-mcp-hub 
kubectl rollout status deploy/tp-cp-mcp-hub-webserver -n <cp-namespace> 

The tp-cp-mcp-hub-webserver deployment must be available, and the mcp-hub-recipe-extraction job must be complete. The database setup job runs as a Helm hook and is deleted after it succeeds, so it is not listed. 

- If you enabled the platform gateway, check that the tibco-cp-mcp-hub-mcp-gateway deployment is available and that it is connected to MCP Hub: 

Copy 
kubectl logs deploy/tibco-cp-mcp-hub-mcp-gateway -c dialhome-agent \ 
-n <cp-namespace> --tail=20 

The log must not contain reconnect or connection ended messages. 

- Sign in to the TIBCO Control Plane UI and click MCP Hub . Check that the page lists your gateways, and that each gateway that you deployed to a Data Plane is Online. 

- If a pod is in ImagePullBackOff , check the registry settings with kubectl describe pod . The two charts read different keys: 

Chart Registry Pull secret 

tibco-cp-mcp-hub global.tibco.containerRegistry.url and .repository global.tibco.containerRegistry.secret , or .username and .password 

tp-mcp-gateway and the platform gateway global.cp.containerRegistry.url and .repository global.imagePullSecrets (bare Secret names) 

- For a Full-mode standalone gateway, check that the gateway, PostgreSQL, and Redis pods are running. If a gateway pod logs schema is not at head , the migration job has not completed. If a PostgreSQL or Redis pod stays in Pending , check whether its volume claim can bind. If the storage class does not support ReadWriteOncePod , reinstall with useReadWriteOncePod=false , as described in Installing a Standalone MCP Gateway .


## Managing Gateways

Subtopics
