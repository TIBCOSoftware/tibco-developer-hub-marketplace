# Flogo: Managing TIBCO Flogo apps (Part 3)

## Upgrading an App

This feature is used to update the application, application properties, application connectors, and version without a restart of the application. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click the Flogo app that you want to upgrade from the listed apps. 

- On the upper-right corner, click menu . 

- Select the Upgrade Application option. 

Note: You cannot upgrade applications deployed with a custom Docker image using the TIBCO Platform Web UI. 

- On the Upload Files tab, either drag and drop the .json or .flogo file into the box, or click browse to upload to upload a file from your system. Then, click Upload Selected File . 

Note: 

- The file upload is optional. You are not required to upload a file. You can update the contribution details without updating the application details. 

- To deploy an app created locally in Visual Studio Code , upload the .flogo or .json file available in your workspace. 

- Click Next . 

- On the Select Versions tab, specify the values for the following fields: 

Field Description 

Application Details 

Application Build Name 
Specify the name of your application build. 

Default : The application build name is automatically retrieved from the uploaded .flogo or .json file in Step 6 . 

Note: When naming your application build, ensure that the name contains only lowercase letters (a-z), numeric characters (0-9), and hyphens (-). Hyphens must be placed in the middle of the name, not at the beginning or end. For example, abcdefg , 123458 , abcd458 , or 12-ab-4 are valid. Any other characters, such as uppercase letters, spaces, or special symbols, cause the deployment to fail. 

Flogo Version 
From the Flogo version dropdown, select the Flogo version that you want to work with. 

Default : The Flogo version specified in the application build. 

Application Tags 

Click the icon to add tags for your application to enhance searchability and categorization. 

Select Connectors/Custom Extensions version 

Refresh List 
Click to fetch the latest list of connector/extension versions. 

Default : The connector/extension version specified in the application build. 

<Connector/Extension> 
Choose the version of the connectors and custom extensions that you want to use with your application. 

If your application requires a connector that is not currently provisioned in the data plane, you are prompted to provision it. Click the provision the missing connector in another tab link. For more information, see Provisioning Flogo and Connectors . 

- In the YAML Configuration tab, enter the chart name and version in the Chart Name and Chart Version fields. You can add new application configuration details or edit existing details. 

Note: The YAML Configuration tab is available only for applications managed by Helm. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Next . 

- On the Resource Configuration tab: 

Note: The Resource Configuration tab is available only for applications managed by Flogo Provisioner. 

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

- Click Upgrade App . 

Result The Flogo application is upgraded and deployed on your data plane. On the Finished tab, you can click the respective buttons to view app builds, view deployed apps, or view app details.


## Exporting an App

You can export apps and use them as templates for development. Or, simply put them in a version control system such as GitHub. 

To export an app, perform the following steps: 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, select the FLOGO capability. 

- In the App Builds section, click menu next to the Flogo app that you want to export. 

- Click Export Flogo File . 

The exported app can be imported into TIBCO Flogo Extension for Visual Studio Code to edit the implementation and to create its new version.


## App Configuration Management

Note: The information in this section is applicable for an app executable only. 

Flogo allows you to externalize app configuration using app properties so that you can run the same app in different environments without modifying your app. It integrates with configuration management systems such as Consul, SNAPSHOT, and AWS Systems Manager Parameter Store to get the values of app properties at runtime. 

You can switch between configuration management systems without modifying your app. You can do this by running the configuration-management-system-specific environment variable from the Data Plane . Since the environment variables are set for the specific configuration management system, at runtime, the app connects to that specific configuration management system to pull the values for the app properties. 

For this, the engine variable FLOGO_APP_PROP_RECONFIGURE should be set to true for that particular app. 

You can test these features with FLOGO_APP_PROP_SNAPSHOTS engine variable. When you dynamically override the app properties while the flow is running, it takes the values from the snapshot if this variable is set to true . 

Subtopics


## AWS Systems Manager Parameter Store

Note: The information in this section is applicable for an app executable only. 

AWS Systems Manager Parameter Store is a capability provided by AWS Systems Manager for managing configuration data. You can use the Parameter Store to centrally store configuration parameters for your apps. 

Your Flogo app connects to the AWS Systems Manager Parameter Store server as its client. At runtime, you are required to provide the Parameter Store server connection details by setting the FLOGO_APP_PROPS_AWS environment variable for your app to connect to the Parameter Store server. You can set the FLOGO_APP_PROPS_AWS environment variable by manually entering the values as a JSON string. 

Subtopics


## Using the Parameter Store

Note: The information in this section is applicable for an app executable only. 

Below is a high-level workflow for using AWS Systems Manager Parameter Store with your Flogo app . 

Before you begin This topic assumes that you have an AWS account, have access to the AWS Systems Manager, and know how to use the AWS Systems Manager Parameter Store. Refer to the AWS documentation for the information on the AWS Systems Manager Parameter Store. 

To use the Parameter Store to override app properties set in Flogo , perform the following steps: 

Procedure 
- Build an app that has the app properties already configured in Flogo . 
- Configure the app properties that you want to override in the Parameter Store. At runtime, the app fetches these values from the Parameter Store and uses them to replace the default values that were set in the app. 
- Set the FLOGO_APP_PROPS_AWS environment variable to set the Parameter Store connection parameters from the Environmental Controls tab on the Data Plane . 

