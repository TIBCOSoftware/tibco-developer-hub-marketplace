# Managing Resources

In TIBCO Control Plane , resources are configurations that are shared among Infrastructure Components, Capabilities, and applications of capabilities. These are resources such as File storage, Ingress Controller. You can specify the configuration details for resources at one place and then you can reference the resource when provisioning capabilities or deploying applications. 

Resources tab lists all the resources used by capabilities and applications. 

- Storage Class 

- Ingress Controller 

- Database Resource 

## Adding Resources 

Before you begin 

- You must have already set up Kubernetes cluster infrastructure such as file storage and ingress controller, refer Setting up Kubernetes Infrastructure . 

- You must have Data plane Manager and Capability manager permission to add, edit, and delete resources. 

Procedure 
- Specify the configuration information for the resource. 

- Click Add . 

You can view the resource added in the resources list. The Linked Capabilities column displays the capabilities using the resource. 

## Editing Resources 

To edit the resource, click the Edit icon next to the resource name. You cannot edit a resource if it is linked to a capability. 

## Deleting Resources 

To delete the resource, click the Delete icon next to the resource name. You cannot delete a resource if it is linked to a capability. 

Subtopics


## Storage Class

Capabilities and applications need file storage to store the data. Storage class resource represents the storage class used for provisioning file storage on your cloud platform. 

Field Description 

Resource name Name of the resource 

Description Description of the resource 

Storage class name The name of the storage class that you want to use to provision file storage. 

Note: TIBCO Developer Hub in EKS data plane supports only EBS storage class. 'ebs-gp3' is the storage class for EBS.


## Route Resource

Route resource represents ingress controller or Gateway API Controller configuration. 

Subtopics


## Ingress Controller

An ingress controller is used to expose your application endpoints outside your Kubernetes cluster. Ingress Controller resource represents Ingress Controller configuration. 

You must do the configurations mentioned in Exposing Apps with Ingress Controller topic to expose BW6 (Containers) and Flogo apps using Ingress Controller. 

Property Description 

Ingress Controller 
Specify type of ingress controller: 

- NGINX 

- Kong (Kong ingress controller is supported for BusinessWorks Container Edition and TIBCO Flogo app endpoints only) 

- Traefik 

- OpenShift Router: Use this for OpenShift data plane 

Resource name 
Name of the resource 

Ingress Class name 
The Ingress class name used in the Ingress specification. 

Example: nginx 

FQDN 
Fully qualified domain name (FQDN) configured for Ingress Controller. 

Note: You must use a unique FQDN and path prefix combination within a single cluster for the same ingress controller resource. 

Ingress Annotations This option enables you to pass custom annotations to Ingress Controller. Custom annotations allow you to customize behavior of Ingress Controller according to your needs. 

Key 
Key of annotation 

Example: nginx.org/proxy-connect-timeout 

Value 
Value of annotation 

Example: 30s 

Note: You can change the ingress controller resource when updating configuration for a capability. 

## Ingress Definition for Routers 

To avoid conflicts and ensure correct request handling, ingress definitions must be fully qualified. This means you specify each subdomain explicitly in your ingress rules rather than using wildcards. 

For example, instead of using *.customer.com, define separate ingress rules for each required subdomain: 

- admin.customer.com 

- cp1.customer.com 

- cp2.customer.com 

This practice ensures that the router routes requests only to their intended destinations, preventing inadvertent processing of unrelated subdomains.


## Gateway API Controller

The Kubernetes Gateway API standardizes traffic routing in Kubernetes clusters. The Gateway Controller manages all Gateway resources. It ensures correct implementation of configurations defined in Gateway resources. 

Note: For capabilities (TIBCO BusinessWorks (Containers) and TIBCO Flogo), you can switch from ingress controller to Gateway API Controller and from Gateway API Controller to ingress controller. You can also switch from one Gateway API controller to other Gateway API Controller. 

Field Description 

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


## Exposing Apps with Ingress Controller

You must do the following configurations to expose BW6 (Containers) and Flogo apps with Ingress Controller. 

## Nginx Ingress Controller 

For application public endpoints to work, add use-forwarded-headers: "true" in the nginx configmap ingress-nginx-controller under namespace ingress-nginx . Optionally, to allow headers with underscores, set enable-underscores-in-headers: true . 

In the values.yaml of nginx-ingress chart, add the following: 
controller:
allowSnippetAnnotations: true 

## Traefik Ingress Controller 

Before provisioning TIBCO Developer Hub capability, you must add the following in custom-values.yaml file because TIBCO Developer Hub creates an external name service. 
providers: # for external service
kubernetesIngress:
allowExternalNameServices: true 
You can configure Traefik to trust the forwarded headers information (X-Forwarded-*). Add the following in the custom-values.yaml file: 
additionalArguments:
- '--serversTransport.insecureSkipVerify=true'
- '--entryPoints.websecure.forwardedHeaders.insecure'


