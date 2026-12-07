# TIBCO MCP Hub (Part 3)

## Deploying an MCP Gateway to a Data Plane

MCP Hub is the management console for Model Context Protocol (MCP) infrastructure within TIBCO Control Plane. An MCP Gateway is an independent runtime. You deploy it on a data plane. It exposes tools from one or more MCP servers through a single, governed endpoint. 

When you deploy an MCP Gateway to a Data Plane, you can register MCP servers. You can federate and govern their tools. Client applications then call these tools through a single endpoint. When you deploy to a TIBCO Data Plane, MCP Hub installs and manages the gateway for you. It uses the Control Plane API. You do not need direct cluster access or to run Helm yourself. 

Before you begin 

- Your Data Plane is registered and online. A degraded or offline data plane cannot host a gateway. To create one, follow the steps in the Registering a Kubernetes Cluster topic. 
- You have the Capability Manager permission. This permission is required to deploy (register) a gateway. Without it, the Register Gateway action is unavailable. 
- The target data plane provides the resources that the gateway needs. You select these while deploying. You can add a route resource inline if one is not already available: 

- A route resource exposes the gateway. This is an ingress controller or a Gateway API controller. 
- A storage class is required for Lite mode or for Production mode with a built-in PostgreSQL database. An external PostgreSQL database does not require a storage class. 

Note: A gateway name must be unique on the Data Plane. It must follow DNS-1123 naming rules. This includes lowercase letters, numbers, and hyphens. 

A single data plane can host multiple MCP Gateways. MCP Hub keeps each gateway's URL distinct. It appends a unique last path segment (for example, /<id>) to the gateway's path. Gateways on the same route resource do not collide. 

## Registering the gateway 

Use the Register Gateway wizard in MCP Hub to install a new gateway onto a Data Plane. 

Procedure 
- In TIBCO Control Plane, click MCP Hub menu from side navigation. The dashboard lists your gateways under Your Gateways. 

- Click Register Gateway . The Register Gateway wizard opens. 
- If the Deployment step appears, select Deploy to a TIBCO Data Plane (selected by default), and then click Next. MCP Hub then installs the gateway on the Data Plane through the Control Plane API, no command-line access is required. In the default Control Plane configuration this step does not appear. The wizard opens directly on Basic Configuration, and you continue from step 4. 
- On the Basic Configuration step: 

- Under target Data Plane, select an online Data Plane. If your Data Plane is not listed, provision one in TIBCO Control Plane first. 
- Enter a Gateway name. Optionally, enter a Description. 

- Click Next. 

- On the Network and Deployment step: 

- Under Network configuration, select a Route Resource. This is an Ingress controller or a Gateway API controller that exposes the gateway. If none is listed, click Add new to add one. 
- Under Deployment Mode, select Lite (Development) or Production. Lite (Development) uses a single pod with SQLite storage and is the default. Production uses PostgreSQL and Redis with horizontal scaling. For Lite, select a Storage Class. For Production, configure PostgreSQL and Redis as required. 

Caution: Choose the deployment mode you need. Changing the mode later requires a redeploy, and a redeploy deletes all gateway-side data: registered MCP servers, virtual tools, Virtual Servers, prompts, resources, and access tokens. If this gateway will carry production traffic, select Production, rather than starting on Lite (Development) and switching later. 

- Optionally, keep the logs sidecar enabled to forward the gateway's application logs. 
- Click Next . 

- On the Review and Deploy step, review the Helm chart values MCP Hub uses to deploy the gateway. Edit them in place only if necessary. Otherwise, keep the defaults. 
- Click Register and Deploy . MCP Hub begins installing the gateway. It shows its progress as it resolves and renders the configuration, installs on the Data Plane, and runs a health check. 

Result 
When installation completes, the wizard shows Gateway Registered. It provides a summary of the new gateway, including its Name, Endpoint, and mode. The gateway also appears in the Your Gateways list on the dashboard and reconciles to Online. 

If the gateway installs but its pod has not yet reported healthy, the wizard shows Gateway Deployed. You can finish. This is not a failure. You can finish; the gateway reconciles to Online once the pod becomes healthy. If it stays offline, the pod may be failing to start, for more information, see Troubleshooting MCP Hub. 

