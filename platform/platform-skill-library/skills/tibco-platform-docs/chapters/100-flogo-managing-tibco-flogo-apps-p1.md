# Flogo: Managing TIBCO Flogo apps (Part 1)

## Managing TIBCO Flogo apps

The following topics describe how to manage the provisioned TIBCO Flogo apps. 

Subtopics


## Building and Deploying a Flogo Application

This topic provides step-by-step instructions to create a new application build and deploy a Flogo application to a data plane. 

Note: Applications are configured with 0.5 CPU and 1 GB of memory by default. 

Before you begin 
You need to provision a TIBCO Flogo® capability version before you can create an application. For instructions, see Provisioning and Upgrading TIBCO Flogo Capability . 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click Deploy an App . 

Tip: Alternate method: 

- In the Capabilities section, select the FLOGO capability. 

- In the App Builds section, click Create New App Build And Deploy . 

- Proceed with Step 5 . 

- Click Start in the Deploy Flogo card. 

- On the Upload Files tab, drag and drop the .json or .flogo file into the box or click browse to upload to upload a file from your system. Then, click Open . 

Note: To deploy an app created locally in Visual Studio Code , upload the .flogo or .json file from your workspace. 

- Click Upload Selected File , and then click Next . 

- On the App Build Configurations tab, specify the values for the following fields: 

Field Description 

Select Flogo version 

Flogo Version 
From the Flogo version dropdown, select the Flogo version that you want to work with. 

Default : The latest version or provisioned version. 

Application Build Name 
Specify the name of your application build. 

Default : The application name is automatically retrieved from the uploaded .flogo or .json file in Step 4 . 

Important: The app build name must start with an alphanumeric character or an underscore (_). It can include letters, digits, periods (.), dashes (-), and underscores (_). 

Application Tags 

Click the icon to add tags for your application to enhance searchability and categorization. 

Select Connectors/Custom Extensions version 

Refresh List 
Click to fetch the latest list of connector/extension versions. 

Default : The latest version or provisioned version. 

<Connector/Extension> 
Choose the version of the connectors and custom extensions that you want to use with your application. 

If your application requires a connector that is not currently provisioned in the data plane, you are prompted to provision it. Click the provision the missing connector in another tab link. For more information, see Provisioning Flogo and Connectors . 

- Click Create Build . 

Result An app build with a unique ID is created on your data plane. 

Note: Apps deployed from Visual Studio Code using the TIBCO Platform runtime are tagged with the tag. 

What to do next 

- On the Finished tab, click Deploy App to deploy the app build. For instructions, see Managed By Flogo Provisioner or Managed By Helm Charts . 

Or 

- On the Finished tab, click View App Builds to view details about the app build. For more information, see App Builds .


## Namespace-Level Permission Enforcement

The Flogo capability allows for the enforcement of access permissions at the namespace level. Access for users with App Manager and App Viewer roles is determined by the specific namespace they are assigned to. When a user is granted access to a namespace, their permitted actions are defined by the role they hold within that namespace. 

## App Manager Permissions 

A user with the App Manager role in a specific namespace can perform the following actions: 

- Deploy and view apps exclusively within that namespace, using any of the following methods: 

- Provisioner UI 
- Helm charts 
- Provisioner API 
- Helm chart API 
- Flogo VS Code 
- TIBCO Platform CLI 

- Provision contributions (requires App Manager permission in at least one namespace). 
- Upload supplements and custom extensions (requires App Manager permission in at least one namespace). 
- Edit or view tags for apps within that namespace. 
- Modify environment and app variables for apps within that namespace. 
- Restart apps within that namespace. 
- Adjust the Helm configuration for apps within that namespace. 

## App Viewer Permissions 

A user with the App Viewer role in a specific namespace is permitted to: 

- View application information within that namespace. 
- View app tags within that namespace.


## App Builds

When you deploy a new Flogo application, an app build is created with a unique ID. This app build is listed in the App Builds section on the capability page. You can reuse an app build to deploy the same application with different configurations. To reuse an app build, click the icon, in the Import App build dialog, drag and drop your app build archive to the designated area or click browse to upload to locate the archive on your system and click Import . 

You can also import an app build created using one of the following methods: 

- Flogo Maven Plug-in 

For detailed instructions, see Flogo Maven Plug-in Getting Started Guide . 

- TIBCO Flogo® - App Build Command Line Interface 

For detailed instructions on how to install and use TIBCO Flogo - App Build CLI, see Installing TIBCO Flogo - App Build CLI . 

Note: You cannot import an app build in a data plane if the app build with the same unique build ID already exists in that data plane. You can import the app build into other data planes. 

Additionally, you can export the .flogo application JSON file or the application executable of the selected app build. Later, you can import the app build into TIBCO Flogo® Extension for Visual Studio Code to edit the implementation and create its new version. 

The App Builds section displays the following information: 

Item Description 

Name The app build's name. 

ID The app build's ID. Each app build has a unique ID. 

Created By 
The name of the user who created the app build. 

Created 
The timestamp when the build is created. 

Tags 
The tags added to the app build. Using
tags for your applications enhances searchability and categorization. 

Click the icon to view, add, edit, or delete tags. 

Included Connectors 
The Flogo Connectors used in the app build. 

Click to delete the app build. 

