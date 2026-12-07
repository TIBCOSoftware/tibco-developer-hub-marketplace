# BW6: Managing TIBCO BusinessWorks6 (Containers) applications (Part 1)

## Managing TIBCO BusinessWorks6 (Containers) applications

The following topics describe how to manage the provisioned TIBCO BusinessWorks™ 6 (Containers) applications from the Web UI. 

Subtopics


## Provisioning TIBCO BusinessWorks6 (Containers) Capability and Plug-ins

This installs TIBCO BusinessWorks6 (Containers) capability and the supported plug-ins for the specific TIBCO BusinessWorks6 (Containers) version. 

Note: Refer to respective plug-in readme on docs.tibco.com to know the compatibility of a specific plug-in version with the TIBCO BusinessWorks6 (Containers) version. 

Procedure 
- From the Select BW6 (Containers) Version to provision dropdown, select the TIBCO BusinessWorks6 (Containers) version. 
- Select the list of plug-ins to be provisioned from the Select one or more plugins to provision option. You can select and clear all the plug-ins at once by checking the Select All or Unselect All checkbox. You can also search the plug-ins in the Filter Plugins search. 
Note: The BW Plugin for HL7 provisioning can fail because of large image sizes. Provision HL7 plugins sequentially. Do not provision HL7 plugins in parallel. 

- Click Next . 

## Uploading Custom Plugins 

You can upload and manage your custom plugins using the Upload Custom Plugin option. 

For example, when you have created different plugins by using PDK and you want to manage it as a single plugin on platform, you can do so using the Upload Custom Plugin option.
Following are the fields you view on clicking Upload Custom Plugin . 

- Plugin ID: It must be alphanumeric and cannot be longer than 50 characters. 
- Plugin Name: It can contain alphabets, numbers, underscores, hyphens, spaces, and cannot be longer than 100 characters. 
- Upload Plugin Icon: You must upload a Plugin Icon. 
- Plugin Description: Add a suitable description for your plugin. 
- Plugin Version: It must follow the format: <MAJOR><MINOR><PATCH><BUILD> 

- Upload Plugin ZIP: It contains a lib folder and runtime folder required to run the plugin. 

Click Save to upload the plugin. You can view it in the list of plugins on saving it successfully. 

You can edit or delete the plugin, as required. 

Note: You can upload multiple versions of the plugin by using the Edit option. 

Result After the TIBCO BusinessWorks6 (Containers) version and the plug-ins are provisioned successfully, you can see them on the integration capabilities page. 

What to do next After TIBCO BusinessWorks6 (Containers) and plug-ins are provisioned, you can start building your applications.


## Creating  a new App Build

# Creating a new App Build 

To creat a new application, perform the given procedure. 

Note: By default, the TIBCO BusinessWorks6 (Containers) apps are configured with 1 CPU and 4 GB of memory. 

Before you begin Ensure to provision a TIBCO BusinessWorks6 (Containers) version capability and select its appropriate plug-ins. For more information, see Provisioning TIBCO BusinessWorks6 (Containers) Capability and Plug-ins . 

Note: 

- Create an application EAR build with version 2.9.0 of TIBCO BusinessWorks6 (Containers) . TIBCO BusinessWorks6 (Containers) 2.9.0 and above is supported. For more information to download TIBCO BusinessWorks6 (Containers) , see Downloading TIBCO Control Center Tools . 
- The application must be configured as Container for Deployment Target before exporting the EAR from TIBCO Business Studio for BusinessWorks . 
- Ensure that the TIBCO BusinessWorks6 (Containers) version is provisioned on the data plane before deploying an application. 
- The application properties must be tokenized to configure them on data plane deployment. For more information, see Tokenizing Application Properties . 

Procedure 
- From the Upload EAR window, in the Select Application files to Upload , drag your .ear file onto the box or click browse to upload to find and open your .ear file, and then click Next . 
- In the App Build Configuration window, under Select BWCE Version, specify the values for the following fields: 

- BWCE Version : The TIBCO BusinessWorks6 (Containers) version. 
- Base Image : The base images supported by the TIBCO BusinessWorks6 (Containers) versions. 
- BW Profile : This displays all the profiles that are available for the application EAR file. You can also upload your own custom profile by clicking the Browse button. 