## Configuring NGINX Ingress Controller for Tracing

To configure NGINX ingress controller to send traces to observability tools in your Kubernetes cluster, perform the following steps. 

Procedure 
- Add the following configuration values in the values.yaml of nginx-ingress chart: 
controller: 
opentelemetry: 
enabled: true 
config: 
use-forwarded-headers: "true" 
enable-opentelemetry: "true" 
log-level: debug 
opentelemetry-config: /etc/nginx/opentelemetry.toml 
opentelemetry-operation-name: HTTP $request_method $service_name $uri 
opentelemetry-trust-incoming-span: "true" 
otel-max-export-batch-size: "512" 
otel-max-queuesize: "2048" 
otel-sampler: AlwaysOn 
otel-sampler-parent-based: "false" 
otel-sampler-ratio: "1.0" 
otel-schedule-delay-millis: "5000" 
otel-service-name: nginx-proxy 
otlp-collector-host: otel-userapp.dp-logs-05-10.svc 
otlp-collector-port: "4317" 
- Upgrade the existing NGINX ingress Helm chart. 

After upgrading the existing Helm chart, in the observability dashboard, you can view traces for requests received by an application endpoint which are going through ingress controller.


## Configuring Traefik Ingress Controller for Tracing

To configure Traefik ingress controller to send traces to observability tools in your Kubernetes cluster, perform the following steps. 

Procedure 
- Add the following configuration values in the values.yaml of traefik-ingress chart: 
traefik:
tracing:
otlp:
http:
endpoint: http://otel-userapp-traces.$\{DP_NAMESPACE\}.svc.cluster.local:4318/v1/traces
serviceName: traefik 
Update the data plane namespace in the above snippet. 

- Upgrade the traefik chart. 

After upgrading the existing tibco-cp-base chart, in the observability dashboard, you can view traces for requests received by an application endpoint which are going through ingress controller. 

You can refer workshop in GitHub for the additional details if needed.


## Database Resource

Database resource represents a database configuration, which is used by capabilities to access database. TIBCO BusinessWorks 6 (Containers) capability can use a database resource to save execution history. 

Field Description 

Resource name Name of the resource 

Database type 
Type of the database. 

- PostgreSQL 

- MySQL 

Database Host 
Database host address 

Example: platform-postgres-fs6b8-4cphb.cdqjgaolpoo0.us-west-2.rds.amazonaws.com 

Database Port 
Database port number 

Example: 5432 

Database Name 
Database name 

Example: postgres 

Database Username 
Username to access the database 

Database Password 
Password to access the database 

Note: TIBCO Developer Hub supports only PostgreSQL database.


## Managing Namespaces

Namespaces are now managed as data plane-level resources on the Data Plane Configuration > Resources page. 

Previously, the backend automatically managed namespaces. It auto-created them when user deployed an application into a new namespace. It auto-removed them when user deleted the last application. Auto-discovery of applications also created namespaces implicitly. This automatic behavior is removed. User must now explicitly register namespaces as resources. 

## Adding a Namespace 

Before you begin 

- User must have Data Plane Manager permission in the TIBCO Control Plane. For more information, see Permissions . 

Procedure 
- In TIBCO Control Plane UI, go to Data Plane Configuration> Resources and click Namespace in the left pane. 

- Click Add new namespace . Specify nameapce name. 

- The UI displays kubectl and helm commands that you must run on the data plane Kubernetes cluster to prepare the namespace (create Kubernetes namespace with dataplane-id label, run dp-configure-namespace helm chart). You must run these commands on the cluster before or after registering the namespace in the Control Plane. 

If the namespace is registered in the Control Plane but the kubectl/helm commands have not been run on the cluster, the namespace will appear in the list but user cannot deploy applications to it. 

Namespaces are scoped to a single data plane. A namespace cannot be shared across data planes. However, two different data planes can have namespaces with the same name if they are in different clusters. 

Alternatively, An Auto discovery Namespace option is available that lists namespaces discovered from the Kubernetes cluster that are associated with the data plane. 

This allows the Data plane Manager to review and register discovered namespaces without manually entering names. 

## Removing a Namespace 

Before you begin 

- User must have Data Plane Manager permission in the TIBCO Control Plane. For more information, see Permissions . 

Procedure 

Click the delete icon next to the namespace to remove the namespace. 

Note: The primary namespace (first namespace, created during Data Plane registration) cannot be removed.
A namespace cannot be removed if it has capability provisioned or application deployed in that namespace.
