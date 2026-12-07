# Release Notes (Part 1)

## Release Notes

Subtopics


## New Features

The following features have been added in this release of TIBCO Control Plane and capabilities. 

## New Features in 1.22.0 

## TIBCO Control Plane 

Customizing Resources for Infrastructure Components 

You can customize key resources such as CPU, memory, and storage for infrastructure components on your Kubernetes and Control Tower data planes. A YAML editor appears on the data plane configuration page, allowing you to override the default resource values. For more information, see Customizing Recipe Configuration for Kubernetes Data Planes . 

On-Demand Installation of Infrastructure Components 

When a Control Tower data plane connects to TIBCO Control Plane , only the baseline infrastructure components required for core functionality are provisioned automatically. Additional components such as the Hawk Console and BW Adapter are not installed unless your active capabilities require them. This approach optimizes resource utilization for a data plane. You can install any remaining components when required from the data plane configuration page. For more information, see Installing Infrastructure Components . 

Application Operator Permission has been added 

The Application Operator permission is now available. Users with this permission can: 

- Start, stop, restart, and scale applications. Deleting applications is not allowed. 
- Configure environment variables for applications. 

The permission can be scoped to a specific namespace within a data plane. When namespace-scoped, users can perform the above operations only for applications within the assigned namespaces. For more information, see Permissions . 

Support for Downloading Application Logs 

You can download the application logs from the TIBCO Control Plane UI and use them to troubleshoot issues. You do not need access to the log server to download the logs. You can download History logs as plain text or CSV. The downloaded file contains the logs that match the time range and filters applied in the History Logs viewer. You can download real-time logs in text format. For more information, see Downloading Application Logs . 

Support for Amazon Bedrock in TESSA™ 

TESSA™ can now run model calls on Amazon Bedrock in your own AWS account. Previously, TESSA™ supported only a customer-provided OpenAI API key, which it stored. With Amazon Bedrock, TESSA™ stays in the TIBCO control plane while model calls run, and are billed, in your AWS account. You can switch between OpenAI and Amazon Bedrock at any time. For more information, see Configuring Amazon Bedrock . 

Support for TIBCO Enterprise Message Service MCP server in TESSA™ 

You can now interact with TIBCO Enterprise Message Service capability by using TESSA™ . 

## TIBCO BusinessWorks™ 6 (Containers) 

- Two new alert categories, Instance Count and App Status , are now available in alert rules for BW6 (Containers) applications. Use Instance Count to alert on the number of running application instances, and App Status to alert on the application state ( Running , Stopped , Scaling , or Unknown ). Each category has its own set of operators and value controls. 
- The BW6 (Containers) capability now supports the Application Operator permission. Users with this permission, including namespace-scoped users, can start, stop, and manually scale applications, and update their environment variables. Deploying, upgrading, deleting, and auto-scaling applications are not allowed. 

## TIBCO BusinessWorks™ 5 (Containers) 

- The Processes tab now provides Zoom In , Zoom Out , and Reset controls for process diagrams, making large and complex diagrams easier to read and navigate. 

- Two new alert categories, Instance Count and App Status , are now available in alert rules for BW5 (Containers) applications. Use Instance Count to alert on the number of running application instances, and App Status to alert on the application state ( Running , Stopped , Scaling , or Unknown ). Each category has its own set of operators and value controls. 

- The BW5 (Containers) capability now supports the Application Operator permission. Users with this permission, including namespace-scoped users, can start, stop, and manually scale applications, and update their environment variables. Deploying, upgrading, deleting, and auto-scaling applications are not allowed. 

- A new API has been introduced under the API Docs section to support a few actionable hawk methods on the application instances which were earlier exposed using the /commands on the port 8090. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

- RESTful APIs are now available for managing and monitoring TIBCO BusinessWorks™ 5 on-premise applications through Control Tower. The APIs are served under /cp/bw5/v1/ct and cover applications, domains, machines, monitoring, installed software, plugins, and rulebases. You can explore and run the APIs from Swagger UI, and use them through the CLI and the TIBCO BusinessWorks™ Model Context Protocol (MCP) Server. 
- The TIBCO BusinessWorks™ Model Context Protocol (MCP) Server now provides read-only tools for TIBCO BusinessWorks™ 5 on-premise applications managed through Control Tower. You can use natural-language prompts to query domains, applications, service instances, and other Control Tower resources; for example, to list the domains in a data plane or the running service instances. 

## TIBCO Flogo Capability 

Password Type for Engine Variables 

You can now select password as the type when you add an engine variable on the Environment Controls > Engine Variables tab of the app details page. The variable value is masked in the UI. 

Connector Supplements in TIBCO Platform Deployment ZIP File 

