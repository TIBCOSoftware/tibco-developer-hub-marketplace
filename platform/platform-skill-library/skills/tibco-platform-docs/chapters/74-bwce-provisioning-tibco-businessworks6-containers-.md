# BW6: Provisioning TIBCO BusinessWorks6 (Containers) Capability

## Provisioning TIBCO BusinessWorks6 (Containers) Capability

You can provision the TIBCO BusinessWorks™ 6 (Containers) capability from TIBCO Control Plane . To provision the TIBCO BusinessWorks6 (Containers) capability, ensure that you have a registered data plane in TIBCO Control Plane . For more information, see Registering a Data Plane . 

TIBCO BusinessWorks6 (Containers) is an integration product suite for enterprise, web, and mobile applications. You can provision the TIBCO BusinessWorks6 (Containers) capability to deploy, manage, and monitor TIBCO BusinessWorks6 (Containers) applications by TIBCO Control Plane . 

For more information on TIBCO BusinessWorks6 (Containers) , see TIBCO BusinessWorks6 (Containers) Documentation . 

Before you begin 

- Ensure that the Nginx Ingress Controller is deployed with a valid domain name. For more information, see Ingress Controller . 
- Create a data plane by following the registration steps. For more information, see Registering a Data Plane . 

Procedure 
- In the TIBCO Control Plane , click Data Planes from the left navigation. 
- On the Data Plane card, click Go to Data Plane . 
- Click Provision a Capability . 
- On the Provision TIBCO BusinessWorks™ Container Edition card, click Start . 
- Select the required Storage Class , Ingress Controller , and Database Resource to provision capability. If there is no existing resource, you can add a resource. For more information about resources, see Managing Resources . 
- Click Next . 
- Add the path prefix in the Path Prefix textbox for the ingress resource that is used for provisioning public APIs. 
- To enable the Auto Discover BWCE Apps option, use the toggle button. 
Note: This is a Preview feature. By using the Auto Discovery feature, you can fetch your existing BWCE apps from the same K8s cluster deployed using the Helm chart . You can then manage and monitor those applications from TIBCO Control Plane UI.
Application resources must have the following required labels: 

- deployment: app.kubernetes.io/instance=<app-name> and any labels used to configure discoverability 
- pod: app.kubernetes.io/instance=<app-name> 
- service: app.kubernetes.io/instance=<app-name> 

By default, the Auto Discover BWCE Apps option is disabled. 
On enabling this option, Namespace Label Selector Expressions option is activated.
By default, the Engine Port is set to the value 8090. You can customize this value, as required. 

Also, you can add a new expression by specifying the Namespace and the Label Selector Expression . Execute the commands as shown in the UI to manage the Namespace. 

- To disable the fluentbit sidecar deployment for TIBCO BusinessWorks6 (Containers) applications, toggle off the The Deployment of fluenbit sidecar for Application logs button. By default, this button is enabled. 
- The Enable Execution History button is enabled only if the Data Resource is option is selected. 

- Select the EULA checkbox to accept the End-User License Agreement. 
Note: (Optional) You can customize the recipe configuration to adjust provisioning settings for your BW6 (Containers) capability. Changes made here override default values when the capability is provisioned. You can customize the fluentbit configurations for the applications as well. For more information, see helm chart values . 

- Click BWCE Provision Capability . It takes some time to provision the capability. 

Result You can see that the Capability card is added on the Data Plane details page. If the capability provisioning is successful, you can see the status on the card as green. 

What to do next After the capability is provisioned, you can start deploying applications. 

Subtopics


## Updating TIBCO BusinessWorks6 (Containers) Capability Configuration

To update the fluentbit sidecar deployment preference for BusinessWorks™ 6 (Containers) Capability applications after the capability has been provisioned, use the Update Configuration option. 

Procedure 
- In the TIBCO Control Plane , click Data Planes from the left navigation. 
- On the Data Plane card of your choice, click Go to Data Plane . 
- In the Capabilities section, click BusinessWorks™ 6 (Containers) Capability . 
- On the BusinessWorks™ 6 (Containers) Capability page, click the Update Configuration link at the upper-right corner. 
- On the Provisioning BusinessWorks™ 6 (Containers) Capability page: 

- Storage Class: Review the configured Storage Class information. This section is read-only and cannot be modified using the Update Configuration option. 
- Database Resource: 

- Review the list of available database resources. 
- You can either: 

- Select an existing database resource from the list, or 
- Click Add Database Resource , configure the required fields, and click Add to create and add a new database resource to the selection list. 

- Route Resource: You can select either Route Resource or Gateway API. 

- Ingress Controller: 

- Review the list of available ingress controllers. 
- You can either: 

- Select an existing ingress controller from the list, or 
- Click Add Ingress Controller , configure the required fields, and click Add to create and add a new ingress controller to the selection list. 

- Gateway API: 

- Review the list of available gateway APIs. 

- You can either: 

- Select an existing Gateway API from the list, or 
- Click Add GatewayAPI Controller , configure the required fields, and click Add to create and add a new Gateway API to the selection list. 

- Click Next . 
- Review and, if necessary, edit the Path Prefix in the text box for the ingress resource used to provision public APIs. 
- You can enable or disable the Auto Discover Existing BW6 (Containers) Apps as per the requirement. This is available only in Preview Mode. 
- You can enable or disable the Non Tokenized Properties as per the requirement. 

- Review the Deployment of fluentbit sidecar for Application logs toggle settings for TIBCO BusinessWorks™ 6 (Containers) applications. 

- The toggle reflects the deployment preference set during the initial provisioning or the last upgrade. You can update the toggle settings at this step. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 
- Click Update Configuration . 

Result 

- The TIBCO BusinessWorks™ 6 (Containers) provisioner is successfully updated. 
- The Fluentbit sidecar deployment preference is updated successfully.
