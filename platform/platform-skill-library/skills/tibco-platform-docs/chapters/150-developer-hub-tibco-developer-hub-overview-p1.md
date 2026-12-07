# Developer Hub: TIBCO Developer Hub Overview (Part 1)

## TIBCO Developer Hub Overview

Using a developer portal is an essential part of platform engineering. TIBCO® Developer Hub is the developer portal. It is a one-stop portal that has a centralized catalog, which restores order to microservices and infrastructure, and ships code. As a part of the platform team, you can use it to standardize the development approaches and help the developers focus on creating business value. 

With TIBCO Developer Hub , you can build new development assets using the templates, manage CI/CD build pipelines, and find technical documentation and its owners. Also, you can find existing systems, integration flows, APIs, and other developed assets. The following image describes the core concepts of TIBCO Developer Hub . These concepts are based on the backstage concepts. 

Note: TIBCO Developer Hub is created from an open platform Backstage . Before you start working in the TIBCO Developer Hub , learn the key concepts and features of Backstage. 

Subtopics


## Provisioning TIBCO Developer Hub from TIBCO Control Plane

# Provisioning TIBCO Developer Hub from TIBCO Control Plane 

To provision the TIBCO Developer Hub capability from TIBCO Control Plane , ensure you have a registered data plane in the TIBCO Control Plane . 

Note: You can provision the TIBCO Developer Hub capability only once per data plane. 

Before you begin 

- Update Ingress Controller and Storage Class or Database Resource options. For more information, see Managing Resources . 

You can use custom PostgreSQL database to store data for TIBCO Developer Hub by selecting Database Resource option. You can either select Storage Class or Database Resource. Storage class for default inbuilt PostgreSQL database or Database resource for custom PostgreSQL database. 

Note: The path prefix for TIBCO Developer Hub is fixed to /tibco/hub and it cannot be changed. 

Note: If you use the same Fully Qualified Domain Name (FQDN) for two different data planes in the same region or different regions, it can lead to failures during the provisioning process. 

- You can integrate TIBCO Developer Hub with GitHub when provisioning (if needed), see GitHub . 

Procedure 
- On the TIBCO Control Plane , click the Data Planes menu from the sidebar. Then, go to your registered data plane and click Provision a Capability . 

- To provision TIBCO Developer Hub , select the correct version from the dropdown and click Start . 

- On the Resources tab, select the correct Storage Class or Database Resource and Ingress Controller . 

- On the Configuration tab, enter a unique developer hub name. The other information, such as Developer Hub Version Number , Host Name , and Ingress Class Name populates based on the given details on the Resources tab. 

Enter the Kubernetes Secret Object . This Kubernetes Secret should contain all the environment variables specified in the custom config YAML file. Accept the TIBCO End-User Agreement and click Next . 

Note: The host name should not contain any special characters or spaces. 

Note: Your Kubernetes Secret and custom config file must contain the GitHub Org token for GitHub with the TIBCO Developer Hub and should be added when you are performing the provisioning process. 

- On the Custom Configuration tab, you can upload the custom config file (YAML file) if any. To add a new custom config file without leaving the provisioning process, click Select New File . Use the YAML editor to make any changes, and click Next . 

- On the Confirmation tab, review all the information. 

- On the Provisioning tab, click Next to start the provisioning process. Wait for a few minutes until the provisioning process completes. To view the provisioned instance, click Go to Developer Hub . To view the provisioned TIBCO Developer Hub in data plane, click Go back to Data Plane . 

Note: Users must have View Applications or Manage Applications permissions to access the TIBCO Developer Hub . Refer to Permissions from TIBCO Control Plane . 

What to do next After completing the provisioning process, you can view the Developer Hub menu in the TIBCO Control Plane . To see all the available instances of your developer hub, click the Developer Hub menu. 

You can also view the provisioned developer hub instance from its data plane. Go to Data Planes . Click Go to the Data Plane of a data plane where you have provisioned the TIBCO Developer Hub capability. 

In Capabilities, click the provisioned developer hub instance to see the details like developer hub name, version, and host name. To edit the provisioned developer hub configurations, click Update Configuration . On the Edit or Update Configuration , you can edit the configuration information. You can also edit the Kubernates Secret Object if required. Click Update Configuration to begin the provisioning in the Provisioning tab. 

Note: You cannot edit the app.baseurl and backend.baseurl in the Update Configuration. Also, be careful when are modifying the application config file as it can break the working functionality. 

To sign in directly to the provisioned instance, click the hostname URL. You can also copy the URL and log in to your developer hub instance through the TIBCO sign-in credentials . After signing in, see Home Dashboard Overview . 

Subtopics


## Postgres Database Config

# PostgreSQL Database Config 

When provisioning TIBCO Developer Hub, you can choose either storage class or Database resource. 

## Storage Class 

If you choose Storage Class, it deploys a Bitnami PostgreSQL database with quick default settings. The database configuration pluginDivisionMode is "database" here. Individual databases are created for each plug-in. 

Note: The PostgreSQL database bundled with the TIBCO Developer Hub uses default settings, which cannot be changed. You can select a database resource by providing the details and use a custom PostgreSQL database as per your requirement. 

## Database Resource 

If you choose Database resource, it deploys a Bitnami PostgreSQL database with the configuration provided by you when creating the Database resource. In this way, you can use a custom PostgreSQL database connection. It uses the following configuration in the app-config.yaml file. 
database:
client: pg
pluginDivisionMode: schema
connection:
database: <User provided database name in Database resource>
host: <User provided database host in Database resource>
port: <User provided database port in Database resource>
user: <User provided database username in Database resource>
password: <User provided database password in Database resource> 
A specified database is created, if it does not exist. The user provided in the Database resource must have permission to create and list databases with other required permissions to read and write data to the database. In this case, a database with the name as "postgres" is required by TIBCO Developer Hub. Ensure that the database exists, else create a database with the name as "postgres". 

