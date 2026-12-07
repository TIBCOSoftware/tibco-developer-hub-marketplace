# Flogo: Gateway API Controllers for TIBCO Flogo

## Gateway API Controllers for TIBCO Flogo

A Gateway API Controller is used to expose your application endpoints outside your Kubernetes cluster using the modern Kubernetes Gateway API standard. Data Plane offers Nginx , GKE , Istio , Traefik , and NetScaler gateway controllers as resources for TIBCO Flogo. 

Before you begin 

- Ensure that a Gateway API implementation is installed in the Data Plane cluster. 

Note: The GKE Gateway API controller is only supported when the Data Plane is running on a Google Kubernetes Engine (GKE) cluster. 

## Configuring a Gateway API Controller in Data Plane 

Procedure 
- In TIBCO Control Plane, click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- Click Data Plane Configuration . 

- On the Resources tab, select Gateway API in the Route Resource section and click Add Gateway API Controller . 

- In the Add Gateway API details dialog, select or enter the following information to configure the controller: 

Field Description 

Resource Name Enter the name of the resource. 

Description Enter a description for the resource. 

Gateway API Controller Name Specify the type of gateway controller: Nginx , GKE , Istio , Traefik , or NetScaler 

Gateway Name Enter the name of the Gateway resource as defined in your cluster's Gateway API installation. 

Gateway Namespace Enter the namespace where the Gateway resource resides in your cluster. 

Host/Domain Enter the fully qualified domain name (FQDN) configured for the Gateway Controller. You must use a unique FQDN and path prefix combination within a single cluster for the same gateway controller resource. 

Section Name (Optional) Enter the name of the specific listener section (for example, HTTP, TCP, and so on) defined in the Gateway configuration. 

- Click Add . 

Result 
Once configured, you can see the gateway controller listed. You can add multiple gateway controllers of supported types. 

## Using the Gateway API Controller with Flogo 

After configuring a gateway controller, you can use it to manage traffic for your Flogo applications. 

Provisioning Flogo with a Gateway API Controller 

When you provision the Flogo capability, you can select the Gateway API Controller as your routing layer. 

Procedure 
- Start the Flogo capability provisioning process. For more information, see Provisioning and Upgrading TIBCO Flogo Capability . 

- In the Route Resource section, choose Gateway API Controller . The alternative is the traditional Ingress Controller. 

Making Flogo Application Endpoints Public 

After the Flogo capability is provisioned, you can expose individual application endpoints to external traffic. 

- Open your Flogo application and click the Set Endpoint Visibility . For more information, see Hamburger Menu Items . 

- In the Set Endpoint Visibility dialog, select the Gateway radio button. 

- Choose a controller: 

- Existing Controller: Select a pre-configured controller from the list. 

- New Controller: If no controllers are configured in the Data Plane, an Add Gateway Controller option appears, allowing you to register one directly.
