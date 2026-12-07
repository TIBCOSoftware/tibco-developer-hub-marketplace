# Flogo: Provisioning and Upgrading TIBCO Flogo Capability (Part 2)

## Supplements for TIBCO Flogo Connectors

Some TIBCO Flogo® connectors require third-party drivers or libraries to function. These files are called supplements. You must add the supplement to the TIBCO Control Plane for the connector to function. This only needs to be done once per organization. 

See the documentation for your connector to determine if it needs to be supplemented and how to obtain the files for the supplement. 

## Uploading Supplements 

Note: The default maximum size for a supplement to be uploaded is 120 MB. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, select the FLOGO capability. 

- In the Available Supplements section, click Upload Supplements . 

- In the Upload Supplements dialog, select a connector or driver from the dropdown list. 

- Drag and drop your supplement archive to the designated area or click browse to upload to locate the file on your system and click Open to upload the selected file. 

Note: 

- For the Oracle Database connector, the supplement file must be named oracle.zip . 

- For the IBM-MQ connector, the supplement file must be named ibm-mq.tar.gz . 

- For the SAP Solutions connector, the supplement file must be named nwrfcsdk.zip . 

- For the IBM-DB2 connector, the supplement file must be named linuxx64_odbc_cli.tar.gz . 

Each supplement shown has the following details: 

- Name 

- File 

- Date Uploaded 

- Uploaded By 

Note: To upload the supplements on TIBCO Control Center in an on-premises setup, ensure that you increase the file upload size limit in the Ingress Controller in your Control Plane cluster. 
For the nginx ingress controller, increase the file upload size by adding the proxy-body-size: " <size in mb> " property under the data section to your ConfigMap for your ingress controller. The POD restart is required for the change to take effect. 

For example: 
apiVersion: v1 
kind: ConfigMap 
metadata: 
annotations: 
meta.helm.sh/release-name: dp-config-aws-ingress 
meta.helm.sh/release-namespace: ingress-system 
creationTimestamp: "2024-04-18T09:46:03Z" 
labels: 
app.kubernetes.io/component: controller 
app.kubernetes.io/instance: dp-config-aws-ingress 
app.kubernetes.io/managed-by: Helm 
app.kubernetes.io/name: ingress-nginx 
app.kubernetes.io/part-of: ingress-nginx 
app.kubernetes.io/version: 1.8.2 
helm.sh/chart: ingress-nginx-4.7.2 
name: dp-config-aws-ingress-ingress-nginx-controller 
namespace: ingress-system 
resourceVersion: "16819718" 
uid: 2c0802df-8de3-4450-a04d-1342be9a02da 
data: 
allow-snippet-annotations: "true" 
use-forwarded-headers: "true" 
proxy-body-size: "150m" 

## Deleting Supplements 

To delete an outdated supplement, perform the following steps: 

Procedure 
- In the Available Supplements section, find the desired supplement. 

- Click the Delete icon next to the supplement.


## App Details Page

The App Details page provides comprehensive information about your deployed application. The page displays the following items for the selected app: 

Item Description 

Data Plane Name The name of the data plane where the application is deployed. Click to return to the Data Plane page. 

Namespace The namespace of the data plane. 

App Name The name of the application. Click the Edit icon to rename the application. 

Endpoints Displays whether the network endpoints are public or private for accessing the application. 

Tags 
The tags added to the app. Using
tags for your applications enhances searchability and categorization. 

Click the icon to view, add, edit, or delete tags. 

Note: Apps deployed from Visual Studio Code using the TIBCO Platform runtime are tagged with the tag. 

Instances 

The number of active instances of the application. 

To scale the application, hover over the number of instances, use the arrows to adjust the desired number, and then click Scale . 

Auto Scaling 
This option is displayed only if auto scaling is configured. 

To view or modify auto scaling configurations for an app, click Auto Scaling . To change configurations, set Minimum Replica , Maximum Replica , Target CPU Utilization (%) , and Target Memory Utilization (%) , and then click Push Updates . 