The database configuration pluginDivisionMode is "schema" here. Individual schemas are created for each plug-in under one database, provided in the Database resource database name section. 

Note: SSL connection to a custom external database is not supported. 

## Troubleshooting 

If connection to a custom external database fails due to any reason, provisioning is successful, but Kubernetes pod for TIBCO Developer Hub crashes with error. TIBCO Developer Hub is not accessible. You must check the pod log and verify the connection details provided in Database resource. 

Note: Ensure the database name "postgres" exists and accessible through the connection details provided in the Database resource.


## Adding the Organization Name

You can add your organization's name when provisioning or updating the TIBCO Developer Hub . 

Add the following fields to your custom config file. 
organization:
name: {Your Organization Name} 

---------------------------------- 
For example; 

organization:
name: ACME Organization 

The following image shows how your organization's name appears in the TIBCO Developer Hub .


## Adding Multiple Control Planes

You can add multiple Control Planes when provisioning or updating the TIBCO Developer Hub. 

Add the following fields to your custom config file. 
secondaryControlPlanes:
- name: Development Control Plane
url: https://<development-control-plane-url>
id: dev
- name: Staging Control Plane
url: https://<staging-control-plane-url>
id: staging
- name: Production Control Plane
url: https://<production-control-plane-url>
id: prod 
Note: Provide the complete URL for Control Plane. 

The following image shows how multiple Control Planes are displayed in TIBCO Developer Hub. 

By default, the Control Plane menu in the left navigation redirects to the Primary Control Plane where TIBCO Developer Hub is provisioned. 

After applying the configuration for adding multiple Control Planes, clicking the Control Plane menu in the left navigation will open a panel showing the configured Control Planes along with the ‘Primary Control Plane’. Clicking on the links will redirect to respective Control Planes as provided in the configuration URL.


## Configuring TIBCO Developer Hub MCP Server

TIBCO Developer Hub MCP server provides tools that allow MCP-compatible clients, such as AI assistants, to interact with your developer portal. These interactions include querying the software catalog and creating new software from templates. The MCP server is disabled by default. 

## Enabling or Disabling the MCP Server 

You can enable the MCP server using the tibco.mcpActions.enabled property. This property is false by default. 

To enable the MCP server, add the following field to your custom configuration file: 
tibco:
mcpActions:
enabled: true 

## Naming the MCP Server (Optional) 

You can provide an optional display name and description for the MCP server. Use the top-level mcpActions block: 
mcpActions:
name: 'TIBCO® Developer Hub'
description: 'Tools for managing your software catalog, creating new services from templates, and exploring your developer portal' 

## Configuring Individual MCP Tools 

Configure individual MCP options to control which tools the MCP server exposes. Use the mcpActions.servers block with a filter on each server. This includes or excludes specific actions. 
mcpActions:
servers:
catalog:
name: 'Backstage Catalog'
description: 'Tools for interacting with the software catalog'
filter:
include:
- id: 'catalog:*'
scaffolder:
name: 'Backstage Scaffolder'
description: 'Tools for creating new software from templates'
filter:
include:
- id: 'scaffolder:*' 
This example demonstrates two configurations: 

- The catalog server exposes all catalog tools (catalog:*). These tools allow clients to interact with the software catalog. 

- The scaffolder server exposes all scaffolder tools (scaffolder:*). These tools allow clients to create new software from templates. 

To disable a set of tools, remove its server entry or adjust its filter. This ensures the tools are no longer included. 

After enabling the MCP server for the TIBCO Developer Hub, you can find the MCP endpoint here: 
<DEV_HUB_URL>/api/mcp-actions/v1 
Use this in your MCP client configuration: 
"dev-hub": {
"type": "http",
"url": "http://localhost:7007/api/mcp-actions/v1",
"headers": {
"Authorization": "Bearer ${DEV_HUB_MCP_TOKEN}"
}
} 
Where the token is your Control Plane OAuth token. For more information on how to generate OAuth token, see Generating Access Tokens . 

For more information about configuring the MCP server for the TIBCO Developer Hub, see this Backstage documentation .


## Upgrading TIBCO Developer Hub Capability

When a new version of TIBCO Developer Hub is available, you can see an Upgrade available message on
its card. You must upgrade to access new features but your data is safe. 

Before you begin 
You must have Manage Capability permission. For more information, see Permissions . 

Procedure 
- Click the Data Planes menu from the sidebar and click Go to Data Plane to navigate to the data plane details page. 

- To upgrade a capability on the capability card, click Upgrade available . The Capability Upgrades tab displays. 

- To upgrade to the new capability version, click Upgrade now next to the version that you want to upgrade to.
Click Yes, upgrade to confirm. The Capability Upgrade wizard opens. 

- On the Upgrade version , you can view the capability version to which you are upgrading. Click Next . 

- On Confirmation , you can confirm the upgrade version of the capability and view the details of the previous version. Click Upgrade capability and click Yes, upgrade to confirm. 

Note: Upgrading to a new version of TIBCO Developer Hub overrides the currently installed custom version. 

- On Upgrading your TIBCO Developer Hub , wait a few minutes to upgrade the capability. To see an installed upgraded version instance, click Go to Developer Hub . To see the upgraded version details, click Go back to the Capability Instance page . 

What to do next After completing the upgrade, you can see the message Upgrade Completed Successfully . On TIBCO Developer Hub Details, you can view upgraded version details, such as developer hub name, version name, host name, and Kubernetes secret object name.
