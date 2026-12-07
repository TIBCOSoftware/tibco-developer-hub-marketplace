# BW6: Managing TIBCO BusinessWorks6 (Containers) applications (Part 2)

## Configuring App Variables

On the Environment Controls tab, you can use the late-bind property values for a TIBCO BusinessWorks6 (Containers) on the App Details page. 

For TIBCO BusinessWorks6 (Containers) apps, you can configure the following variables: 

• Application Variables 

• Engine Variables 

Note: 

- The Add and Delete variable options on the Application Variables tab does not display. 
- The application properties must be tokenized to configure them on data plane deployment. For more information, see Tokenizing Application Properties 

## Application Variables 

New application variables for TIBCO BusinessWorks6 (Containers) apps can be added in TIBCO Business Studio for BusinessWorks . Ensure you tokenize the newly created application variables. For more information, see Tokenizing Application Properties 

You can perform the following task: 

- Modifying Application Variable Values 

## Modifying Application Variable Values 

To view and change the Application variables: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Environmental Controls tab. 

- Click Application Variables . 

- Select the application properties profile from the Profile dropdown. This dropdown populates the list of all the profiles available in the application EAR file. 

- To change a variable, click the displayed value and enter a new value. 

- After you have made changes, the No Updates to Push text in the upper right changes to two links: Discard changes and Push updates . Click Push updates to restart the app with the new values, or click Discard changes to discard the changes made. 

## Engine Variables 

New engine variables for TIBCO BusinessWorks6 (Containers) apps can be added in TIBCO Business Studio for BusinessWorks . Ensure you tokenize the newly created engine variables. For more information, see Tokenizing Application Properties . 

Note: In TIBCO Business Studio for BusinessWorks , the Engine Variables are called System Properties. 

You can perform the following tasks: 

- Adding Custom Engine Variables 

- Modifying Engine Variable Values 
- Deleting Custom Variables 

## Refreshing App Variables 

TIBCO BusinessWorks6 (Containers) apps have application variables and engine variables. For running apps, use the Refresh App Properties button on the Engine Variables tab to dynamically update Application Variables configured in third-party configuration or credential management solutions without restarting the application. The refresh process retrieves properties from third-party configuration management or credential management solutions. 

When using the Refresh App Properties button, you may encounter the following messages: 

Message Description 

Application Properties updated successfully. The app is running and the third-party configuration management or credential management solutions are configured. 

No configuration or credential management configured with the application. 
The app is stopped and third-party configuration management or credential management solutions are configured. 

The app is running, but third-party configuration or credential management solutions are not configured. 

Failed to update application properties. The app is stopped, but third-party configuration or credential management solutions are configured. 

## Engine Variables List 

Under the App Details > Environment Controls > Engine variables pane, the values for the following variables can be changed: 

Engine Variables Description 

BW_LOGGER_OVERRIDES Overrides the default values for different logger properties. If you want to set multiple logger levels, you can set them one by one, separated by whitespace. 

BW_ENGINE_THREADCOUNT Overrides the default value for the bw.engine.threadcount property. 

BW_ENGINE_STEPCOUNT 
Overrides the value for the bw.engine.stepcount property. 

BW_OTEL_TRACES_ENABLED 
Overrides the values for the bw.engine.opentelemetry.trace.enable property. By default, it is False . 

## Adding Custom Engine Variables 

You can also add your own custom variables in the Engine variables pane for TIBCO BusinessWorks6 (Containers) apps. 

To add or change a custom variable: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Environmental Controls tab. 

- Click Engine Variables . 

- Click the Add Variable button. 

- New properties appear at the bottom of the list. Add the name and value of the variable. You can select the Type as String or Password . 

Note: By default, the type is String. 

- Click Push Updates . 

Note: If you are using credential or configuration management system, you can add the environment variable specific to these solutions as custom engine variables. For more information, see Environment Variable for Docker . 

## Modifying Engine Variable Values 

