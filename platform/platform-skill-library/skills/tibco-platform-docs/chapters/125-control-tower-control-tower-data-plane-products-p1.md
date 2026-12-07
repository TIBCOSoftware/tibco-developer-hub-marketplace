# Control Tower: Control Tower Data Plane: Products (Part 1)

## Control Tower Data Plane: Products

# Control Tower Data Plane : Products 

On the TIBCO Control Plane home page, the Assets provides the list of all cloud and Control Tower Data Plane applications. You can directly navigate to the specific application from this Global Assets list. For more information, see TIBCO Control Plane Home Page . 

On the product landing page, you have to configure the Control Tower Data Plane . To add or deploy the product to the registered Control Tower Data Plane . Click Configure, which navigates you to the Data Plane Configuration page. Once you configure the data plane, you can view the product card. 

The product card has the product name along with its corresponding number of running or standby applications and the connection status. 

- TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

- TIBCO ActiveMatrix BusinessWorks™ 6 

- TIBCO BusinessEvents® Enterprise Edition 

- TIBCO Enterprise Message Service™ 

Subtopics


## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO  ActiveMatrix® Adapters

# TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

## Applications 

The Applications tab shows the details of all the applications present through the Dataplane registered Domains. 

Fields Description 

Application Name The Application Name is the default name of the enterprise archive file. To view all the services in that particular application along with its details, click the Application Name . To search for any application, click the Application Name tab. 

Path The folder location of the deployed application. 

Domain The name of the Domain where the application is deployed. To search for the registered Domain, click the Domain tab. 

Deployability It shows whether the application is deployable and whether it’s been deployed before. 

Deployment Status The deployment status provides the information about the success or failure of each deployed process in the application. You can filter the deployment status according to the dropdown options. 

History Number 
The number of times an application is deployed. 

The search filter is applicable only for application name, path, domain, deployability. 

Note: The data is not auto-refreshed. If you are on the same screen for a long time, click the Refresh icon. 

Subtopics


## Manage Application Configuration Overview

By using the Application Management module, you can upload,configure and deploy your applications. 

The module contains the application you have loaded into TIBCO Control Plane. You can view all applications in the Applications dialog or all service instances and process engines in the Services dialog. Alternatively, you can configure and manage the service instances and process engines for an application under the Application’s dialog. 

Subtopics


## Upload and Configure an Application

To upload and configure an application in TIBCO Control Plane, you must import an enterprise archive file, which is created in TIBCO Designer or by using command line utility. An archive file typically contains a project that includes one or more configured adapter services, TIBCO BusinessWorks processes, or both. 

After creating the application, you must specify deployment configuration information, such as which machines to be run and which services and processes to be used in the application. You then deploy and start the services and processes from TIBCO Control Plane. 

You can use the same enterprise archive file to create multiple applications; configure and deploy each application separately with different deployment options. You can also modify a deployed application; redeploy, and then revert to an earlier deployment if the changes you made do not have the expected results. 

To Upload and Configure an Application: 

Procedure 
- Click Applications . 

- Click Upload & Configure Application . 

- Click Browse and select an enterprise archive file, and then click Next . For example, the next diagram shows a new application, ready for deployment. 

Note: Generally, use alphanumeric characters, dash (-), and underscore (_) for the application names and deployment names. 

- Now configure Application Parameters in the next screen and accept the EUA agreement. Then click Next .
Now preview all the configuration done and then click Configure . 

## New Application Configuration Dialog 

The following tabs are available: Upload EAR File, Application Parameters , and Preview . 

### Upload EAR File 

Fields Description 

Domain Name Name of the domain. 

EAR Target Machine Name of the machine where EAR will be deployed. 

Quick Configure This option allows you to quickly assign target machines to each service. If selected, the components accept the defaults for global variables, options, and so on as set in the enterprise archive file. If cleared, components must be explicitly assigned to targets using the Configuration Builder for the application. 

Deploy on Save 
Available only if Quick Configure is selected. If selected and Quick Configure is selected, and then, when the Save button is clicked, the application is created and immediately deployed to the target machines. All variables, logging and other configuration values use defaults. If this box is cleared, the application must be explicitly deployed using the application’s Configuration Console. 