The build-tp-deployment command of the Flogo App Build CLI can now include connector supplements in the generated build.zip file when you package a Flogo app for deployment on TIBCO Control Plane. For more information, see Building Flogo App Executable and Docker Image Using Flogo - App Build CLI . 

## TIBCO Enterprise Message Service™ Capability 

- For Kubernetes data planes, the default credentials of the EMS Capability User Interface are now based on the Data Plane Manager permission. Control Plane users without Data Plane Manager permission for the data plane of the EMS capability default to view-only access. 

All Control Plane users default to view-only access for Control Tower registered EMS servers. 

- Control Plane users can temporarily log into a TIBCO Enterprise Message Service™ server using alternate EMS credentials through the EMS Capability User Interface.


## Migration and Compatibility

The following information provides migration procedures and a compatibility matrix for this release of TIBCO Control Plane and capabilities. 

## TIBCO Control Plane and Data Plane 

For more information on upgrading from an earlier version of TIBCO Control Plane to version 1.22.0 , see Upgrades . 

You must do a TIBCO Control Plane upgrade first before data plane upgrade. After TIBCO Control Plane upgrade, you will see an upgrade available message on UI for data planes and capabilities. After upgrading to the latest TIBCO Control Plane version, it is recommended to have data plane (infrastructure components) on the latest version to ensure that all capabilities and services are running without any issues. 

## Capabilities Compatibility 

To ensure proper functionality, after upgrading to the latest TIBCO Control Plane version, upgrade capability to the latest version. 

The current version of capabilities is compatible with the following data plane and TIBCO Control Plane versions. 

Capability 

Capability Version 

Minimum Data Plane / 

Infrastructure Components Version 

Minimum Control Plane Version 

TIBCO Flogo Capability 
1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.20.0 1.20.0 1.20.0 

1.19.0 1.19.0 1.19.0 

1.18.0 1.18.0 1.18.0 

1.17.0 1.15.0 1.15.0 

1.16.0 1.15.0 1.15.0 

1.15.0 1.15.0 1.15.0 

1.14.0 1.12.0 1.14.0 

TIBCO BusinessWorks 5 (Containers) 
1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.20.0 1.20.0 1.20.0 

1.19.0 1.19.0 1.19.0 

1.18.0 1.18.0 1.18.0 

1.17.0 1.15.0 1.15.0 

1.16.0 1.15.0 1.15.0 

1.15.0 1.15.0 1.15.0 

1.14.0 1.12.0 1.14.0 

1.13.0 

1.12.0 

1.13.0 

TIBCO BusinessWorks 6 (Containers) 
1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.20.0 1.20.0 1.20.0 

1.19.0 1.19.0 1.19.0 

1.18.0 1.18.0 1.18.0 

1.17.0 1.15.0 1.15.0 

1.16.0 1.15.0 1.15.0 

1.15.0 1.15.0 1.15.0 

1.14.0 1.12.0 1.14.0 

TIBCO Enterprise Message Service Capability 1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.19.0 1.19.0 1.19.0 

1.15.0 1.15.0 1.15.0 

1.13.* 

1.13.0 

1.13.0 

1.12.0 

1.12.0 

1.12.0 

1.11.0 

1.11.0 

1.11.0 

TIBCO Enterprise Message Service MCP Capability 1.22.0 1.22.0 1.22.0 

TIBCO ActiveSpaces® 1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.19.0 1.19.0 1.19.0 

TIBCO Developer Hub 
1.22.0 1.22.0 1.22.0 

1.21.0 1.21.0 1.21.0 

1.20.0 1.20.0 1.20.0 

1.19.0 1.19.0 1.19.0 

1.18.0 1.17.0 1.17.0 

1.17.0 1.17.0 1.17.0 

1.16.0 1.15.0 1.16.0 

1.15.0 1.15.0 1.15.0 

1.14.0 1.12.0 1.12.0 

## TIBCO Flogo Capability 

- Starting TIBCO Flogo capability version 1.16.0, the Flogo provisioner includes a forward compatibility check. The apps developed with a specific version of Flogo can only be built using an equal or later version of the Flogo runtime provisioned in data plane. 

For example, an app created with TIBCO Flogo® Extension for Visual Studio Code 2.26.2 fails to build if the Flogo version in data plane is 2.26.1 or older. To build the app successfully, you must provision Flogo 2.26.2 or a later version. 

- TIBCO Flogo capability versions 1.13.0 and below are incompatible with TIBCO Flogo 2.26.0. To use TIBCO Flogo version 2.26.0, you must upgrade the TIBCO Flogo capability to version 1.14.0. 