To view and change the engine variable, perform the same steps mentioned in the Modifying Application Variable Values . For Step 4, instead of Application Variables , click Engine Variables . 

## Deleting Custom Variables 

To delete a custom property or variable: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Environmental Controls tab. 

- Click Engine Variables . 

- On the right side of the variable, a trash icon opens. 

- Click the trash can, then click Push Updates .


## Configuring Resource Configurations

To add resource configurations related to CPU and Memory: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Environmental Controls tab. 

- On the Resource Allocation tab, the existing configurations details are displayed. To update the values, specify the details for the following fields: 

CPU Requests : The minimum guaranteed amount of CPU reserved for a container. 

CPU Limits : The maximum guaranteed amount of CPU used by a container. 

Memory Requests : The minimum guaranteed amount of memory reserved for a container. 

Memory Limits : The maximum guaranteed amount of memory used by a container. 

Note: Memory Requests and Memory Limits allows only Integers with suffix such as Ei, Pi, Ti, Gi, Mi, Ki For Example: 1Gi


## Upgrading TIBCO BusinessWorks6 (Containers) Application

To upgrade an existing TIBCO BusinessWorks6 (Containers) application to a new version or new base image or profile or to add a new application ear, perform the given procedure. 

Before you begin If you are uploading a new application ear, ensure the application name is the same as the application you are upgrading. 

Procedure 
- On the Data Plane Details page, go to the Applications pane and select a TIBCO BusinessWorks6 (Containers) application. 
- Once the TIBCO BusinessWorks6 (Containers) application opens, click the icon and select the Upgrade Application option on the top right corner. 
- On the Upgrade Application page, in the Upload Files pane, in the Select Application files to Upload , drag your .ear file onto the box or click browse to upload to find and open your .ear file. You can also use an existing build ID of the TIBCO BusinessWorks6 (Containers) application. Click Next . 
- In the Select Versions tab, add new values for the following fields from their respective dropdowns: 

- BWCE Version : The TIBCO BusinessWorks6 (Containers) version. 
- Base Image : The base images supported by the TIBCO BusinessWorks6 (Containers) versions. 
- BW Profile : The profile of the new .ear file 
- Build Tags : The tags to categorize the application. 
- Select versions of required plugins : Displays the plug-ins provisioned for the existing TIBCO BusinessWorks6 (Containers) application. If the plug-ins are not provisioned then it is advised to provision each of the missing plug-ins. 

- In the Resource Configuration tab, enable the Auto Scaling Configuration button to auto scale an application and specify the values for the following fields: 

Note: This tab is available only when the application is managed by BW Provisioner. 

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

- In the YAML Configuration tab, add the chart name and version of the helm charts in the Chart Name and Chart Version fields. You can add new app configuration details or edit any existing details. 

Note: This tab is available only when the application is managed by Helm. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox and click Upgrade . 

Result In the Finished window, after the application is deployed successfully, click the respective boxes to View Apps Details , or View App Builds , or View Deployed Apps . 

Subtopics


## Upgrading TIBCO BusinessWorks6 (Containers) and TIBCO BusinessWorks6 (Containers) Plug-ins Version

To upgrade an existing TIBCO BusinessWorks6 (Containers) and TIBCO BusinessWorks6 (Containers) plug-in to a new version, perform the given procedure. 

Procedure 
- On the TIBCO BusinessWorks6 (Containers) capabilities page, go to the Available TIBCO Software & Plugins On This Data Plane pane and select the Check for new versions option. 

- Select the New Version Available option for the plug-in you want to upgrade. 

- On the Upgrade BWCE Plugins window, select the new version of the plug-in and click Upgrade . 

Result After the new version of the TIBCO BusinessWorks6 (Containers) and TIBCO BusinessWorks6 (Containers) plug-in is upgraded, you can see them on the TIBCO BusinessWorks6 (Containers) capabilities page in the Available TIBCO Software & Plugins On This Data Plane pane.
