# Flogo: Ingress Controllers for TIBCO Flogo

## Ingress Controllers for TIBCO Flogo

An Ingress Controller is used to expose your application endpoints outside your Kubernetes cluster. Data Plane offers nginx, kong, traefik, and OpenShift Router ingress controllers as a resource for TIBCO Flogo . 

To start using the ingress, install an ingress in the Data Plane EKS cluster. 

## Configuring an Ingress Controller in Data Plane 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- Click Data Plane Configuration . 

- On the Resources tab, click Add Ingress Controller . 

- In the Add Ingress Controller dialog, select or enter the following information to configure the ingress controller: 

Field Description 

Ingress Controller 
Specify the type of ingress controller: 

- nginx 

- kong 

- traefik 

- OpenShift Router 

- HAProxy 

Resource Name Enter the name of the resource. 

Ingress Class Name 
Enter the Ingress class name used in the Ingress specification.
Example: nginx , kong , traefik , or haproxy . 

Note: You do not need to specify a class name when you use the OpenShift Router. 

FQDN Enter the fully qualified domain name (FQDN) configured for Ingress
Controller. You must use a unique FQDN and path prefix
combination within a single cluster for the same ingress
controller resource. 

- Click Add . 

Result 
Once configured, you can see the ingress controller listed. You can add multiple ingress controllers of supported types. 

What to do next 
After configuring the ingress controller, you are ready to begin app deployment. After an application is deployed, you can make the application's endpoints public and select from nginx, kong, traefik, and OpenShift as your resource.