Click Finish and Open the Gateway to open the gateway's detail page.


## Configuring an MCP Gateway

You configure an MCP Gateway to control its network exposure, deployment profile, and application log forwarding. You define this configuration during gateway deployment. You can also modify it for an existing gateway. 

MCP Hub collects the same settings in both flows through one Network and DeploymentNetwork & Deployment step: a route resource, an optional path prefix, a deployment mode (Lite (Development) or Production), and a logs option. When you deploy a new gateway, these settings appear in the Register Gateway wizard. To change them on a gateway that is already running, you reconfigure and redeploy it from the gateway's detail page. 

Caution: A redeploy reinstalls the gateway from scratch and deletes all gateway-side data — registered MCP servers, virtual tools, Virtual Servers, prompts, resources, and access tokens. Plan a redeploy accordingly, and be ready to restore your configuration afterward. For more information, see Reconfiguring an Existing Gateway . 

Before you begin 

- You have the Capability Manager permission. Reconfiguring a gateway is a write action. Without this permission, the Redeploy action is unavailable. 
- The gateway you reconfigure was deployed by MCP Hub onto a TIBCO Data Plane. The Provisioning value displays as Hub-deployed. You see this badge on the gateway's card in Your Gateways and in the gateway header's collapsible More details on the detail page. 
- The target data plane provides the resources your chosen configuration requires. You select these resources in the wizard. You can add a resource inline by clicking Add new if it is not already available. These resources include: 

- A route resource, which is an Ingress controller or a Gateway API controller, that exposes the gateway. 
- A storage class for Lite mode, or for Production mode with a built-in PostgreSQL database. 
- Connection details for an external PostgreSQL database or external Redis, if you select those in Production mode. 

Note: Reconfiguring an existing gateway requires a redeploy. To view the current configuration, open the gateway Overview tab, no redeploy is required. 

## Configuration Options 

The following settings define a gateway's configuration. These settings remain consistent whether you deploy a new gateway or redeploy an existing one. 

Setting On-screen control What it controls 

Network route Route Resource (choose a row; Add new to create) The Ingress controller or Gateway API controller that exposes the gateway. 

Public path (assigned automatically) The path the gateway is served under — base /tibco/mcp-gateway plus a unique last segment. Not configurable in this release. 

Deployment mode Lite (Development) or Production The runtime profile and the infrastructure the gateway depends on. 

Lite storage Storage Class The storage class used for the gateway's persistent data in Lite mode. 

Production database PostgreSQL: Built-in or External Whether MCP Hub deploys a database with the gateway or connects to an existing one. 

Production cache Redis: Built-in or External Whether MCP Hub deploys Redis with the gateway or connects to an existing one. 

Application logs Logs processing section: the logs sidecar toggle Whether the gateway forwards its application logs to your observability Log server. 

Network Configuration 

Under Network configuration, you select a Route Resource. This entry exposes the gateway on the network. The list displays all available route resources on the Data Plane. Each resource shows its Type (Ingress Controller or Gateway API Controller), Controller, and Domain Name. Select the row for the resource you want to use. If you do not see a suitable route resource, click Add new to create an Ingress controller resource inline. Then, select the new resource. 

Under Public path, the Enable Path Prefix option determines if the gateway uses a shared path on the route's domain. When you enable this option, the Path Prefix field shows the gateway's complete public path. The default base is /tibco/mcp-gateway . The final segment of the path is a unique identifier. This ensures that each gateway on a shared ingress domain has a distinct URL. You can edit the base if necessary. Disable Enable Path Prefix if your gateway uses a dedicated fully qualified domain name (FQDN). 

MCP Hub then serves the gateway under a path on the route's domain. The base of that path is /tibco/mcp-gateway, and the last segment is a unique identifier generated for this gateway, so each gateway on a shared ingress domain has a distinct URL. The public path is assigned for you. It is not configurable in this release. To read a deployed gateway's actual address, open its Overview tab. 

Deployment Mode 