For example: 
FLOGO_APP_PROPS_AWS="{"access_key_id":"SECRET:XXXXXXXXXXXXX","secret_access_key":"SECRET:XXXXXXXXXXX", 
"session_token":"SECRET:XXXXXXXXX","region":"us-west-2", 
"param_prefix":"/MyFlogoApp/Dev/"}" 
When you hit the reconfigure API, it connects to the Parameter Store, and fetches the overridden values for the app properties from the Parameter Store. Only the values for properties that were configured in the Parameter Store are overridden. The remaining app properties get their values from the Environmental Controls dialog. 

See the Setting the Parameter Store Connection Parameters and Parameter Store Connection Parameters sections for details.


## Setting the Parameter Store Connection Parameters

Note: The information in this section is applicable for an app executable only. 

You can use the AWS Systems Manager Parameter Store to override the property value set in your Flogo app. You do so by creating the property in the Parameter Store and assigning it the value with which to override the default value set in the app. You can create a standalone property or a hierarchy (group) in which your property resides. 

Before you begin This document assumes that you have an AWS account and the Parameter Store and are familiar with its use. Refer to the AWS documentation for more information on the Parameter Store. 

To create a standalone property (without hierarchy), you simply enter the property name when creating it. To create a property within a hierarchy, enter the hierarchy in the following format when creating the property: <param_prefix> /< property_name > , where <param_prefix> is a meaningful string or hierarchy that serves as a path to the property name in Parameter Store and <property_name> is the name of the app property whose value you want to override. 

For example, in dev/Timer/Message and test/Timer/Message /dev/Timer and test/Timer are the <param_prefix> which could stand for the dev and test environments respectively, and Message is the key name. During runtime, you provide the <param_prefix> value, which tells your app the location in the Parameter Store from where to access the property values. 

Warning: 

- The parameter name in the Parameter Store must be identical to its counterpart (app property) in the Application Properties dialog in Flogo . If the parameter names do not match exactly, a warning message is displayed, and the app uses the default value that you configured for the property in Flogo . 

- A single app property, for example Message , is looked up by your app as either Message or <param_prefix>/Message in the Parameter Store. An app property within a hierarchy such as x.y.z is looked up as x/y/z or <param_prefix>/x/y/z in the Parameter Store. Note that the dot in the hierarchy is represented by a forward slash (/) in the Parameter Store. 

After you have configured the app properties in the Parameter Store, you need to set the environment variable FLOGO_APP_PROPS_AWS , with the Parameter Store connection parameters for your app to connect to the Parameter Store. When you set the environment variable, it triggers your app to run, which connects to the Parameter Store using the Parameter Store connection parameters you provided and pulls the app property values from the param_prefix location you set by matching the app property name with the param_name . Hence, the property names must be identical to the app property names defined in the Environmental Controls tab on the Data Plane . 

You can set the FLOGO_APP_PROPS_AWS environment variable by manually entering the values as a JSON string on the Engine Variables list on the Environmental Controls tab on the Data Plane . 

## If your Container is Not running on ECS or EKS 

If the container in which your app resides is running external to ECS, you must enter the values for access_key_id and secret_access_key parameters when setting the FLOGO_APP_PROPS_AWS environment variable. 

Entering the Parameter Store Values as a JSON string 

To enter the Parameter Store connection parameters as a JSON string, enter the parameters and their value using the comma delimiter. The following example illustrates how to set the values as JSON strings. This would be run from the location where your app resides: 
FLOGO_APP_PROPS_AWS="{"access_key_id":"SECRET:XXXXXXXXXXXXX", 
"secret_access_key":"SECRET:XXXXXXXXXXX", 
"region":"us-west-2", 
"param_prefix":"/MyFlogoApp/Dev/", 
"session_token": "IQoJARACGgw3NzcyODEwMjI2NDUiDI7FCJ5x2omxOgQsXyrfAiJaG9ETAVORjAmDvWkwZnbPInKElfW3 
DK7dd5kEU5Dsr4tGv0bck7fTJX8CXEr8xh5GkRbWIhPxoodaM+6/fB52XgQH8hmQ5IzigfJRJtq6VkaYg 
Jha7zaPhH0Yeb0y+bBFp1km5LwjZMpmWmhWy4/pc359mgdVCe9Xf2g6/kctLtQJHeiYxHEzYO/krZi1Xb 
kXTRI1tCMzHas0gp4bpk4ViUBLVljlFgZT3lFOgIO+fxil3fjjuTEg/ndSX7JtmKI="} 
Where /MyFlogoApp/Dev/ is the param_prefix (path to the properties) and SECRET is the encrypted version of the key or key_id obtained from the Parameter Store. 

This connects to the Parameter Store, pulls the values for the properties, and overrides the default values that were set in the app. 

For a description of the parameters, see Parameter Store Connection Parameters . 

## If your Container is running on ECS or EKS 

In case your Flogo apps are running in ECS and intend to use the EC2 instance credentials, set use_iam_role to true . The values for access_key_id and secret_access_key are gathered from the running container. Ensure that the ECS task has permission to access the param store. 

The IAM role that you use must have permissions to access one or more parameters from the AWS Systems Manager Parameter Store. The following policy must be configured for the IAM role: 

{
"Version":"2012-10-17",
"Statement":[
{
"Action":[
"ssm: GetParamaters ",
"ssm: GetParamatersByPath ",
],
"Effect":"Allow",
"Resource":"*"
}
]
} 

The following is an example of how to set the FLOGO_APP_PROPS_AWS environment variable when your container is running on ECS. Notice that the values for access_key_id and secret_access_key are omitted: 

FLOGO_APP_PROPS_AWS="{\"use_iam_role\":true, \"region\":\"us-west-2\"}" ./Timer-darwin-amd64