Service The Service column lists the services made available for this application. For example, if you included two TIBCO BusinessWorks process archives in your Enterprise Archive when you configured it in TIBCO Designer, each is displayed as a service in this column. 

Description The Description column lists the description specified for the service when defining the enterprise archive file. 

Target Machine 
The Target Machine column offers a pop-up of potential service instances. For example, if you have TIBCO BusinessWorks on machine A and machine B, the pop-up for a TIBCO BusinessWorks service would show A-process_name and B-process_name. You can also choose to disable the service initially, and then enable it later. 

Note: If this column is empty for the service, TIBCO Control Plane cannot find the associated software or it cannot find the correct version of the associated software. Check that the correct version of the associated software is on a machine in the TIBCO Administration domain. For custom adapters, you must also make sure the software has been added to the administration domain. 

### Application Parameters 

Application Archive: Displays information about the Enterprise Archive that was uploaded for this application. 

- Package Name: Name of the enterprise archive file, as specified in TIBCO Designer. 

- Package Version: Version of the enterprise archive file, as specified in TIBCO Designer. 

- Package Description: Description of the enterprise archive file, as specified in TIBCO Designer. 

- Package Creation Date: Date on which the enterprise archive file was created. 

- Package Owner: Owner of the enterprise archive file, as specified in TIBCO Designer. 

Application Parameters 

- Name: Name that this application has in TIBCO Control Plane. Defaults to the name of the enterprise archive file, but can be changed. 

- Deployment Name: Name of the application repository similar to that is generated by TIBCO Control Plane when you deploy the application. This file contains information about the application configuration. The file name defaults to the package name, with a number appended if more than one instance of the package has been deployed. 

Note: Do not manually edit this field. 

- Description: Description of this application. 

- Contact: Contact person for this application. 

- Max. Deployment Revision: The maximum number of revisions to keep in the revision history for this application. 

### Preview 

This shows the details of all the configuration applied to the uploaded application through the Upload EAR File and Application Parameters section.


## Deploy an Application

When you create an application, you can use the Deploy on Save option to deploy the application when saving. The application then uses the global variables and other options set in the enterprise archive file. If you do not use the Deploy on Save option, you must explicitly deploy the application after changing deployment configuration options. 

To Deploy an Application: 

Procedure 
- Click Applications. 

- Click Applications > Configuration , where Application is the application created when you loaded the enterprise archive file. See Upload and Configure an Application . 

- Before deploying, you can change the deployment options. See Deployment Choices for details. 

- Click Deploy . The dialog similar to the following displays and informs you that all running processes with configuration changes in this application are stopped when you click OK to deploy. If the processes deploy successfully, they are restarted automatically if the corresponding check box was selected.
This diaglog allows you to add description and displays information about the application and each service. 

- Click OK to deploy the application, or click Cancel to choose an advanced configuration, different archive file, or make other changes. 

### Deployment Choices 

You can make changes to a deployed application, and then deploy the changed application. The currently deployed application can continue to run while you make changes. When you deploy the updated application, the current application is automatically undeployed. 

From here you can perform the following: 

- Select Stop running services before deployment to stop all running services before deploying the service. All services that should be redeployed are stopped. If, however, a service instance is in sync and Force redeployment of all services is not enabled, the running instance is not stopped. This option is disabled if any target machine has a TIBCO Hawk agent version lower than 5.3. 

- Kill services that haven’t stopped after (seconds): Specify the amount of time to wait before killing services that have not shut down. Indicate how many seconds can elapse after a stop request before a service is killed, using the Stop command, in Kill services that haven't stopped after (seconds). 

- Start successfully deployed services: If selected, TIBCO Control Plane starts successfully deployed services. If the service is already running, it is stopped and then restarted. If cleared, services must be started explicitly. 

- Select Force redeployment of all services to redeploy all services even if a service is in a synchronized state. This is useful if you have manually changed deployment files, or if you need to define NT Services to multiple hosts in a Microsoft Cluster. 

