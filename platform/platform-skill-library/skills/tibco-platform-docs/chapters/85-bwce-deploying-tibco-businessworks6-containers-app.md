# BW6: Deploying TIBCO BusinessWorks6 (Containers) applications using Push to Platform

## Deploying TIBCO BusinessWorks6 (Containers) applications using Push to Platform

You can deploy TIBCO BusinessWorks6 (Containers) applications in TIBCO Business Studio for BusinessWorks to the data plane using the Push to Platform option. 

Note: This feature is available only when the Deployment Target in TIBCO Business Studio for BusinessWorks is set to Container . 

Before you begin Ensure TIBCO Business Studio for BusinessWorks is connected to Control Plane. For more information, see Connecting to Control Plane with TIBCO Business Studio for BusinessWorks . 

Procedure 
- In TIBCO Business Studio for BusinessWorks , right-click the application project and
select Push to Platform . 

- In the Push to Platform window, from the dropdown select the values for the following fields: 

Data plane : The data plane URL. 

BWCE version : The TIBCO BusinessWorks6 (Containers) base version. 

Base image : The base image tag name. 

Namespace : The namespace of the data plane. 

Application build name : The name of the build or the default name is picked. 

Profile : The required profile from the dropdown list. 

- Click Create Build . 
Once the app build is successfully created, the app is pushed from TIBCO Business Studio for BusinessWorks to data plane. 

- After the app is successfully pushed, you can deploy the app using the Managed by BW Provisioner or Managed by Helm Charts option. 

- To deploy the app using the Managed by BW Provisioner option, specify the value for the following fields: 

- App Name : The default name of the application. 
- Execution History : Select the Execution History checkbox to enable Execution History. 
- Auto Scaling Configuration : Select the Auto Scaling Configuration checkbox to auto scale an application. 

- To deploy the app using the Managed by Helm Charts option, specify the value for the following fields: 

- Chart Name : Specify the chart name of the app managed by Helm Chart. 
- Chart Version : Specify the chart version of the app managed by Helm Chart. 
- Yaml Editor : In the YAML Editor option, you can add new app configuration details or edit any existing details. Go through the following note, if you have upgraded to the third hotfix of TIBCO BusinessWorks6 (Containers) 2.10.0. 

Note: If values.yaml file is already present in the application project then it is used for deployment wherein the build Id is passed implicitly. Else, the existing flow executes. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox and click Finish . 

Result If application deployment is successful, you can view the app build in the App Builds tab on the TIBCO BusinessWorks6 (Containers) capabilities page. You can also view the applications running on the data plane details page.
