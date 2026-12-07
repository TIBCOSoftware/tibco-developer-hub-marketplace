# Managing Capabilities

The following topics cover provisioning and managing capabilities provided by TIBCO Control Plane . 

Subtopics


## Provisioning a Capability

Before you start using the capability and applications of capability, you need to first provision a capability. You must have manage capability permission to provision a capability. On the data plane details page, if you click Provision a Capability , you can view the list of capabilities you can provision. When you provision a capability, infrastructure components specific to the capability get deployed in your Kubernetes cluster. These infrastructure components are required to monitor and manage capabilities from TIBCO Control Plane . 

Note: For data planes created earlier than TIBCO Control Plane 1.4.0, you must have upgraded infrastructure components before provisioning a capability. For more information, see Upgrading Infrastructure Components . 

See the following topics steps for provisioning a capability: 

- Provisioning TIBCO BusinessWorks6 (Containers) Capability 

- Provisioning TIBCO BusinessWorks™ 5 (Containers) Capability 

- Provisioning and Upgrading TIBCO Flogo Capability 

- Provisioning TIBCO Developer Hub from TIBCO Control Plane 

- Provisioning the TIBCO Enterprise Message Service Capability


## Refreshing Capability

If there are any changes in the custom Helm repository or charts, you must perform a Refresh operation to apply the latest changes to the capability. If there are changes in the Helm repository, the capability card displays the message as Refresh pending . You must do a "Refresh" action to re-provision the capability in the following scenarios: 

- You change the charts in the custom repository configured. To deploy the latest chart changes on Refresh, you must select the checkbox Apply latest service pack or patch versions of the charts when configuring a custom Helm repository. 

- You change the custom helm repository configured for the data plane. 

- You link a global Helm repository to the data plane. 

- You edit the custom repository configurations like path, username, password, and so on. 

Before you begin You must have Capability manager permission. 

Procedure 
- On the capability card, click the kebab menu. 

- Click Refresh . 
- Click Yes .


## TIBCO ActiveSpaces®

TIBCO ActiveSpaces® is a distributed, peer-to-peer data grid, featuring data consistency, data scalability, configurable replication, and fault tolerance. 

For more information, see TIBCO ActiveSpaces documentation . 

Subtopics


## Provisioning TIBCO ActiveSpaces® Capability

You can provision the TIBCO ActiveSpaces® capability from TIBCO Control Plane. To provision this capability, ensure you have a registered data plane in your TIBCO Control Plane. For more information, see Registering a Kubernetes Cluster . Provisioning an ActiveSpaces capability to your registered data plane creates a running distributed data grid. This grid uses statekeepers, data nodes, and proxies for high-throughput and fault-tolerant data management. 

Before you begin 

- You must have a Kubernetes cluster with one or more appropriate storage classes that meet the required performance characteristics. 

- You must have Data plane Manager permission and the Capability Manager permission. 

Note: You cannot change the backing storage of the ActiveSpaces capability after the data grid is running. You must delete and provision the capability again. 

Note: ActiveSpaces capability require an Activation by using TIBCO In-product Activation License. You can configure this as part of the Data plane configuration. For more information, see Activation . 

Procedure 
- On the TIBCO Control Plane home page, in the left navigation pane, click Data Planes . 
- On the Data Planes page, navigate to the desired data plane card and click Go to Data Plane . 
- On the Capabilities page, click Provision a capability . 
- To begin the provisioning process of a new ActiveSpaces capability, on the Provision TIBCO ActiveSpaces® card, click Start . 
- Specify the following inputs for basic provisioning: 

Input Description 

Server Environment Determines deployment topology and scheduling behavior. Development configures best-effort Kubernetes node scheduling for non-production workloads. Production enforces strict node anti-affinity rules, requiring placement across separate Kubernetes nodes to guarantee redundancy. 

Message Storage Select a Message Storage class. 

Log Storage Select a Log Storage class (optional). 

End User Agreement You must review and check this to accept the TIBCO End User Agreement terms before proceeding. 

- Advanced provisioning includes additional inputs to those specified in Basic Provisioning: 

Input Description 

Copysets Specifies the total number of copysets across the data grid. Increasing this count increases the number of parallel data partitions, expanding the grid's aggregate performance and capacity. 

Proxies Sets the number of proxy nodes responsible for routing incoming client application requests. Higher counts scale client connection limits and overall throughput. 

Custom Configuration 
Provides an interactive editor and direct file upload to pass raw YAML values. Input parameters merge directly into the underlying deployment Helm chart values. 

Rule of Precedence: Values provided in this YAML block override selections made in the graphical wizard. 

The Custom Configuration is optional. It is available for advanced use cases that require access to advanced chart features using a custom values YAML file. 

Note: Using the Custom Configuration tab requires detailed knowledge of Kubernetes StatefulSets and the msg-activespaces-tp Helm chart features, and is best used in consultation with TIBCO Support or professional services. 

What to do next After completing the provisioning process, you can view the ActiveSpaces capability card on the Capabilities page.


## ActiveSpaces Estate

You can view all the TIBCO ActiveSpaces® instances provisioned on data planes that you have permission to view. 

## ActiveSpaces Health Observability Card 

The ActiveSpaces Health card shows the health of all the ActiveSpaces instances. You can add this card to the observability dashboard. 

Each grid is in one of the following health states: 

Health State Description 

Healthy All components are running as expected. 