Managed Apps deployed using a Helm chart are identified by this label. This label indicates that the app deployment
is managed through Helm, providing clear identification of Helm-managed
applications. 

Status Indicates the current state of the application. The available statuses are: Unknown, Stopped, Scaling, Not Found, and Running. 

Start Click to start the application. The button changes to Stop once the application is running. 

Stop Click to stop the application. The button changes to Start once the application is no longer running. 

Link Developer Hub Component 

Click to link the connection between this application and a corresponding component in your Developer Hub or GitHub repository. 

To link the app to a Developer Hub Component: 

- Click the Link Developer Hub Component link. 

- In the Link Name field, enter a descriptive name for the link. 

- In the Developer Hub Component URL field, provide the URL of the corresponding component in your Developer Hub. 

- Click Link to establish the connection. 

Go to Developer Hub 
Click to access the linked Developer Hub component. 

To edit the Developer Hub Component URL: 

- Hover over the Go to Developer Hub link. 

- Click Edit Link . 

- In the Link Developer Hub Component dialog, edit the Link Name and Developer Hub Component URL . 

- Click Link . 

To unlink the Developer Hub Component URL, click the Delete icon next to Go to Developer Hub . 

Last Modified The date and time when the application was last modified. 

## Hamburger Menu Items 

The hamburger menu contains the following items: 

Item Description 

Set Endpoint Visibility 
Use this option to configure the application's endpoint visibility as either Private or Public. You can also assign a distinct Fully Qualified Domain Name (FQDN) by selecting the desired ingress or define a new FQDN directly for the application. 

When you select this option, the Set Endpoint Visibility dialog opens. 

In the dialog: 

- From the Ingress Controller Name table, select the desired Ingress Controller. 

- Specify FQDN (Host) and Service Path Prefix . 

- Use the Visibility toggle to switch between Public and Private . 

At the bottom of the dialog, the following buttons are available: 

- Save Changes : Saves the changes and closes the dialog. 
- Cancel : Discards the changes and closes the dialog. 

Note: When you configure an endpoint as Private , the values specified for Ingress Controller Name , FQDN (Host) , and Service Path Prefix are ignored during deployment. 

To view the endpoint information for Flogo apps, see Viewing Endpoint Details . 

Restart Application Click to restart the application. 
Note: Restart Applicaton is not displayed if the app is in Stopped state. 

Upgrade Application Click to upgrade the application to the new version of the Flogo application. 

Enable Auto Scaling 
This option is displayed only if auto scaling is not configured. 

To enable auto scaling for an app, click Enable Auto Scaling . In the Auto Scaling Configuration dialog, set Minimum Replica , Maximum Replica , Target CPU Utilization (%) , and Target Memory Utilization (%) , and then click Push Updates . 

Disable Auto Scaling 
This option is displayed only if auto scaling is configured. 

To disable auto scaling, click Disable Auto Scaling , and then click Push Updates . 

When you disable auto scaling, the app reverts to the number of instances configured before auto scaling was enabled. 

App Information Click to view application metadata including: Application Created By, Application Last Modified By, Build Name, Build ID, Build Author, Flogo Version, Base Image Tag (or Custom Image Tag for applications built using custom Docker image), Original App Name, and App Version. 

## Endpoints Tab 

Displays a list of an app's endpoint URLs for the app.
For more information, see Viewing Endpoint Details . 

## Monitoring Tab 

Displays performance metrics, such as CPU and memory usage, network throughput, and up-time for the apps. For more information, see Viewing Monitoring Details . 

## Environmental Controls Tab 

This tab displays subtabs for Application variables and Engine variables, which display the current values of app properties for Flogo apps. For more information, see Viewing Environment Variables . 

## Logs Tab 

This tab displays logs for your Flogo app . You can view logs as a scrolling real-time display, or select a time range to view historical logs. For more information, see Viewing Logs . 

## Traces Tab 

Displays traces for your Flogo app . For more information, see Viewing Traces .
