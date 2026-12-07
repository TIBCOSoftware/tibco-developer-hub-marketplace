# Control Tower: Data Plane Configuration (Part 2)

## Configuring a Custom Helm Chart Repository

TIBCO Control Plane uses the TIBCO GitHub repository to store and access Helm charts for all components. To use your own repository to store Helm charts and enable access to helm charts from your custom repository, you can configure a custom helm repository. TIBCO Control Plane supports both OCI and non-OCI repositories as custom Helm repositories. 

You can configure a custom helm repository at the global level or at the data plane level. 

Before you begin 

- You must have the following permissions: 

- To configure the custom helm repository at the global level, you must have Owner or Team Admin permission. 
- To configure the custom helm repository at the data plane level, you must have Data plane Manager permission. For more information, see Permissions . 

- Ensure that the latest Helm charts from TIBCO GitHub repository are available in your custom repository. 

## Configuring a Custom Helm Repository at the Global Level 

Procedure 
- In the TIBCO Control Plane UI, click Data Planes . 
- Click Global configuration in the upper-right corner. 

- Click the Helm Chart Repository tab. The Helm Chart Repository page displays the default repository and custom Helm repositories configured. 

- To add a new repository, click Add Helm Chart Repository . Specify details for the custom helm repository. 

Field Description 

Repository alias Alias to be used for the repository. 

Registry URL Helm chart repository URL. 

Repository Name of the repository. 

Username Username to access the Helm chart repository. 

Password 
Password to access the Helm chart repository. 

Set as default registry for data plane registration Set this registry as the default registry when registering a data plane. 

Apply the latest service pack or patch versions of the charts 
If selected, the latest service pack or patch versions are applied to the data plane and capabilities on refresh operation. 

For more information about Refresh, see 

- Refreshing Infrastructure Components 

## Configuring a Custom Helm Repository at the Data Plane Level 

You can configure a custom helm repository at the data plane level when registering a data plane or from the Data plane Configuration page. 

Procedure 
- In TIBCO Control Plane UI, click Data Planes . 
- Click the data plane card for which you want to configure a Custom Helm Repository. 
- Click Data Plane Configuration and then navigate to the Helm Chart Repository page. 

- The default Helm chart repository configured at the global level or repository added during data plane registration is by default used for the data plane. 

- To change the default repository for the data plane, select the repository from the list. 
- To configure a new Helm chart repository at the data plane level, select Add Helm Chart Repository to this data plane . Specify the details for the repository. For more information of the fields, see the table in the preceding procedure. 

## Updating Helm Chart Repository Configuration 

You can edit or delete the Helm chart configuration. 

To edit the Helm chart repository configuration, click edit next to the repository name. After updating the data plane configuration, you must perform the Refresh operation to apply changes. For more information about Refresh, see Refreshing Infrastructure Components . 

To delete the Helm chart repository configuration, click delete next to the repository name. 

Subtopics


## Refreshing Infrastructure Components

If there are any changes in the custom Helm repository or charts, you must perform the Refresh operation to apply the latest changes to the data plane. Refresh operation re-provisions infrastructure components. 

- You change the charts in the custom repository configured. To deploy the latest chart changes on Refresh, you must select the Apply latest service pack or patch versions of the charts checkbox when configuring a custom Helm repository. 

- You change the custom helm repository configured for the data plane. 

- You link a global Helm repository to the data plane. 

- You edit the custom repository configurations such as path, username, and password. 

Before you begin You must have Data plane manager permission. 

Procedure 
- On the data plane details page, click the refresh icon next to the Helm Chart repository name. 

- On the Infrastructure components refresh page, commands to refresh are displayed. Copy and run the commands in your Kubernetes cluster in the order displayed on the page. 

- After running the commands, click Refresh .


## Updating Container Registry

You can view the default container registry details such as the registry URL and the repository in the Container Registry tab. 

## Adding Container Registry 

To add your container registry, perform the following steps: 

Procedure 
- In the Container Registry tab, click Add your container Registry . 

- Enter the Registry URL and the Repository . Specify the authentication details. 

- Click Add . 

Result The default container registry values are replaced with the new added values.


## Managing Resources

In TIBCO Control Plane , resources are configurations that are shared among infrastructure components, capabilities, and applications of capabilities. These are resources, such as file storage and Ingress Controller. You can specify the configuration details for resources at one place and then you can reference the resource when provisioning capabilities or deploying applications. 

Resources tab lists all the resources used by capabilities and applications. 

Subtopics


## Storage Class

Capabilities and applications need file storage to store the data. Storage class resource represents the storage class used for provisioning file storage on your cloud platform. 

Fields Description 

Resource Name 
Name of the resource 

Description 
Description of the resource 

Storage Class Name The name of the storage class that you want to use to provision file storage.