Degraded At least one component is not running as expected, but the grid is still online. There is a higher risk of outage. 

Unhealthy Not enough components are running, or no components are running. The grid is offline. 

Unknown ActiveSpaces is provisioned on a data plane, but no associated health information is found. 

## Expanding to Detailed Grid View 

Click the expand button or one of the pie chart slices to go to a detailed view of the ActiveSpaces instances. 

ActiveSpaces Estate List 

You can get a detailed overview of all the ActiveSpaces instances on data planes you have permissions to view. You can view health, metrics, and system information for each instance. 

Column Description 

Data Plane The name of the data plane where ActiveSpaces is running. 

Health The current health of the grid. For a description of health values, see ActiveSpaces Health Observability Card. 

Clients The total number of clients connected to all proxies. 

Copyset Primaries A visualization of grid copysets with a running primary node. Each copyset is either down (red X) or running (green checkmark). 

Nodes A visualization of grid nodes. A node is either down (red X) or running (green checkmark). 

Proxies A visualization of grid proxies. A proxy is either down (red X) or running (green checkmark). 

Click on the data plane name to go to the dashboard of the ActiveSpaces instance.


## ActiveSpaces Capability User Interface

## Dashboard 

The Dashboard is a homepage where you can view a system overview of the ActiveSpaces grid. 

The overview bar shows the health of the grid and all its components. Components that are running add one to the count with the green checkmark. Otherwise, a red X icon shows a tally of the components that are offline. 

The pie chart shows the distribution of clients across proxies. 

Disk metrics of nodes show the percentage of space used, along with the amount of space available. 

Tables for Nodes, Proxies, and Core Servers contain detailed information about specific processes of the grid. 

## Admin CLI 

Click the Admin CLI button in the header to open an in-browser, interactive tibdg command-line session. This session connects to the toolset pod connected to the ActiveSpaces grid. 

Note: You must have data plane administrator permission to access the Admin CLI.


## TIBCO Platform Infra MCP Server

This capability deploys a secure, read-only MCP (Model Context Protocol) server on each data plane. This allows TESSA (TIBCO's AI assistant) to run kubectl and helm commands for real-time troubleshooting and diagnostics without requiring direct cluster access for end users. 

TIBCO Platform Infra Model Context Protocol (MCP) Server enables you to use TESSA to troubleshoot the incidents as given in the following examples: 

- Scheduling Failures : Issues like taints, affinity rules, or node capacity mismatches prevent workload scheduling. 
- Storage or CSI Issues : Problems with volume binding or node attach failures affect persistent storage operations. 
- Networking/CNI Issues : Network failures, such as a broken CNI or a blocking NetworkPolicy, disrupt communication. 
- RBAC and Admission Issues : Permission denied errors or webhook mutation failures hinder resource access and creation. 
- Runtime or Container Issues : Image pull errors, mount failures, probe failures, or initialization failures impact container execution. 
- Cluster State Inconsistency : Problems like stuck finalizers or CRD mismatches lead to an inconsistent cluster state. 
- Node-Level Failures : Issues such as disk pressure, a degraded Kubelet, or runtime crashes affect individual nodes. 

Before you begin 

- To provision this capability, ensure you have a registered data plane in your TIBCO Control Plane. For more information, see Registering a Kubernetes Cluster . 

- You must have Data plane manager permission. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the data plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, click Provision a capability . 

- On the Provision TIBCO Platform Infra MCP Server card, click Start . 

- Select the Service Account. You can use an existing service account or create one automatically. 

- Enable or disable Logs Processing. By default, fluentbit log processing is enabled. If you disable this option, the logs from the applications are not captured and forwarded to the log processor configured in the observability resource. If your organization's current infrastructure already captures logs from all workloads, then you can disable this feature to reduce resource consumption. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End User Agreement. Click Next . 

- On the Provision Capability tab, you can optionally customize the recipe configuration to adjust the provisioning settings. Any changes you make in this section override the default values when the capability is provisioned. 

- Click Provision . 

What to do next 
After provisioning capability, you can use TESSA to interact with your cluster. For more information, see TESSA Overview . 

## RBAC for TIBCO Platform Infra MCP Server Capability 

- By default TIBCO Platform Infra MCP Server Capability has Namespace-scoped read-only access. 

- To provide cluster access, run the data plane register command with flag --set rbac.infraMcpClusterScoped=true 

For example: 
helm upgrade --install -n <namespace> dp-configure-namespace tibco-platform-public/dp-configure-namespace \
--version <version> \
--set global.tibco.dataPlaneId=<dp-id> \
--set global.tibco.subscriptionId=<subscription-id> \
--set global.tibco.primaryNamespaceName=<namespace> \
--set global.tibco.serviceAccount=<service-account> \
--set global.tibco.containerRegistry.url=csgprdusw2reposaas.jfrog.io \
--set global.tibco.containerRegistry.username=tibco-platform-devops-read \
--set global.tibco.containerRegistry.password=<PASSWORD> \
--set global.tibco.containerRegistry.repository=tibco-platform-docker-dev \
--set rbac.infraMcpClusterScoped=true 

- To extend existing roles with additional RBAC rules, use the following flag with custom rules in the data plane register command: 
--set-json 'rbac.infraMcpExtraRules=[{"apiGroups":[""],"resources":["pods/exec"],"verbs":["create"]}]' 

- If you have specified your own service account, you can manage RBAC for that service account.