- Existing service instances in running state are first stopped then restarted after .tra and .cmd files on target machines are updated. 

- Existing service instances not in running state are restarted when they are deployed. 

- Newly added service instances are restarted. 

- Removed service instances are stopped before they are removed. 

### Deploy Configuration Dialog 

See Deployment Choices for more information about these options. 

Description: Provide a description for this deployment. This is useful for reviewing details and essential if you expect to revert later. 

Following details contain the application deployment information details: 

- Administrator Tasks To Perform: Lists the tasks that TIBCO Control Plane performs for this server if you choose to deploy by selecting the OK button. 

- Remote Tasks To Perform: Lists the tasks to perform on the selected machine(s) (which could actually be the local machine) in the following fields: 

- Software: Required software for this application (for example, an adapter or TIBCO BusinessWorks). 

- Deployability: Shows whether the application is deployable and whether it’s been deployed before. 

Each component and service in the application is listed along with one of the following descriptors in the Deployability column: 

- Deployable, (Remove): On Component. The last uploaded enterprise archive file does not contain this component. The component and all service instances will be removed from the application on deploy. 

- On Service Instance: The service instance has been deleted. This will take effect on deployment. 

- Deployable, (New): The component or service instance has never been deployed successfully. If all service instances are removed and new ones added, the component will be in this state. 

- Deployable (Archive Update): The last uploaded enterprise archive file has changes related to this component. Changes will take effect on deployment. 

- Deployable (Configuration Update): The last uploaded enterprise archive file had deployment descriptors updated (typically global variables) that affect this component. 

- Deployable (Configuration Changes): Changes have been made to the service instance configuration and will take effect on deployment. 

- Deployable (Last Deploy Failed): The last deployment failed. History should have details. Likely problems are the TIBCO Hawk agent needs to be started on the target machine, or TIBCO Rendezvous communication or configuration parameters are not correct. 

- Synchronized: The configuration is correct. There have been no changes since last successful deployment. 

- Needs configuration: You must select a component or service instance and then each tab. Workflow in particular requires this for some automatic configuration to be done. Must be remedied or the component must be disabled before deployment can succeed. 

- Need to deploy in a Service Container: There are no service instances specified for the component. You must either disable it or assign at least one machine to component to enable deployment. 

- Need to bind to a Service: Not currently used. 

- Deployable, services require deployment: The undeploy command was run. All services are configured correctly and are ready for deployment. 

- Deployable, containers require deployment: The component had a service instance modified, added or removed. The change will take effect on deployment. 

- Services require configuration: A component has a service instance that needs to be configured. Deployment cannot be done until this is remedied or the component is disabled 

- Containers require configuration: Not currently used. 

- Disabled: The component is marked disabled and will not be deployed. If deployment is attempted, the component will be undeployed when deployment is done. 

- Disabled, will remove existing configuration: The component for the deployed service instance was marked Disabled. When deployment is done, the service instance will be undeployed.


## Undeploy an Application

When you undeploy an application, TIBCO Control Plane stops all running services and removes them from the list of services that can be started. In effect, it completely removes all traces of the deployment (with the exception of the logs). 

To undeploy an application: 

Procedure 
- Click Applications. 

- Click Applications > Configuration , where Application is the application created when you loaded the archive. 

- In the Configuration panel, click Undeploy. 

- Click Undeploy to undeploy, or Cancel to stop the operation. 

### Undeploy Dialog 

Kill services that haven’t stopped after (seconds). Specify the amount of time to wait before killing service instances or process engines that have not stopped. The default is zero, meaning no time is allowed for a graceful shutdown, even if graceful shutdown had been previously. 

Administrator Tasks To Perform Lists the tasks that TIBCO Control Plane performs for this server if you choose to undeploy by selecting the OK button. 

Remote Tasks To Perform Lists the tasks to perform on the selected machine (which could actually be the local machine) in the following fields: 

- Service Instance 
- Service Configuration 
- Deployability: Shows whether the application has been deployed before 
- Task: Actions the deployment process performs on the target machine(s)