## Route Resource

Route resource represents Ingress Controller or Gateway API Controller configuration. 

Subtopics


## Ingress Controller

An Ingress Controller is used to expose your application endpoints outside your Kubernetes cluster. Ingress Controller resource represents Ingress Controller configuration. 

Property Description 

Resource Name Name of the resource 

FQDN 
Fully qualified domain name (FQDN) configured for Ingress Controller. 

Note: You must use a unique FQDN and path prefix combination within a single cluster for the same Ingress Controller resource. 

Ingress Class Name 
The Ingress class name used in the Ingress specification. 

Example: nginx 

Ingress Controller 
Specify the type of ingress controller. 

Supported Ingress Controllers: 

- NGINX 

- Traefik 

- OpenShift Container Platform router (For Control Tower data plane on OpenShift) 

- Kong 

- HAProxy


## Gateway API Controller

The Kubernetes Gateway API standardizes traffic routing in Kubernetes clusters. The Gateway Controller manages all Gateway resources. It ensures correct implementation of configurations defined in Gateway resources. 

Note: You can switch from ingress controller to Gateway API Controller and from Gateway API Controller to ingress controller. You can also switch from one Gateway API controller to other Gateway API Controller. 

Field Description 

Resource Name Name of the resource 

Description Description for the resource 

Gateway API Controller Name 
Name of Gateway API Controller 

Supported Gateway API Controllers: 

- NGINX 

- GKE 

- lstio 

- Traefik 

- NetScaler 

- Other Gateway API: If Gateway API Controller you want to use is not listed above, you can use the Other Gateway API Controller option. 

Gateway Name 
Name of Gateway resource 

Example: example-gateway 

Gateway Namespace Namespace in which Gateway resource is created 

Host / Domain Name Host name is the fully qualified domain name of a network host. 

Section Name (Optional) The name of a section in a Kubernetes resource. 

## Configure client max body size for Gateway 

For the capability application files of larger size, you need to change the default client max body size for the Gateway. To set a default client max body size for the Gateway created during setup, add the following ClientSettingsPolicy: 
kubectl apply -n nginx-gateway -f - <<EOF
apiVersion: gateway.nginx.org/v1alpha1
kind: ClientSettingsPolicy
metadata:
name: gateway-client-settings
spec:
targetRef:
group: gateway.networking.k8s.io
kind: Gateway
name: nginx-gateway
body:
maxSize: "200m"
EOF


## Observability

On the Observability tab, you can view the observability resource details and perform the following operations. 

## View Observability Resource 

To view the detailed information of observability resources in a Control Tower Data Plane , click on the dropdown icon. In the Resource details section, you can view the Metrics Server and Traces Server details. For more information, see Observability in TIBCO Control Plane . 

In addition, you can switch to the global resource. Click Switch to Global Resource . 

Note: Log Server is disabled for Control Tower Data Plane . 

To add observability resources, click Add Resources in the Observability tab, which navigates you to the Configure Observability Stack page. You have to configure the Metric Server and the Traces Server . For more information, see Observability in TIBCO Control Plane . 

## Delete Data Plane observability resource 

To delete the observability resource on current data plane, click the delete icon.


## Messaging

On the Messaging tab, you can perform the following tasks: 

- Add Messaging Instances 

Click Add Messaging Instances to add new messaging instances. For more information, see Registering an EMS Server in a Control Tower Data Plane . 

- View Messaging Instances 

Click a server group in a row to view the existing messaging instance. For more information, see EMS Capability Navigation . 

- Delete or Edit Messaging Instances 

Click the three-dots menu next to an instance and select Edit or Delete as per your requirements.


## Customizing Recipe Configuration for Control Tower Data Planes

You can customize key resources such as CPU, memory, and storage for infrastructure
components on your data plane. A YAML editor appears on the data
plane configuration page, allowing you to override the default resource values. 

Some infrastructure components are available for customization only when the related capability is present in the data plane, for example, BW Adapter and Hawk Console. 

Before you begin 

- You must have a registered data plane. For more information, see Registering a Control Tower Data Plane . 
- You must have Data Plane Manager permission. 

Procedure 
- In TIBCO Control Tower , navigate to
your data plane configuration. 

- Click Recipe Customization tab and select the
infrastructure component you want to customize. 

- A YAML editor displays
the default values. Review the values and edit as needed. 

- Click Save . 

Result 
The infrastructure component is provisioned with your custom resource values.
The values you entered override the component's built-in defaults in the concrete
recipe. Your custom values persist and are retained when you upgrade the Control Plane or the data plane. 

## Resetting to Default Values 

To discard your customizations and return to the default values of an infrastructure component, select the component on the Recipe Customization tab, click Reset to Default , and then click Save .