Under Deployment Mode, select the deployment profile and its supporting infrastructure. 

- Lite (Development) : This option uses a single pod with SQLite storage and has no external dependencies. It is suitable for development and testing. When you select Lite (Development), choose a Storage Class for data persistence. 

- Production : This option provides PostgreSQL and Redis with horizontal scaling for production workloads. When you select Production, configure the database and cache: 

- PostgreSQL : Select Built-in to have MCP Hub deploy a PostgreSQL instance with persistent storage alongside the gateway. Then, choose a Storage Class. Alternatively, select External to connect to an existing PostgreSQL instance. Then, select a Database entry. This entry shows its Database Host, Database Port, Database Name, and Username. 

- Redis : Select Built-in to have MCP Hub deploy Redis alongside the gateway. Alternatively, select External to connect to an existing Redis instance. Then, select a Redis entry. This entry shows its Redis Host, Redis Port, and TLS. 

Caution: Choose the deployment mode you need before you deploy. Lite (Development) is the default, and changing the mode on a gateway that is already running requires a redeploy, which deletes all gateway-side data. If this gateway will carry production traffic, select Production rather than starting on Lite (Development) and switching later. 

Logs Processing 

Under Logs processing, use the logs sidecar toggle to control if the gateway forwards its application logs. When you enable the toggle, the gateway captures and exports its application logs to the Log server configured in your observability resource. The toggle displays its current state as Enabled or Disabled. 

## Configuring a Gateway While Deploying It 

You define a gateway's initial configuration within the Register Gateway wizard, specifically on the Network and Deployment step. 

MCP Hub deploys the gateway with your chosen configuration. For the complete deployment procedure, including selecting the Data Plane and naming the gateway, see Deploying an MCP Gateway to a Data Plane . 

## Reconfiguring an Existing Gateway 

To modify an operational gateway's network route, deployment mode, or logs option, you reconfigure and redeploy it from the gateway's detail page. 

Procedure 
- In TIBCO Control Plane, open MCP Hub, and then open the gateway from the Your Gateways list. 
- On the Overview tab, review the gateway's current settings under Gateway info (for example, Ingress, Chart, and Connection). 
- Open the redeploy wizard: 

- From the gateway header, open the actions menu (⋮) and click Redeploy; or 

- If the gateway is offline, click Redeploy MCP Gateway in the offline banner. (When a gateway is offline, its message reads This gateway is offline. Configuration management is read-only until the gateway pod is reachable.) 

- The Redeploy MCP Gateway wizard opens on the Network & Deployment step. Change the settings you need, using the guidance in Configuration options. 

- On the Review & Deploy step, review the change. Review the Helm chart values and edit them in place only if necessary. 

- Click Redeploy MCP Gateway . 

Result 
MCP Hub reinstalls the gateway with the new configuration and displays its progress. When the redeploy completes, the gateway reconciles to Online. The Overview tab reflects the updated settings. 

Because a redeploy deletes the gateway's data, you must restore it afterward. Follow this order — re-importing before you push matters, see the Caution below. 

- Re-import every WSDL service. A push does not restore SOAP tools. See Creating tools from OpenAPI and WSDL specifications. Then open each Virtual Server that exposed one of those tools and confirm the tool is still selected. 

- Click Push Changes to Gateway . This restores your enabled MCP servers, REST virtual tools, Virtual Servers, plugin bindings, prompts, and resources. A server you had disabled is not pushed — enable it first if you want it back on the gateway. 

- Re-issue any access tokens. Existing tokens stop working after a redeploy. See Managing gateway access tokens. 

Once your MCP servers are pushed, the gateway reconnects to each one and rediscovers the prompts, resources, and tools it advertises, so those reappear on their own. 

Caution: Always re-import WSDL services before you push. Do not push first. A WSDL import creates SOAP tools on the gateway, and the gateway owns these tools; a push does not re-create them. If you push first, a Virtual Server that exposes a SOAP tool references a tool the gateway no longer has. This causes the Virtual Server push to fail with an error for that Virtual Server. Re-importing WSDL services first ensures the tools exist when you push the Virtual Servers.