- To enable readOnlyRootFilesystem for a flogo application container, the flogo app build must use the TIBCO Flogo version 2.25.11 or higher. 

- Custom Flogo extensions built using APIs from the github.com/TIBCOSoftware/flogo-lib repository are not compatible with TIBCO Flogo® Extension for Visual Studio Code and TIBCO Flogo capability on TIBCO® Control Plane. To ensure compatibility, custom extension source code must be migrated to use APIs from the github.com/project-flogo/core repository ( https://github.com/project-flogo/core ). 

In case of any issues, reach out to support@tibco.com . 

## TIBCO Enterprise Message Service™ Capability 

- A data plane must have activation configured before an EMS capability can be provisioned. Provisioning does not complete if activation is not configured. In earlier releases provisioning completed, but the server did not come online and remained in the red state. 

- The default TIBCO GEMS™ user has changed. 

- The Traefik, NGINX, and HAProxy ingress controllers are supported, and the Traefik Gateway API implementation is supported. 

- TIBCO Enterprise Message Service™ capability supports the corresponding version of the Data Plane and Control Plane. Earlier versions of Control Plane and Data Plane used with this capability might result in new features not being enabled until Data Plane is upgraded. 

- TIBCO Enterprise Message Service™ capability supports upgrades between n-2 versions of the capability. For example, you can upgrade between capability versions 1.10.0 and 1.12.0. 

- TIBCO GEMS™ requires a minimum of TIBCO Enterprise Message Service™ 10.4.x when running in a Control Tower Data Plane. 

- TIBCO Enterprise Message Service™ capability uses the following product versions: 

- TIBCO Enterprise Message Service™ 10.5.1 

- TIBCO FTL 7.3.0 

## TIBCO Enterprise Message Service™ MCP capability 

TIBCO Enterprise Message Service™ MCP capability requires a TIBCO Enterprise Message Service™ capability at version 1.21 or later. Earlier capability versions are not supported. 

## TIBCO ActiveSpaces® 

TIBCO ActiveSpaces® Capability uses the following product versions: 

- TIBCO ActiveSpaces® 5.2.0


## Changes in Functionality

The following changes in functionality have been made in this release of TIBCO Control Plane and capabilities. 

## TIBCO Enterprise Message Service™ Capability 

- The server registration YAML no longer requires registrationUser . When omitted, the messaging component of Control Tower data planes validates that the necessary user exists and has sufficient permissions on that server. 

- HawkConsole must now be installed on a Control Tower data plane before registering a TIBCO Enterprise Message Service™ server.


## Deprecated and Removed Features

The following features have been removed in this release of TIBCO Control Plane . 

## TIBCO Control Plane 

Support for NGINX Ingress Controller 

Due to the NGINX Ingress Controller community ending active development, its usage is now removed from TIBCO Operated Control Plane. While customers may choose to continue using it in their own deployments, TIBCO no longer officially supports or recommends its use with TIBCO Control Plane and Data planes.


## Closed Issues

The following issues have been fixed in this release of TIBCO Control Plane and capabilities. 

## TIBCO Control Plane 

Key Summary 

PCP-24968 
When you update an existing LDAP configuration, LDAP users cannot log in and receive an "Access Denied" error, even though the LDAP server connection is successful and the LDAP group permissions were already configured. 

PCP-24894 In the Update user permission to Control Plane wizard (User Management > Assign Permissions), the ActiveSpaces capability incorrectly appears as an assignable capability for the Application Manager and Application Viewer roles. ActiveSpaces must be excluded from these roles, consistent with how EMS is already excluded. 

PCP-24555 When using the tibcop CLI to provision the EMS capability, the --ems-use flag used to specify the Kubernetes environment (Dev or Prod) is not accepted by the Control Plane server in version 1.21. As a result, EMS cannot be provisioned with the Production Kubernetes environment through the CLI. 

PCP-19009 Certain application metric observability cards display data from namespaces for which a user does not have specific capability permissions. 

## TIBCO BusinessWorks™ 6 (Containers) 

Key 

Description 

BWCE-9413 
Commands requiring arguments do not work in the interactive mode. 

## TIBCO BusinessWorks™ 5 (Containers) 

Key 

Summary 

BW-21331 Commands requiring arguments do not work in the interactive mode. 

## TIBCO Flogo Capability 

Key Summary 

FLOGO-19184 When you exposed a Flogo app through the Gateway API, you could not create its HTTPRoute without a hostname. This prevented the Gateway listener from performing hostname matching on its own. 

FLOGO-19610 When you deployed a TIBCO Flogo application on TIBCO Platform, engine variables did not support the password data type. 

FLOGO-18866 
The public endpoint URL for a WebSocket application deployed on TIBCO Platform was incorrect.