- Application Build Name : The name of the app builds created from the application. By default, it takes the application name. 
- Tags : The tags to categorize the builds. 
- Select versions of required plugins : This displays the plugins that are required by the application. User can add more plugins using link plugin option. 
- Auto provision required plugins : When you select this option and create a build, the plugins required for the application get auto-provisioned. 

- Select Create Build to generate the app build. 

Result After the app build is created and the TIBCO BusinessWorks6 (Containers) on the data plane, an app build with ID is generated. Click the respective boxes to either Deploy App or View App Builds .


## Deploying an App

You can deploy a TIBCO BusinessWorks6 (Containers) app using an existing or newly created app build by using the following methods: 

- Managed By BW Provisoner 

- Managed By Helm Charts 

Subtopics


## Deploying an App using BW Provisioner

Using this method, you can deploy an application using an existing app build or newly created app build, with the Managed By BW Provisioner option from the Deploy App window, once the app build is created. 

Procedure 
- In the App Resource Configuration window, specify the values for the following fields and click Next : 

- App Name : The default name of the application. 
Note: The app name should not be more than 48 characters. 

- BW Profile : This displays all the profiles that are available for the application EAR file. 
- NameSpace : The target namespace where the application is deployed. If you want to use a namespace different from the default data plane namespace, see Deploying App Outside Data Plane Namespace . 
- Tags : The tags to categorize the application. 
- Execution History : Toggle the Execution History button to enable Execution History. This option is visible only when the Database Resource option is selected for the capability. 

- Enable the Auto Scaling Configuration button to auto scale an application and specify the values for the following fields: 

- Minimum Replica : The minimum number of replicas for the deployment. Hover over the number of instances. When the arrows display, change the required number of replicas. 
- Maximum Replica : The maximum number of replicas for the deployment. Hover over the number of instances. When the arrows display, change the required number of replicas. 
- Target CPU Utilization (%) : The threshold for CPU Utilization of the application. By default, this variable is set to 70%. When the CPU utilization by an app running in a container exceeds the threshold that you specified, it automatically scales up or down the number of replicas. You can change the threshold values according to your app requirement. 
- Target Memory Utilization (%) The threshold for memory utilization. By default, this variable is set to 70%. When the memory utilization by an app running in a container exceeds the threshold that you specified, it automatically scales up or down the number of replicas. You can change the threshold values according to your app requirement. 
These options are available only when the Auto Scaling Configuration button is enabled. 

- In the Resource Allocation section, specify the values for the following fields: 

- CPU Requests : The minimum guaranteed amount of CPU reserved for a container. 
- CPU Limits : The maximum guaranteed amount of CPU used by a container. 
- Memory Requests : The minimum guaranteed amount of CPU used by a container. 
- Memory Limits : The maximum guaranteed amount of memory used by a container. 
Note: Memory Requests and Memory Limits allow only integers with suffix such as Ei, Pi, Ti, Gi, Mi, Ki. For example: 1Gi 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox and click Deploy App . 

Result After the TIBCO BusinessWorks6 (Containers) application is successfully deployed on the data plane an app ID is generated. Click the respective boxes to either View Apps Details , or View App Builds , or View Deployed Apps .


## Deploying an App using Helm Charts

Using this method, you can deploy an application using an existing app build or newly created app build, with the Managed By Helm Charts option from the Deploy App window, once the app build is created. 

Procedure 
- In the App Resource Configuration window, specify the values for the following fields and click Next : 

- App Name : The default name of the application. 
Note: The app name should not be more than 48 characters. 

- BW Profile : This displays all the profiles that are available for the application EAR file. 

- NameSpace : The target namespace where the application is deployed. If you want to use a namespace different from the default data plane namespace, see Deploying App Outside Data Plane Namespace . 
- Chart Name : Specify the chart name of the app managed by Helm Chart. 
- Chart Version : Specify the chart version of the app managed by Helm Chart. 
- Tags : The tags to categorize the application. 
- Retain Failed App : If this checkbox is selected and the deployment fails, the app is retained, otherwise the app is not retained if the checkbox is not selected. 