Note: You cannot delete an app build that has at least one app in usage. 

The shortcut menu has the following options: 

- Check Usage : Click to view which apps are using the selected app build, including the version, app name, namespace, and status. 

- Deploy : Click to deploy an app either by using Flogo Provisioner or Helm Charts with a different set of configurations. You can specify a new app name, existing or new namespace, application tags, resource allocation, and choose to enable or disable the auto scaling configuration. For more information, see Deploying a Flogo App . 

- Export Flogo File : Click to export the .flogo application JSON file of the selected app build. 

- Export App Build : Click to export the application executable of the selected app build. The exported .zip file contains the following files: 

- flogo-engine : The binary executable for the platform build. 

- app-props : A JSON file containing the app properties. 

- build : A JSON file containing information about the data plane, app, base deployment, and contributions. 

- endpoints : A JSON file containing information about endpoints. 

- <appname> .flogo : The Flogo app file.


## Deploying a Flogo App

You can deploy a Flogo app by using one of the following methods: 

- Managed By Flogo Provisioner : Use this option to deploy and manage the Flogo application via Kubernetes configuration. 

- Managed By Helm Charts : Use this option to deploy and manage the Flogo application via the Helm Chart mechanism. 

Subtopics


## Deploying a Flogo App using Flogo Provisioner

This topic describes how to deploy a Flogo application to a data plane using the Flogo Provisioner. Before you begin, ensure that you have created an app build. To learn how to create an app build, see Building and Deploying a Flogo Application . 

Procedure 
- In the Deploy App dialog, click Deploy app in the Managed By Flogo Provisioner card. 

Tip: You can access the Deploy App dialog in two ways: 

- If you have just created an app build, select Deploy App on the Finished tab. 

- In the App Builds section, click the menu next to the app you want to deploy, and then select Deploy . 

- On the Resource Configurations tab, specify the values for the following fields: 

Field Description 

Application Name 
Specify the name of your application. 

Default : The application name is automatically retrieved from the uploaded .flogo or .json file. 

Note: When naming your application, ensure that the name contains only lowercase letters (a-z), numeric characters (0-9), and hyphens (-). Hyphens must be placed in the middle of the name, not at the beginning or end. For example, abcdefg , 123458 , abcd458 , or 12-ab-4 are valid. Any other characters, such as uppercase letters, spaces, or special symbols, cause the deployment to fail. 

NameSpace 
Before specifying a namespace in this field, ensure that you have created it. As you type, the field autosuggests a list of existing namespaces. 

Tip: If you type a non-existing namespace, it suggests the commands to create it in your data plane. 

Note: If no namespace is specified, the default namespace of the data plane is used. 

A data plane can have multiple namespaces, which are linked to a service account of the respective data plane. To create a namespace other than the default data plane namespace, see Deploying App Outside Data Plane Namespace . 

Application Tags 

Click the icon to add tags for your application to enhance searchability and categorization. 

- To enable auto scaling for the app, turn on the Auto Scaling Configuration toggle and specify the values for the following fields: 

Field Description 

Minimum Replica 
The minimum number of replicas for the app. Hover over the current number and use the arrows to change it. 

Default : 1 

Maximum Replica 
The maximum number of replicas for the app. Hover over the current number and use the arrows to change it. 

Default : 2 

Target CPU Utilization (%) 
Target CPU utilization is the desired average CPU usage percentage that triggers scaling actions to maintain optimal performance. 

If the actual CPU utilization exceeds the configured target CPU utilization percentage, auto scaling increases the number of app pods to handle the increased workload. If usage drops below the target percentage, auto scaling scales down the app pods. 

Default : 70 

Target Memory Utilization (%) 
Target memory utilization is the desired average memory usage percentage that triggers scaling actions to ensure that the system maintains sufficient resources. 

If the actual memory utilization exceeds the configured target memory utilization percentage, auto scaling increases the number of app pods to handle the increased workload. If usage drops below the target percentage, auto scaling scales down the app pods. 

Default : 70 

- To configure the app resources, specify the values for the following fields: 

Field Description 

CPU Requests 
Specify the minimum CPU resources required for optimal container performance. 

Note: CPU resources are measured in CPU units, where 1 CPU unit equals 1 physical or virtual core, depending on the node type. 

Default : 250 m 

CPU Limits 
Specify the maximum CPU resources that a container can use within a pod. This limit prevents the container from exceeding its allocation and impacting other pods on the same node. 

Default : 500 m 

Memory Requests 
Specify the minimum amount of memory required for the container to function properly. Kubernetes prioritizes scheduling pods onto nodes with sufficient memory to meet these requests. 

Enter an integer value, measured in memory units (MiB, GiB, or TiB). 

Default : 512 Mi 

Memory Limits 
Specify the maximum amount of memory a container can use within a pod. 

Enter an integer value, measured in memory units (MiB, GiB, or TiB). 

Default : 1024 Mi 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Deploy App . 

Result The Flogo application is deployed on your data plane. On the Finished tab, you can click the respective buttons to view app builds, view deployed apps, or view app details. 

Note: Apps deployed using the Flogo provisioner APIs cannot be managed using the Helm Chart APIs. You can manage these apps using the Flogo Provisioner APIs for Application Management and Application and Build Management APIs .
