# Control Tower: Registering a Control Tower Data Plane

## Registering a Control Tower Data Plane

You must register your Control Tower Data Plane before you start using the different TIBCO® Control Plane capabilities. Use the following steps to register your single micro-kubernetes cluster on the Control Tower Data Plane . 

Before you begin 

- You must have Data Plane Manager permission. For more information, see Permission . 
- If you have not already set up a Kubernetes cluster, see Setting up a Control Tower Data Plane . 
- If you want to configure custom Helm repository, ensure that the latest Helm charts from TIBCO GitHub repository are available in your custom repository. 

Procedure 
- In TIBCO Control Plane , click the Data Planes menu on the sidebar. 
- Click Register a Data Plane . 
- On the Control Tower Data Plane card, click Start . 
- Select the Control Tower type: 

- Kubernetes : Kubernetes Control Tower provisions infrastructure components on a Kubernetes cluster to monitor and manage your Control Tower applications. 

- Native : Native Control Tower runs without a Kubernetes cluster. Download the TIBCO Platform CLI and follow the tibcop ct:tutorial guide to get started registering a native Control Tower data plane. 

- On the Data Plane Details screen, specify the Data Plane Name , Description , and Machine Host Name . Here, Machine Host Name is the Fully Qualified Domain Name (FQDN) used to reach Control Tower. For VM / MicroK8s, specify the machine host name. For existing Kubernetes, specify the Ingress Controller or Gateway API Controller FQDN that routes to Control Tower. 

- You must select the EUA checkbox before proceeding. 

- Choose one of the following options to proceed: 

- Register Basic Control Tower : Register the data plane quickly with all default configuration. 

- Proceed with Advanced Configuration : Register the data plane by reviewing or editing all configuration options. 

## Registering Basic Control Tower 

Procedure 
- To view default configuration, click the View Configuration Details link. 
- Click Register Basic Control Tower . 
- On the Register Data Plane page, you can either download a env file (use registration script) or display details and registration commands. You can copy and run the commands displayed on the screen in the same order specified. 

Alternatively, you can download a env file and use script available in GitHub repository to register Control Tower data plane. 

After the script has ran successfully, the data plane is registered in TIBCO Control Plane . You can verify from the Data Planes page in TIBCO Control Plane UI. 

## Registering Control Tower Data Plane with Advanced Configuration 

Procedure 
- On the Namespace & Service account page, specify the following details. 

Field Description 

Namespace Namespace in which you want to deploy infrastructure components and capabilities. If the namespace is not already created, you can create it by running the command on the last screen of the wizard. 

Service Account Specify the Kubernetes Service account name. The service account is used when deploying infrastructure components and capabilities. If the service account is not already created, you can create it by running the command on the last screen of the wizard. 

Enable or disable the cluster scope permissions for RBAC 
By default, the service account has cluster-scope permissions. If you do not want service account to have cluster-scope permissions, disable the Allow cluster scope permissions option. If cluster-scoped permissions are disabled, cluster-scoped RoleBindings are not created. It creates namespace scoped Role and RoleBindings, which only apply to resources in every namespace. For more information, see Data Plane RBACs . 

Note: If cluster scoped permissions are disabled for data
plane, ask the cluster admin to run cluster level
commands. For more information, see Creating ClusterRole and ClusterRoleBinding . 

- On the Resources page, specify the details. For more information, see Managing Resources . 

Click Next . For more information, see Workshop link , which guides you through the installation of an Ingress Controller preparing for the provisioning of the Control Tower Data Plane . 

- On the Configuration page, enter the following configurations. 

Field Description 

Data Plane Connectivity 
Control Plane uses hybrid connectivity to connect to on-premises or private cloud data planes. Hybrid connectivity uses tunnel to connect Control Plane to data plane. Hybrid connectivity can be disabled only when data plane is reachable from Control Plane. By default, Hybrid connectivity is enabled. 

Reachable DP URL 
Specify the URL of the data plane's cpdpproxy pod. 

Example: http://cpdpproxy.<dp-ns>.svc.cluster.local 

Route Resource Earlier, only built-in HAProxy was allowed as ingress controller. Now you can bring your own ingress controller or Gateway API Controller for data plane. 

Built-in Ingress Controller Select this option to use built-in HAProxy ingress controller. Built-in ingress controller is deployed as part of infrastructure charts. 

Ingress Controller 

Ingress Controller 
Specify type of ingress controller: 

- NGINX 

- Traefik 

- HAProxy 

- OpenShift Router: Use this for OpenShift data plane 

Resource name 
Name of the resource 

Ingress Class name 
The Ingress class name used in the Ingress specification. 

Example: nginx 

FQDN 
Fully qualified domain name (FQDN) configured for Ingress Controller. This field is not editable. It will follow standard format as dp.dp-id.platform.local. If hybrid connectivity is disabled, this field will use same value as Reachable DP URL. 

Path Prefix A Prefix path matching type routes incoming traffic to different services based on the beginning segments of the URL path. 