Note: If no input is provided in the Chart Name and Chart Version fields, then the default name and version is considered during deployment. 

- In the YAML Editor, minimal helm values are shown with the Minimal toggle on. To view all the values, switch off the Minimal toggle. You can also add new app configuration details or edit the existing details. 
- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox and click Deploy App . 

Result After the TIBCO BusinessWorks6 (Containers) application is successfully deployed on the data plane and app ID is created. Click the respective boxes to View Apps Details , or View App Builds , or View Deployed Apps .


## Deploying App Outside Data Plane Namespace

You can deploy apps in different namespaces but these namespaces must be existing and accessible by the same service account used during the data plane registration. Use the following steps to add a namespace as resource in TIBCO Control Plane. 

Procedure 

Add a secondary namespace as resource in TIBCO Control Plane. For more information, see Managing Namespaces . 

What to do next 
After the preceding steps are completed, you can deploy an app in a namespace different from data plane namespace.


## Uploading Supplements for Plug-ins

Some TIBCO BusinessWorks6 (Containers) require third-party drivers or libraries to function. These files are called supplements. You must add the supplements to TIBCO Control Plane for the plug-ins to function. 

See the documentation for your plug-in or connector to determine if it must be supplemented, and how to obtain the files for the supplement. 

Procedure 
- Log in to TIBCO Control Plane . 
- Go to the Integration Capabilities page and click Upload Supplement . 
- In the Upload Supplement window, select a plug-in or driver from the dropdown list. 
- Drag your supplement archive onto the window. You can also click browse to upload and find the files on your system. 
- Click Upload selected file . 

Note: It is now possible to upload multiple supplements for any plug-in. 

The following plug-ins require uploading of supplements: 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Apache Kafka 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Big Data 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for BusinessConnect™ 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Microsoft Excel 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for TIBCO FTL® 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for ActiveSpaces® 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for SAP Solutions 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Siebel 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for PeopleSoft 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for OSIsoft PI System 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Oracle Tuxedo 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Oracle E-Business Suite 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for SAP HANA Database 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Google BigQuery 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Snowflake 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Google Cloud Storage 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for SmartMapper 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Change Data Capture 

Note: Refer to the respective plug-in documentation for the steps to generate required supplements. 

Subtopics


## Using Custom Plug-ins

The following is a procedure about how to use the custom plug-ins. 

Procedure 
- The following is a procedure about how to use the custom plug-ins. 
- Navigate to the TIBCO_HOME/bwce/palettes/<plug in name>/<plugin version> directory and zip the lib and runtime folders into <plugin name>.zip . 
- Generate the runtime.zip custom plug-in file using the plug-in development kit. 

- Create a .zip file called custom.zip , and place the runtime.zip custom plug-in file created in the Step 3 into it. You can also place multiple runtime.zip custom plug-in files inside the main custom.zip artifact.


## Using Custom Drivers

The following is a procedure about how to use the custom drivers. 

Procedure 
- Right-click an application module and navigate to Export > Plug-in Development > deployable Plug-ins and fragments , and then export this in a directory. 

This generates an OSGi jar (bundle), which is required to execute the application. 

- Generate the OSGi jar custom driver file. 

- Create a .zip called driver.zip , and place the OSGi jar file created in the Step 2 into it. You can also place multiple custom driver.jar files inside the main driver.zip artifact.


## Supplementing Drivers

To supplement Oracle-Thin Driver and EMS driver, create a .zip file. 

Note: While creating the .zip file, it is mandatory that all the .jar files are zipped directly into the zip folder with no parent folder inside the zipped folder. 

Oracle: 

Procedure 
- Install the driver with the bwinstall utility. 

- Zip up the contents of <BWCE_installation_directory>/<BWCE_Version>/config/drivers/shells/jdbc.oracle.runtime/runtime/plugins folder. This contains the com.tibco.bw.jdbc.datasourcefactory.oracle folder. 

- Name the file as oracle.zip and upload the zip file using the capability UI or capability API. 

EMS: 

Procedure 
- Zip the contents of required EMS directories at: 
<EMS_installation_directory>/EMS/components/shared/1.0.0/plugins folder. 

- Name the file ems.zip and upload the zip file using the capability UI or capability API.