Controller Service DNS 
Specifies the internal Kubernetes cluster DNS hostname (FQDN) for the Ingress Controller service. 

Format: <service-name>.<namespace>.svc.cluster.local 

Example : traefik.ingress-system.svc.cluster.local 

Ingress Annotations This option enables you to pass custom annotations to Ingress Controller. Custom annotations allow you to customize behavior of Ingress Controller according to your needs. 

Key 
Key of annotation 

Example: nginx.org/proxy-connect-timeout 

Value 
Value of annotation 

Example: 30s 

Gateway API Controller 

Resource Name Name of the resource 

Gateway API Controller 
Type of Gateway API Controller 

- NGINX 

- Traefik 

- GKE 

- lstio 

- NetScaler 

- Other Gateway API Controller: If the Gateway API controller you want to use is not available in drop-down, you can use this option. 

Gateway Name 
Name of Gateway resource 

Example: example-gateway 

Gateway Namespace Namespace in which Gateway resource is created 

Host / Domain Name Host name is the fully qualified domain name of a network host. 

Path Prefix A Prefix path matching type routes incoming traffic to different services based on the beginning segments of the URL path. 

Controller Service DNS 
Specifies the internal Kubernetes cluster DNS hostname (FQDN) for the Gateway API Controller service. 

Format: <service-name>.<namespace>.svc.cluster.local 

Example : traefik.ingress-system.svc.cluster.local 

Section Name (Optional) The name of a section in a Kubernetes resource. 

Proxy You can use a proxy server to route your outbound and inbound requests through the proxy server. By default, the proxy configuration is disabled. 

HTTP Proxy 
A proxy URL to use for creating HTTP connections outside the data plane. 

The format for the HTTP proxy is: http://http_proxy:port/ 

Example: http://proxy.example.com:8080/ 

HTTPS Proxy 
A proxy URL to use for creating HTTPS connections outside the data plane. 

The format for the HTTPS proxy is: https://https_proxy:port/ 

Example: http://proxy.example.com:8084/ 

No Proxy 
NO_PROXY value defines a list of destination URLs to exclude from using the proxy. 

The format of NO_PROXY is: https://no_proxy1:port/, https://no_proxy2:port/ 

Container Registry (Optional) By default, TIBCO Control Plane uses JFrog registry for all component Docker images. This section is to provide the custom container registry details from where to pull the docker images. You must ensure to download the images from TIBCO default registry and push them to your custom registry. For the list of images need to be pushed to your custom registry, see Pushing Images to Custom Container Registry . To authenticate, you can either provide a Username and Password , or specify a pre-created Kubernetes Secret containing the registry credentials. 

Registry URL 
The URL of the container registry. 

Example: registry.acme.io 

Repository The name of the repository 

Registry Authentication 

Username The username to access the container registry. 

Password The password to access the container registry. 

Kubernetes Secret The name of a pre-created Kubernetes secret containing the registry credentials. Use this as an alternative to providing a Username and Password . Ensure that secret is created in all the namespaces in Data Plane. 

None No authentication is required 

Helm Chart Repository 

Global Repository The default Helm chart repository configured at the global level is used by default for the data plane. 

Custom Helm Chart Repository To configure a new Helm chart repository at the data plane level, click Add Helm Chart Repository to this data plane . Specify the details for the repository. For more information of the fields, see Configuring a Custom Helm Chart Repository . 

Link other/alternative Global Repository To use a different Helm chart repository than the default one, click Link other / alternative Global Repository. Select the repository from the list. 

Custom Certificate (Optional) 
You can use a custom certificate to secure the communication between TIBCO Control Plane and your data plane by providing a Kubernetes secret containing this custom certificate. For more information about how to generate and use the custom certificate, see Using Custom Certificate . 

This feature is applicable to self-hosted TIBCO Control Plane only. Custom certificate can be configured for new data planes created starting from TIBCO Control Plane 1.4.0. 

Custom Certificate Secret Name Specify the custom certificate secret name. 

- Preview the configuration. 
- On the Register a Data Plane page, the helm commands for Helm repository configuration, namespace creation, service account creation, and cluster registration are provided. Run the helm commands in your single micro-Kubernetes cluster in the sequence specified on the screen. It is mandatory to run all four commands whether you have an existing namespace and service account or you want to create a one. Cluster Registration command deploys TIBCO Control Plane Infrastructure components in your Kubernetes cluster, which is required to manage and monitor the data plane by using TIBCO Control Plane . 

Alternatively, you can download a env file and use script available in GitHub repository to register Control Tower data plane. 

Note: The Helm commands are unique for each data plane. Copy or download the commands before clicking Done . After you close this screen, you cannot access the Helm commands, and you need to follow the previous steps again. 

Result After you run the Helm commands, infrastructure components are deployed in your Kubernetes cluster. You can see that the data plane card is added on the Data Planes page in TIBCO Control Plane . After registering the data plane, the status is red for a brief period of time until the Kubernetes resources are getting started. The monitor agent gets the status information for all infrastructure components. For more information about data plane statuses, see Monitoring .
