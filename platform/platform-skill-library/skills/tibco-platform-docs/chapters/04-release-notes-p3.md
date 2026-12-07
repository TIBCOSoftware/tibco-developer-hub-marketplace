# Release Notes (Part 3)

## Previous Versions Release Notes

## Previous Versions New Features 

Version 1.21.0 

## TIBCO Control Plane 

Support for Kubernetes Secret for Custom Container Registry 

You can now use Kubernetes secret for authentication to custom container registry. This is alternative for using username and password. Ensure that Kubernetes secret is created in all data plane namespaces. For more information, see Registering a Kubernetes Cluster . 

Optional Hybrid Connectivity Enhancements 

You can now enable or disable hybrid connectivity at data plane level. Earlier it was available as global Control Plane-level setting only. In addition to this, you can bring your own ingress controller or Gateway API Controller for data plane. Earlier only in-built HAProxy ingress controller was supported for data plane. This is different from Route resource for capability. For more information, see Registering a Kubernetes Cluster . 

Native Control Tower 

The Native Control Tower is a lightweight data plane that runs directly on a host operating system — no Kubernetes, no containers, and no container orchestrator required. Packaged as a single Go binary, it turns any supported host into a data plane in under 15 minutes. It is designed for teams that manage TIBCO middleware on bare metal or virtual machines and need centralized monitoring and management without adopting Kubernetes. The Native Control Tower runs alongside the existing Kubernetes-based Control Tower, and both deployment types are supported and appear as separate options during data plane registration. Native Control Tower feature is currently available as Preview and is supported on Linux x86_64 Operating System. For more information, see Native Control Tower . 

Support for Write Operations in TESSA 

TESSA can now perform write operations — actions that change the state of your deployment, such as scaling an application, starting or stopping a service, or updating a configuration. Write operations are disabled by default and must be enabled at the subscription level by a subscription owner before any user can perform them. Individual tools can be configured with write operation guardrails, including: allow all the time, ask once per session, ask every time, or ask every time with a one-time password (OTP) verification before execution. For more information, see Write Operations . 

TIBCO MCP Hub for Self-hosted TIBCO Control Plane 

TIBCO MCP Hub is now available for self-hosted TIBCO Control Plane. You install it by deploying the tibco-cp-mcp-hub chart into the namespace where your Control Plane runs, and then enabling MCP Hub in the TIBCO Control Plane UI. For more information, see Installing TIBCO MCP Hub . 

Maintenance Mode 

SREs and platform administrators can now put the Control Plane into a read-only state during planned maintenance windows. In this mode, all user-initiated write operations are blocked while read operations continue to function normally. Internal system processes, including running apps, monitoring agents and Data Plane Proxy, are unaffected and continue to operate. Maintenance Mode is managed from the Settings page in TIBCO Platform Console. For more information, see Maintenance Mode . 

System Notification Banner 

Administrators can now configure a System Notification Banner to communicate upcoming release information, scheduled maintenance alerts, or general notices on the login pages. The System Notification Banner operates independently of maintenance mode and is managed from the Settings section in TIBCO Platform Console. For more information, see System Notification Banner . 

## TIBCO BusinessWorks™ 6 (Containers) 

- When creating an alert for BW6 (Containers) applications, you can now choose All applications or Specific applications; and select one or more applications from a searchable list. All applications remains the default, so existing alerts are unchanged. 

- You can now enable and disable process starters for BW6 (Containers) applications (deployed using TIBCO ActiveMatrix BusinessWorks™ 6.12.0 HF-004 or later) from App Details > Engine Variables in the Control Plane UI. 

## TIBCO BusinessWorks™ 5 (Containers) 

- Config Management is now supported for non-password fields in Shared Resources and select activity fields. For a complete list of supported resources and fields, see the TIBCO BusinessWorks™ 5 (Containers) guide in TIBCO® Control Plane documentation. 

- You can now enable or disable Process Starters from TIBCO Control Plane . By default, all Process Starters are enabled. This option is available in the Engine Variables sub-tab under Environmental Controls. 

- You can now configure alerts for specific applications in addition to configuring alerts for all applications in the BW5 Containers capability. 

- A Refresh App Properties button is now available on the Engine Variables sub-tab under Environmental Controls to support Hot Update. 

- Hot Update is now supported for Shared Resources and select activity fields. For more information, see the TIBCO BusinessWorks™ 5 (Containers) guide in TIBCO® Control Plane documentation. 

- A new API for Hot Update is now available in the API Docs section of the BW5 Containers capability. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

- Control Tower – TIBCO BusinessWorks™ 5: On-Premise API

RESTful wrapper APIs are now available for managing and monitoring TIBCO BusinessWorks™ 5 on-premise applications. Endpoints are served under /cp/bw5/v1/ct and support consumption via Swagger UI, CLI, and MCP server. 
- Process Diagram Viewer for TIBCO BusinessWorks™ 5 Applications: The Control Plane UI now displays process diagrams for TIBCO BusinessWorks™ 5 service instances. 
- Manage BW5 Application Properties from Control Plane: You can now enable or disable traces, metrics, and logs for a BW5 application directly from the Control Plane UI, without switching to the virtual machine. Application properties from the application.tra file are exposed under the Properties tab of the service instance, where you can update and push changes, then restart the instance — all from one place. 

## TIBCO Enterprise Message Service™ Capability 

- Redesigned provisioning and upgrade wizard for EMS capability. 

- After an EMS capability is successfully provisioned, TIBCO GEMS™ dashboard for that capability opens automatically. 

## TIBCO Enterprise Message Service™ MCP Capability 

This release introduces TIBCO Enterprise Message Service™ MCP capability. This capability provides a Model Context Protocol server for TIBCO Enterprise Message Service™. A data plane supports one TIBCO Enterprise Message Service™ MCP capability. 

Version 1.20.0 

## TIBCO Control Plane 

Introducing MCP Hub 

This release introduces MCP Hub, the central management console within TIBCO Control Plane for your Model Context Protocol (MCP) infrastructure. MCP Hub simplifies the deployment and management of MCP components, and its built-in MCP Gateway lets you enforce guardrails and manage plugins for your MCP servers, virtual tools and virtual servers — giving teams centralized control and governance over how agents access tools and data. This feature is currently available for TIBCO Operated Control Plane and it is available as Preview. For more information, see TIBCO MCP Hub Overview . 

Support for TIBCO Control Plane Rollback 

In case of any failures during upgrade, you can rollback to the previous TIBCO Control Plane version you have upgraded from. For more information, see Control Plane Rollback . 

OTLP Exporter with Custom Headers 

You now have the ability to configure the OTLP exporter to support custom headers. This enhancement provides greater flexibility when you integrate with various observability platforms. For more information, see Configuring Observability Resource . 

## TIBCO Flogo Capability 

Dedicated Kubernetes Jobs for Application Builds 

Application builds now run in dedicated Kubernetes jobs with independently configurable CPU, memory, queue, and timeout settings. This improves parallel build performance and prevents builds from competing for flogoprovisioner resources. For more information, see Provisioning and Upgrading Flogo Capability . 

## TIBCO Developer Hub 

Introducing MCP Catalog 

MCP Catalog is a dedicated registry for Model Context Protocol (MCP) servers within your organization. This catalog allows you to browse registered servers, review their exposed tools, resources, and prompts, and register new servers. You can access it by enabling Advanced navigation mode in the user preferences. The catalog also supports adding MCP servers by importing definitions from running servers or registering existing catalog-info.yaml files, and it offers a detailed view for each server, including declared and live capabilities. For more information, see MCP Catalog . 

Version 1.19.0 

## TIBCO Control Plane 

Introducing TIBCO Enterprise Smart System Agent (TESSA™) 

This release introduces TIBCO Enterprise Smart System Agent (TESSA™) . TESSA simplifies how you interact with the TIBCO Control Plane, data plane, and its capabilities. TESSA allows you to use natural language to interact with your environment. You no longer need to navigate multiple dashboards and tools. TESSA streamlines operations by providing direct answers to your questions. This feature is currently available for TIBCO Operated Control Plane US region only and is available as Preview. For more information, see TESSA Overview . 

TIBCO ActiveSpaces Capability Added 

Starting with this release, TIBCO ActiveSpaces® capability can now be provisioned in a Kubernetes data plane. This capability provides a high performance, highly available data grid and vector store. For more information, see Provisioning TIBCO ActiveSpaces® Capability . 

Introducing TIBCO Platform Infra MCP Server 

This release introduces TIBCO Platform Infra MCP Server. This capability deploys a secure, read-only MCP (Model Context Protocol) server on each data plane. This allows TESSA (TIBCO's AI assistant) to run kubectl and helm commands for real-time troubleshooting and diagnostics without requiring direct cluster access for end users. For more information, see TIBCO Platform Infra MCP Server 

PromQL Observability Card Added 

In this release, PromQL observability cards are added. You can add PromQL Instant Query card and PromQL Range Query Card. The PromQL card allows users to run custom PromQL (Prometheus Query Language) queries directly within the Control Plane Observability dashboard. For more information, see PromQL Card . 

## TIBCO BusinessWorks™ 6 (Containers) 

- Starting this release, you can manage auto-discovered apps deployed both via Helm or non-Helm mechanism from TIBCO Platform. 

## TIBCO BusinessWorks™ 5 (Containers) 

- Starting this release, support for Custom Tags has been added for OTel traces for each activity. 
- A new OpenJDK BaseImage (Eclipse Temurin OpenJDK + Red Hat UBI 10 minimal) for BW5 (Containers) has been added from this release. 

- The type of "Group" is now identifiable in BW5 (Containers) to match it with BW5 standalone design/pattern. 

- Starting this release, for Password fields in Shared Resources, support for the following is provided in BW5 (Containers): 

- AWS Secrets Manager feature (Credential Management) 
- HashiCorp Vault feature (Credential Management) 
- CyberArk Enterprise feature (Credential Management) 

For more information, see TIBCO BusinessWorks™ 5 (Containers) guide in TIBCO® Control Plane . 

- We have added support for Custom Adapter Upload functionality from this release. 

## TIBCO ActiveMatrix BusinessWorks™ 6 

Starting this release, you can manage BusinessWorks 6 agents using Role-Based Access Control (RBAC). Now you have the ability to assign permissions to users at the agent level. The users can either view or manage agent resources based on the roles assigned to them. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

- Staring this release, support for Custom Tags has been added for OTel traces for each activity. 

## TIBCO Flogo Capability 

Bulk Build Tagging, Untagging, and Cleanup API 

A new bulk build lifecycle API is available to tag, untag, or clean up unused builds by age using DELETE /v1/dp/builds with ageInDays and mode parameters. 

This helps you validate builds before deletion by tagging and reviewing them first, then cleaning them up in a controlled manner. 

Builds that are in use are excluded from these operations, and builds tagged with DoNotDelete are protected during cleanup. For more information, see Application and Build Management APIs . 

TIBCO Flogo® Connector for SAP HANA Database 

A new connector for SAP HANA Database is now available, enabling Flogo applications to connect to and interact with SAP HANA databases. 

Concurrent Execution of Parallel Flow Branches 

A new engine variable, FLOGO_FLOW_EXECUTE_BRANCHES_CONCURRENTLY , enables concurrent execution of activities across parallel transition branches within a flow. When set to true , activities on parallel branches execute simultaneously instead of sequentially, improving performance for I/O-bound and CPU-intensive workloads. For more information, see Viewing Environmental Controls . 

Configurable app-init Init Container Resources 

Capability managers can now configure CPU and memory resource requests and limits for the app-init init container at the Flogo provisioner level using the APP_INIT_CPU_REQUEST , APP_INIT_MEMORY_REQUEST , APP_INIT_CPU_LIMIT , and APP_INIT_MEMORY_LIMIT keys in the flogoprovisioner Helm chart values. For more information, see Configuring app-init Init Container Resources . 

## TIBCO Developer Hub 

Backstage Version Upgrade 

Backstage version is upgraded from 1.41.1 to 1.51.0. 

Introducing TIBCO Developer Hub MCP Server 
This release introduces TIBCO Developer Hub MCP server. You can use this MCP server to access and control all your TIBCO Developer Hub related workflows. 

## TIBCO Enterprise Message Service™ Capability 

- You can now provision, update, upgrade, and refresh an EMS capability using public API support. 

- You can modify EMS server properties on the Servers page of the capability user interface. 

- The Transports page of the capability user interface displays Kafka transports. 

## TIBCO ActiveSpaces® Capability 

- You can provision TIBCO ActiveSpaces® in a Kubernetes data plane. This capability offers a high-performance, highly available data grid and vector store. 
- A new user interface allows you to view the health and status of all provisioned ActiveSpaces grids. You can manage them with an in-browser, interactive administrator CLI. 
- A new card on the observability dashboard shows a health overview of all ActiveSpaces instances. 
- A public API allows you to provision, update, upgrade, and refresh an ActiveSpaces capability. 

Version 1.18.0 

## TIBCO Control Plane 

Gateway API Controller Support for Control Tower data plane 

Gateway API Controller is now supported for Control Tower data planes. For more information, see Gateway API Controller . 

Alert Viewer 

You can now use the new Alerts Audit Trail, a dedicated page within the UI. It provides a historical record of system health and rule performance. This feature helps you monitor and understand alert-related events. For more information, see Alerts Audit Trail . 

Namespace-Level RBAC for Data Planes 

This release introduces namespace-level RBAC access control within Kubernetes data planes. Namespaces are now data plane-level resources explicitly managed by the user under the Data Plane Configuration > Resources section. The permission assignment screens have been updated for Application Manager and Application Viewer roles only. These roles now include Capability and Namespace picker dropdowns for granular control. For more information, see Managing Namespaces . 

Configuring Email Server from TIBCO Platform Console 

Email server configuration is moved from the tibco-cp-base chart value to TIBCO Platform Console UI. You must configure an email server from TIBCO Platform Console to send and receive emails in TIBCO Control Plane . For more information, see Configuring Email Server . 

## TIBCO BusinessWorks™ 6 (Containers) 

- Traefik is now supported as a Gateway API controller for the BW6 (Containers) capabilities. Users can expose BW6 (Containers) application endpoints publicly using the Traefik Gateway API controller.

In addition, an Other option is now available as a Gateway API controller type for BW6 (Containers) capabilities and their application endpoints. Selecting Other allows users to use any third-party Gateway API controller already installed in their cluster environment. 

## TIBCO BusinessWorks™ 5 (Containers) 

- Traefik is now supported as a Gateway API controller for the BW5 (Containers) capabilities. Users can expose BW5 (Containers) application endpoints publicly using the Traefik Gateway API controller.

In addition, an Other option is now available as a Gateway API controller type for BW5 (Containers) capabilities and their application endpoints. Selecting Other allows users to use any third-party Gateway API controller already installed in their cluster environment. 
- With 1.18.0 release an open source automation tool, bw5toCE would be available for end users to help migrate them their existing TIBCO BW5 Administrator applications to the TIBCO Platform. 

## TIBCO Flogo Capability 

Support for Traefik Gateway API on Kubernetes Data Planes 

You can now leverage Traefik Gateway API support for Kubernetes data planes. This feature extends gateway controller capabilities, allowing Fligo applications to utilize Traefik gateways without requiring code changes in provisioners or Helm charts. This streamlines the deployment and management of your gateway configurations. For more information, see Gateway API Controllers for TIBCO Flogo . 

Support for NetScaler Gateway 

This release adds support for the Citrix Kubernetes API Gateway, specifically the NetScaler Gateway, at the data plane level. This enhancement allows you to expose Flogo application endpoints through the NetScaler Gateway, providing robust management and secure exposure of your services within a Kubernetes environment. For more information, see Gateway API Controllers for TIBCO Flogo . 

Namespace-level RBAC Enforcement 

This feature introduces Role-Based Access Control (RBAC) at the namespace level for Application Manager and Application Viewer roles. Users can now only deploy or view applications within namespaces for which they have explicit permissions, enhancing security and control. This also restricts Application Managers from creating new namespaces during the application deployment workflow. For more information, see Namespace-Level Permission Enforcement . 

## TIBCO Developer Hub 

Self Service Flows 

Self-service flows provide building blocks to create customizable templates. These templates design end-to-end flows for performing a series of actions on the TIBCO platform. This feature allows for modular task execution through platform APIs. Key examples include automating application deployment, importing platform applications into Developer Hub, and setting up B2B partners. For more information, see Self Service Flows . 

Version 1.17.0 

## TIBCO Control Plane 

Webhook Receiver for Alerts 

This release introduces a new Webhook receiver for alert notification. This feature allows you to integrate alert notifications with external systems using a standardized JSON payload. For more information, see Configuring Webhook Notification Receiver . 

OpenSearch Support for Observability 

This release introduces support for OpenSearch, enabling you to use OpenSearch for Jaeger traces and service logs. This enhancement provides greater flexibility in your observability stack. For more information, see OpenSearch Index Templates . 

Capability Update API 

A new API has been added that allows you to update existing capability instances using a PUT method. 

Platform API to Upgrade Capability Instances 

This release introduces a new Platform API that allows you to upgrade capability instances. This enhancement simplifies the upgrade process for various TIBCO capabilities. 

## TIBCO BusinessWorks™ 6 (Containers) 

- Now users can set their customized fluentbit configurations while provisioning or updating the BW6 (Containers) Capability. This is supported for capability version 1.17.0 and above. 

## TIBCO ActiveMatrix BusinessWorks™ 6 

Now you have the ability to create, manage, configure, and delete entities like Domain, AppSpace, AppNode, Application Archives, Applications, Machines, Agents, and Installations via the TIBCO Control Plane. Starting this release, you can perform the following operations by using TIBCO Control Plane UI: 

- Agent Management 

- View registered BW6 Agent Networks, including associated domains, agents, machines, and installations 
- List Agents, machines, and installations with comprehensive details (such as status, version, OS, IP, location, and so on), supporting pagination, filtering, and global refresh 

- Domain Management 

- List BW6 Domains with key details (such as name, description, entity counts) 
- Create a new domain 
- Create a backup of an Existing Domain 
- Delete a domain 

- Application Archive Management 

- Upload, Configure, Deploy, Download, and Delete Application Archives 
- View details related to application archives like deployed applications, appspaces, application components, processes, deployment history 

- AppSpace Management 

- View AppSpace lists with name, min-nodes, status, actions (start/stop), deployment state, applications/appnodes/agents counts 
- Create, Delete, and Update AppSpaces 
- Deploy applications to an Appspace, and also view and manage AppNodes, Agents, Machines, Installations, and Command History for every AppSpace 

- AppNode Management 

- View the AppSpace list with name, status, appspace, actions (start/stop), config state, up time, applications counts 
- Create, Delete, and Update AppNodes 
- Perform lifecycle operations such as start/stop on the AppNode, update AppNode Properties, manage Application Instances, collect and download AppNode data, view AppNode Command History for Audit 

- Application Management 

- View the Application list with name, version, deployed appspace, status, actions (start/stop), application instances count 
- Perform operations such as updating application and application instance properties, managing application instances, appnodes, endpoints, components, processes, undeploying an application 
- For the Audit, you can utilize the Application Command History and the Execution History view 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

- Starting this release, you can view the application history under the Application Configuration section. Under the History tab, you can view the audit trail of application lifecycle operations such as deploy and undeploy. 

## TIBCO BusinessWorks™ 5 (Containers) 

- Now users can set their customized fluentbit configurations while provisioning or updating the BW5 (Containers) Capability. This is supported for capability version 1.17.0 and above. 
- A new endpoint on port 8090 under /commands which involves exposing Hawk Methods via a REST API in BW5CE has been introduced supporting a subset of 31 Hawk methods, excluding asynchronous and sensitive operations. 

## TIBCO Flogo Capability 

Fluentbit Configuration 

You can now configure Fluentbit via Helm chart values. For more information, see Configuring Fluent Bit for TIBCO Flogo in a Dataplane . 

Flogo Capability Recipe Customization 

You can now customize Flogo capability recipes when provisioning or updating the capability. This enhancement provides a recipe editor, allowing you to modify the YAML configuration directly. This feature simplifies the management of specific deployment requirements for your Flogo applications, such as resource allocations. For more information, see Provisioning and Upgrading TIBCO Flogo Capability and Updating TIBCO Flogo Capability Configuration . 

Newly Supported Connectors 

This release introduces support for the following connectors: 

- TIBCO Flogo® Connector for Google Cloud Storage 

- TIBCO Flogo® Connector for TIBCO ActiveSpaces® 

- TIBCO Flogo® Connector for TIBCO FTL® 

Version 1.16.0 

## TIBCO Control Plane 

Viewing License Details and License Expiration Notifications 

This release introduces enhanced license management capabilities. You can now easily view your license details and receive timely notifications for upcoming expirations. After you upload a license file, the UI displays the license details such as File name, Customer name, Expiration date, and Product list. You receive a notification on UI when a license expires within 90, 30, or 7 days. For more information, see Activation . 

## TIBCO BusinessWorks™ 6 (Containers) 

- For BW6 (Containers) capability, we are providing support for AI plugin 6.0.0. The Retrieval-Augmented Generation (RAG) Palette, part of this plug-in, facilitates retrieval-augmented generation by chunking large datasets, inserting processed data into a vector database, and retrieving relevant information to deliver context-aware AI responses grounded in private datasets. 
Note: This plugin is currently in Preview mode. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

This release adds support for the following new features: 

- Gain deeper insights into your BW5 applications with new integrated access to Historical Logs and Audit History, streamlining root-cause analysis and system auditing. 
Note: This is NOT applicable for adapters. 

- A new Metrics view now features interactive time-series charts for CPU and Memory utilization alongside successful and failed execution details, providing real-time visual insights into application health. 
- Enhanced Domain display cards now feature clear permission indicators, allowing users to instantly identify their 'Read' or 'Write' access levels at a glance. 
- Users will now be able to see a banner on “All Applications” page after clicking on a Domain which alerts the user if their product license is bound to expire in the coming 90 days or less. 

## TIBCO BusinessWorks™ 5 (Containers) 

This release adds support for: 

- Custom Base Image functionality 
- CyberArk Conjur Credential Management feature for password field in OOTB palette activities and shared resources at run-time 

## TIBCO Flogo Capability 

Flogo App Deployment with Init and Sidecar Containers 

Flogo applications can now include initContainer and sidecar container sections within the values.yaml file during Helm chart deployments.. For more information, see Deploying a Flogo App using Helm Charts . 

Added --all flag to flogo:list-connectors and flogo:list-flogo-versions Commands 

The flogo:list-connectors and flogo:list-flogo-versions commands now support an --all flag. 

- Use the tibcop flogo:list-connectors --all command to list all flogo connectors including non-provisioned connectors. 

- Use the tibcop flogo:list-flogo-versions --all command to list all Flogo versions including non-provisioned versions from the control plane. 

For more information, see TIBCO Flogo Commands Reference . 

Flogo Capability API Supports Connector/Custom Extension Version Selection 

The TIBCO Flogo Capability API POST /v1/dp/builds is now enhanced to allow you to specify versions for connectors and custom extensions when building Flogo applications. This enhancement provides control over the dependencies of your Flogo applications, ensuring you use the desired versions. For more information, see Application and Build Management APIs . 

Customizable Flogo Provisioner Resources in Helm Chart 

You can now customize resource requests and limits for the Flogo Provisioner component when deploying with the tibco-cp-flogo Helm chart. This enhancement allows you to override hardcoded resource settings by specifying values in the parent Helm chart's values.yaml file, providing granular control over your deployment resources. For more information, see Installing tibco-cp-flogo chart . 

## TIBCO Developer Hub 

Ability to Update TIBCO Developer Hub URL 

You can now modify the Developer URL through the UI. You can add new ingress controllers, such as HAProxy, to manage traffic for your Developer URL. Alternatively, you can choose to use existing ingress controllers that are already set up in your environment. You can update the Kubernetes secret object that is associated with your Developer URL. This ensures secure and proper configuration of your URL settings. 

Version 1.15.0 

Option to Enable or Disable the Hybrid Connectivity 

By default, TIBCO Control Plane uses hybrid connectivity to connect to data plane. You have now option to disable the hybrid connectivity. You must ensure that your data plane is directly reachable from the Control Plane before disabling. For more information, see Registering a Data Plane . 

Support for Gateway API Controller 

TIBCO Control Plane now supports Gateway API Controllers. The Kubernetes Gateway API standardizes traffic routing in Kubernetes clusters. For more information, see Gateway API Controller . 

Simplified DNS Naming Structure for TIBCO Control Plane 

TIBCO Control Plane now owns the first level subdomain, for example, controlplane.company.com . TIBCO Control Plane no longer owns the first three subdomain levels. You can configure the TIBCO Platform Console host prefix by using the adminHostPrefix property. The default value is admin. For more information, see Configuring TIBCO Control Plane Helm Chart Values . 

OpenShift Router Support for Control Tower Data Plane 

OpenShift Router is supported as an Ingress Controller for the Control Tower data plane. 

Ability to add multiple observability dashboards 

You can now add multiple observability dashboards and switch between them. For more information, see Adding Multiple Dashboards . 

Enhanced header across the Control Plane UI 

This release introduces an enhanced header across the Control Plane UI, improving navigation and access to contextual information. This provides a more consistent and informative user interface on various pages. 

New Data Plane View Options and Search Functionality 

On the Data Planes page, two display views for data planes have been introduced: a new stacked view and the existing grid view. Additionally, filter and search box have been added on the Data Planes page, which will be useful with a large number of data planes. 

Platform API End-to-End Automation 

The Platform API updates introduce a new API on the TIBCO Platform Console primarily for creating subscriptions, configuring external IDPs, and configuring OAuth. New options include getting an initial token with a specific validity time during subscription creation and granting all permissions to an initial control plane owner. New Platform APIs enable end-to-end automation for creating subscriptions and configuring external IDPs, allowing for environment setup without manual intervention. 

Platform CLI Custom Developer Hub URL support 

The Platform CLI now allows users to specify a custom developer hub URL, which facilitates end-to-end migration by enabling the movement of entities to a local environment. A key requirement for local setup is to ensure that the backend API URL (port 7070) is configured and authentication is disabled. 

Version 1.14.0 

## TIBCO Control Plane 

Permission Assignment for Domains in Control Tower 

Users can now be granted either READ (view-only) or WRITE (full management) access to specific domains in Control Tower data plane, ensuring that they can only interact with resources according to the permissions assigned. For more information, see Role-Based Access Control (RBAC) for Domains in Control Tower . 

Introducing Teams In User Management 

TIBCO Control Plane now includes team management features, allowing you to create new teams, assign individual users or other teams, and manage their permissions. You can efficiently update team member details, modify team names, and adjust team permissions. For more information, see Managing Teams . 

Support for LDAP IdP 

TIBCO Control Plane now supports LDAP as an Identity Provider (IdP), offering an alternative to SAML for user authentication and management. This enhancement allows you to configure LDAP connections directly within the Control Plane, providing flexibility in managing user identities and group permissions. For more information, (for TIBCO Operated Control Plane ), see Configuring Single Sign-On and (for self-hosted TIBCO Control Plane ), see Configure IdP . 

New Business Activities card has been added 

This release introduces a new "Business Activities" card in Observability dashboard, providing enhanced capabilities for tracing and monitoring business processes across multiple applications. Gain visibility into complex business activities, such as "purchase order processing," by tracing their flow across different applications within your environment. This functionality is enabled through a TIBCO Flogo® Connector for TIBCO® AuditSafe. For more information, see Business Activities . 

Simplified Platform CLI installation by using a single executable file 

You can now download and install Platform CLI by using single executable file. 

Provisioning TIBCO BusinessWorks 5 (Containers) Capability by using CLI 

You can provision TIBCO BusinessWorks 5 (Containers) Capability by using tibcop tplatform:provision-capability command. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

This release adds support for the following new features for BW5 apps via TIBCO Control Plane: 

- Ability to configure Events for Machines and Service Instances. 
- Ability to upload Hawk RuleBase file for Machines and Service Instances. 
- Ability to enable/disable Process Starters for BW5 applications via TIBCO Control Plane. 
- Ability to view Active Alerts for Process Archives and Machines. 

## TIBCO BusinessWorks™ 5 (Containers) 

Starting this release, we've added support for the plugins listed below: 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Mobile Integration 

## TIBCO Flogo Capability 

New CLI Command for Build Status 

You can now check the build status of a Flogo application using the new flogo:get-build-status CLI command. For more information, see TIBCO Flogo Commands Reference . 

New API for Build Status 

A new API endpoint, GET /v1/dp/builds/{buildId}/status , has been added to retrieve the build status for a given build ID. For more information, see Application and Build Management APIs . 

In-product Activation 

Flogo applications now support in-product (local) activation and TIBCO® Activation Service (TAS). Users can upload a license file either at the TIBCO Control Plane’s Global Configuration level or within the Data Plane configuration. The uploaded license will then be applied across Flogo applications. Upgrade your Flogo capability to the latest version to use this feature. 

Version 1.13.0 

AI in TIBCO Control Plane 

You can now use TIBCO Control Plane MCP server and Capability MCP servers to connect AI applications to TIBCO Control Plane. This gives AI applications the ability to process TIBCO Control Plane, data plane, and capabilities data by using natural language interactions. The following MCP servers are introduced: 

Control Plane MCP Servers 

- TIBCO® Control Plane Model Context Protocol (MCP) Server: Access and control your Control Plane related workflows 

- Observability Model Context Protocol (MCP) Server: Access and control your Observability-related workflows 

Capability MCP Servers 

- TIBCO BusinessWorks™ Model Context Protocol (MCP) Server: Access and control all your BW5 (Containers) or BW6 (Containers) related workflows. 

- TIBCO Flogo® Model Context Protocol (MCP) Server: Access and control all your TIBCO Flogo related workflows. 

For more information, see TIBCO Control Plane MCP Server (Tech Preview) . 

Consolidated Platform Base Chart and Decoupled Capability Charts 

- Consolidated Platform Base Chart (tibco-cp-base) : The platform-bootstrap chart has now been merged into the platform-base chart. The new, unified chart is named tibco-cp-base. This consolidation streamlines the installation and management of Control Plane components. 

- Decoupled Capability Charts : All capability-specific charts have been decoupled from the platform-base (now tibco-cp-base) chart. This allows for more flexible and independent deployment and management of individual capabilities, providing greater control for your TIBCO environment. 

For more information, see Upgrading TIBCO Control Plane . 

Support for File-based License Activation 

TIBCO Control Plane now provides an option of In-Product Activation (local activation). You can upload your license file in TIBCO Control Plane. This configuration can be used by capabilities for activation by using license file. For more information, see Activation . 

Audit History Card has been added on Observability dashboard 

This release introduces the new Audit History card. Audit history card displays audit trail of events occurring within your business processes. This provides enhanced visibility and auditing capabilities into your business processes. For more information, see Audit History . 

Upgrade Commands for Secondary Namespaces are displayed on UI 

To upgrade infrastructure components in secondary namespaces configured, commands are displayed on Upgrade/ Rollback page in TIBCO Control Plane UI. You can also download script to run those commands. Similarly, commands are displayed on Refresh Infrastructure Components page to refresh infrastructure components in secondary namespaces. For more information, see Upgrading Infrastructure Components and Refreshing Infrastructure Components 

Support for Traefik ingress controller for Control Tower Data Plane 

Traefik ingress controller is now supported for Control Tower data plane. 

Version 1.12.0 

## TIBCO BusinessWorks™ 6 (Containers) 

- Starting this release, Custom init and sidecar container support is added for BW6 (Containers) apps. 

- With this release, we have added support for UDP endpoints for Helm-managed BW6 (Containers) apps. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

Domain Cards Listing 

Starting this release, you can view applications categorised in domains through the domain card listing by clicking a BW5 Product card in a Control Tower Data plane. 

Folder Management 

In this release, similar to TIBCO Administrator, we have added the ability to create, edit, and move folders. 

Truncate Revision Histories 

We have added the ability to truncate revision histories based upon the max deployment revision history set on their applications. 

Upgrade Application 

Users can now upgrade their application if they have a domain which is migrated from a previous version. 

## TIBCO BusinessWorks™ 5 (Containers) 

Platform CLI Plugin added : 

Starting this release, the Platform CLI provides commands to manage BW5CE capability. 

## TIBCO Flogo Capability 

Sortable Columns in Monitoring Tab 

Sorting icons have been added to table columns on the Monitoring tab, allowing you to sort data by column for easier analysis. 

Newly Supported Connector 

This release introduces support for TIBCO Flogo® Connector for Model Context Protocol (MCP) - Developer Preview . 

## TIBCO Enterprise Message Service™ Capability 

TIBCO Enterprise Message Service Capability TIBCO Gems™ Dashboard 

A new server map tab view is available! Have a quick consolidated view of your EMS estate across data planes, and link quickly to each instance of GEMS for a given group of servers. 

Version 1.11.0 

## TIBCO Control Plane 

Support for Capability Rollback 

In case of any failures during upgrade, you can now rollback to the previous capability version you have upgraded from. For more information, see Capability Rollback . 

History Logs Card has been added on the Observability dashboard 

This release introduces a new log viewer, significantly enhancing the ability to search, filter, and analyze logs across your TIBCO applications and data planes. This new viewer is displayed as a top-level card (History Logs) on the observability dashboard and within individual app detail tabs, providing dynamic context based on time, data plane, and application ID. For more information, see History Logs . 

Business Activities Tab 

This release introduces a new "Business Activities" tab, providing enhanced capabilities for tracing and monitoring business processes across multiple applications. Gain visibility into complex business activities, such as "purchase order processing," by tracing their flow across different applications within your environment. This functionality is enabled through a TIBCO Flogo® Connector for TIBCO® AuditSafe. For more information, see Business Activities . 

Support for Updating Ingress Controller Resource 

You can now change the ingress controller resource when updating configuration for a capability. 

User Management API for TIBCO Control Plane Without Email Server 

An API is now available to add users to TIBCO Control Plane subscriptions without Email Server configured. 

New Platform CLI command to configure Activation Server Resource Instance has been added: tplatform:create-activation-server-resource-instance 

## TIBCO BusinessWorks™ 6 (Containers) 

Real-time discovery for BW6 (Container) apps 

Starting this release, Auto-Discovery of BW6 (Containers) apps functionality will continue to discover newer apps in real-time deployed outside TIBCO Control Plane. 

## TIBCO BusinessWorks™ 5 (Containers) 

Support added for below listed plugins starting this release: 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for IBM MQ 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Data Conversion 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Workday 
- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Oracle E-Business Suite 

## TIBCO Flogo Capability 

Enhanced Flogo App Monitoring Visualizations 

Monitoring visualizations have been updated with improved gauges and graphs, with no change in functionality. For more information, see Viewing Monitoring Details . 

Newly Supported Connectors 

TIBCO Flogo® Connector for SAP Solutions and TIBCO Flogo® Connector for TIBCO® AuditSafe are the newly supported connectors in this release. For more information, see Supported Flogo Connectors . 

## TIBCO Enterprise Message Service™ Capability 

TIBCO Enterprise Message Service Capability TIBCO Gems™ Dashboard 

A new Treemap view supports a quick and convenient graphical view of your entire EMS estate to identify and navigate to any EMS server in any data plane. It offers easy access to sort by Disk, CPU, and Memory usage, as well as other key metrics, including connections, pending messages, and message rates. Treemap is arranged, organized, and filterable by size, count, and data plane, allowing you to identify resource usage and important brokers and go directly to the data plane of interest. For more information, see Enterprise Message Service Estate. 

Version 1.10.0 

## TIBCO Control Plane 

Introducing TIBCO BusinessWorks™ 5 (Containers) Capability 

You can now deploy and run TIBCO BusinessWorks 5 applications in containers on a Kubernetes Data Plane managed by TIBCO Control Plane. This enables modern, cloud-native operational practices for your existing BW5 applications. 

Email Service Configuration is now Optional for Initial Sign in 

For self-hosted TIBCO Control Plane, configuration of an email service is no longer a mandatory prerequisite for the initial admin sign-in to TIBCO Platform Console. With this enhancement, an admin can now perform their first-time sign-in to the TIBCO Platform Console without an email service being configured. This also applies when provisioning a new TIBCO Control Plane subscription, streamlining the initial setup process for the first user. For more information, see Signing in to TIBCO Platform Console. 

Unified page for Control Plane and Data Plane APIs 

You can now view Control Plane and Data Plane APIs on a single page. Data plane APIs display capabilities for which public APIs are exposed. 

Custom certificate support in the Platform CLI 

You can now specify Kubernetes secret name containing custom certificate during data plane registration by using Platform CLI. 

## TIBCO BusinessWorks™ 5 (Containers) 

This release introduces new capabilities and enhancements for TIBCO BusinessWorks5 (BW5) to improve deployment, management, and scalability within a containerized environment. 

Key Features and Enhancements 

- TIBCO BusinessWorks5 (BW5) for Kubernetes Data Plane 

You can now deploy TIBCO BusinessWorks5 applications directly in containers on a Kubernetes Data Plane. 

- Observability Support for BW5 (Containers) applications 

Support added to view BW5 application traces, metrics, logs under Observability section in TIBCO Control Plane. 

- Native API Management for BW5 Apps 

Use the Swagger UI to deploy, monitor, and manage your BW5 (Container) applications through native APIs. 

- Auto-Scaling Configuration 

Configure auto-scaling for your BW5 (Container) applications at the time of deployment or for applications that are already running. 

- Import and Export App Builds 

Easily import and export app builds within the TIBCO BusinessWorks5 (Containers) capability. 

- Helm Chart Support 

Deploy TIBCO BusinessWorks5 (Containers) applications using Helm charts through the capability's UI and API. 

- Application Rollback 

Roll back your BW5 applications to a previous revision. From the Helm Configuration tab, you can view the YAML file for previous revisions and select a desired version to restore. 

BW5 Adapter and Plugin Support (Phase-1): 

This release adds support for the following adapters and plugins, enabling you to integrate with a wider range of systems: 

- TIBCO ActiveMatrix® Adapter for Database 

- TIBCO ActiveMatrix® Adapter for SAP 

- TIBCO ActiveMatrix® Adapter for Files for Unix/Win 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for sFTP 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for LargeXML 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for REST and JSON 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Salesforce 

- TIBCO ActiveMatrix® Adapter for LDAP 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Apache Kafka 

- TIBCO ActiveMatrix BusinessWorks™ Plug-in for Apache Pulsar 

- BW5 Palette for TIBCO BusinessConnect™ 

- TIBCO iProcess® Technology Plug-ins 

## TIBCO BusinessWorks 6 (Containers) 

Support for adding custom plug-ins to the dataplane in BW6 (Containers) capability 

With this release, we have added the support for adding custom plug-ins to the dataplane in BW6 (Containers) capability. 

## TIBCO Flogo Capability 

Upgrade Helm Chart Applications from UI 

You can now upgrade Helm chart-managed Flogo applications directly from the TIBCO® Control Plane Web UI. This enhancement eliminates the previous limitation where Helm chart applications could only be upgraded through APIs. The upgrade functionality allows you to update application details, modify YAML configurations, and change chart versions seamlessly through the user interface. 

Platform CLI Plug-in for Flogo 

The Platform CLI Plug-in provides commands to manage Flogo capability. 

Newly Added APIs 

This release introduces the following new APIs: 

- You can now use the GET /v1/dp/apps/{appId}/instances API to retrieve a list of application instances for a specified app ID. 

- You can now use the GET /v1/dp/builds/{buildId}/info API to retrieve detailed information about a specific build, including the build OS, architecture, base version, build time, and more, for the specified build ID. 

Version 1.9.0 

## TIBCO Control Plane 

Support for Configuring Activation URL 

You can now configure Activation server URL at the data plane level or at the Global level. Activation server URL can be used by capabilities for activation using license. For more information, see Activation . 

Ability to Configure Multiple Exporters for Logs, Metrics, and Traces 

In addition to the primary exporter for Logs, Metrics, and Traces, you can now configure secondary exporter also. For more information, see Configuring Observability Resource . 

Enterprise Message Service Health Observability Card is added 

Enterprise Message Service Health Observability Card can now be added to the Observability dashboard. This card shows the health of all the Enterprise Message Service instances that are on data planes you have permissions to view. 

## TIBCO Platform CLI 

Simplified Installation by using Single executable file 

You can now install Platform CLI quickly by running installer. You can download the installer for your operating system from Downloads and APIs page in TIBCO Control Plane. For more information, see Installing Platform CLI . 

New command added tibcop list-profiles 

New command to list all configured profiles is available now: tibcop list-profiles. For more information, see TIBCO Platform CLI Reference . 

Using Profile in Interactive Mode 

After running the command tibcop --profile <profilename>, all subsequent commands in interactive mode will run with profile as specified profile. For more information, see Using Profiles . 

## TIBCO BusinessWorks Container Edition Capability 

Auto-Discovery configuration supported via Platform API and Platform CLI 

With this release, you can provision the BWCE capability with auto discovery configuration from Platform API. 

Ability to download or export the supplement files 

We have added the ability to download or export the supplement files from UI and Capability Public API. 

Auto-provisioning of plugins in TIBCO Control Plane 

Starting this release, you can opt to auto provision required plugins while creating app-build, importing build or rebuild actions. 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

Ability to deploy, configure, and manage applications 

We have added the ability for the BW5 users to deploy, configure and manage their applications in TIBCO Control Plane. Starting this release, the users can perform below operations from TIBCO Control Plane UI: 

- Deploy EAR files and manage deployments 

- View and configure the applications 

- Start, Stop, Restart, Kill and Undeploy Applications 

- View and Modify Deployment Configuration 

- Perform Global Variable Management 

- Get Support for Adapters and BW5 Plugins 

- Delete the undeployed application 

- Update and configure Engine Configuration 

- Configure Thread Pools and Engine Settings 

- Delete the undeployed application 

- Configure Fault Tolerance Options 

- Configure Graceful Shutdown Properties 

- Update Application Configuration 

For more information, see Manage Application Configuration Overview . 

## TIBCO Flogo Capability 

App Information Metadata 

You can now view detailed application metadata on the App Details page, including Application Created By, Application Last Modified By, Build Name, Build ID, Build Author, Flogo Version, Base Image Tag (or Custom Image Tag for custom Docker images), Original App Name, and App Version. For more information, see App Details Page . 

Custom Docker Image Deployment 

You can now build Flogo applications outside TIBCO Platform by using TIBCO Flogo® - App Build Command Line Interface. You can deploy these applications to TIBCO Platform using your own custom application image with all dependencies preinstalled. This approach provides the capability to: 

- Deploy applications directly to TIBCO Platform without requiring Internet access to Flogo provisioner. 

- Eliminate the need to provision Flogo Connectors and supplements separately in your Data Plane. 

- Create lightweight application images based on Alpine or Debian, instead of the default Amazon Linux image. 

For more information, see Deploying a Flogo App using Custom Application Image . 

## TIBCO Developer Hub 

Introducing Marketplace in TIBCO Developer Hub 

TIBCO Developer Hub marketplace is a one-stop shop for developers on TIBCO Platform, where you can find and share documentation and assets with other developers. Also you can create new TIBCO assets based on templates, you can manage and view your build pipelines and running components. For more information, see Marketplace . 

## TIBCO Enterprise Message Service™ Capability 

Ability to View the Enterprise Message Service Instances 

With this enhancement, you can get a detailed overview of all the Enterprise Message Service instances that are on dataplanes you have permission to view. For more information, see Enterprise Message Service Estate . 

Version 1.8.0 

## TIBCO Control Plane 

Support for Custom Certificate for Custom Helm Repository 

If custom Helm repository is using custom certificate, you can specify Kubernetes secret name containing custom certificate when configuring custom Helm Repository in TIBCO Control Plane. For more information, see Configuring a Custom Helm Chart Repository . 

Support for Custom Certificate for Custom Container Registry 

If custom container registry is using custom certificate, you can specify Kubernetes secret name containing custom certificate when configuring Custom Container Registry in TIBCO Control Plane. For more information, see Configuring TIBCO Control Plane Helm Chart Values . 

Ability to Test Connection for ElasticSearch and Prometheus Query Services and Exporters 

When configuring Observability resource, you can test the connection to ElasticSearch and Prometheus Query Services and Exporters by using the Test Connection button. For more information, see Configuring Observability Resource . 

Support for using an existing PersistentVolumeClaim (PVC) for TIBCO Control Plane 

With this enhancement, you can specify and use an existing PersistentVolumeClaim (PVC) name for TIBCO Control Plane. Also, you can rename the default PVC created by the TIBCO Control Plane charts. For more information, see Configuring TIBCO Control Plane Helm Chart Values . 

## TIBCO BusinessWorks Container Edition Capability 

Auto-discovery of BWCE applications 

Auto-discovery of already deployed BWCE applications in TIBCO Control Plane is supported for applications deployed using Helm charts. 

Ability to configure unique FQDN for individual BWCE applications 

We have provided the ability to configure unique FQDN for individual BWCE applications. 

Additional window to view Application Information 

We have added the ability to view the application information through an additional window. 

Platform CLI Plug-in for BWCE 

The Platform CLI provides commands to manage BWCE capabilites. 

## TIBCO Flogo Capability 

Helm Configuration Management 

You can now view, update, and manage Helm chart configurations for your Flogo Helm-managed applications from the Helm Configuration tab. You can also view helm app revisions, including current release and revision details, roll back to earlier versions, and edit YAML files. For more information, see Viewing Helm Configuration . 

API for Viewing Release History of an Application Chart Deployment 

Use the GET /v2/dp/apps/{appId}/release/history API to view the release history of a Flogo application deployed using a Helm chart. This API returns a list of all previous releases for the specified application, including revision numbers and related details. For more information, see Helm Chart APIs for Application Management . 

New Environment Variables 

The following environment variables have been introduced: 

- FLOGO_LOG_CTX : Use this variable to enable context logging for the application. When set to true, context such as application name, version, tracing details, and flow details are included in engine and connector logs. 

- FLOGO_LOG_CTX_FIELDS : When context logging is enabled, set this variable to add custom context fields to the logging context. 

- FLOGO_ENV : Set this variable to specify the name of the deployment environment (for example, dev, staging, production). By default, this value is included in the logging context (if enabled) and in Flogo OpenTelemetry traces and metrics. 

For more information on these variables, see Viewing Environmental Controls . 

## TIBCO Developer Hub 

Support for Multiple Control Planes 

You can add multiple Control Planes when provisioning or updating the TIBCO Developer Hub. After applying the configuration for adding multiple Control Planes, clicking the Control Plane menu in the left navigation will open a panel showing the configured Control Planes along with the ‘Primary Control Plane’. Clicking on the links will redirect to respective Control Planes as provided in the configuration URL. 

Version 1.7.0 

Alerts and Notifications 

The alerts and notifications in TIBCO Control Plane improve user visibility into system events, failures, and performance thresholds, enhancing overall operational awareness and reducing response time to critical issues. Currently, Alerts and Notifications feature is available as developer preview. For more information, see Alerts and Notifications . 

Custom Observability Dashboard 

You can customize the layout and filters of the Observability dashboard. User-specific profiles are saved automatically and can be restored later. You can also create snapshots of their profiles and reset to a default profile. For more information, see Customizing Observability Dashboard . 

Network Policies Enhancements 

Two new flags are introduced in TIBCO Control Plane and data plane chart values.yaml: createClusterScopePolicy and createInternetScopePolicy to enable or disable broad scope policies. For more information, see Data Plane Network Policies and TIBCO Control Plane Network Policies . 

Support for OpenShift Container Platform as a Data Plane 

You can now register a OpenShift Kubernetes cluster as a data plane and manage it from TIBCO Control Plane. For more information, see Control Plane Cluster Workshop on GitHub . 

Support for Microsoft Azure Graph API as Email Service for TIBCO Control Plane 

TIBCO Control Plane now supports Microsoft Azure Graph API as Email Service. For more information, see Configuring TIBCO Control Plane Helm Chart Values . 

## TIBCO BusinessWorks Container Edition Capability 

Support for TCP endpoints for Platform BWCE apps 

This release adds support for TCP endpoints for Platform BWCE apps. 

## TIBCO Flogo Capability 

Newly Supported Connector 

This release introduces support for TIBCO Flogo® Connector for Mailchimp. 

Support for OpenShift Router 

The OpenShift Router ingress controller is now supported to expose Flogo apps outside the Kubernetes cluster. For more information, see Ingress Controllers for TIBCO Flogo . 

Newly Added APIs 

The following APIs have been added in this release: 

- API for Listing Available Flogo Connectors on a Control Plane 

You can now use the GET /v1/cp/connectors API to retrieve a list of all Flogo Connectors available on a control plane. 

- API for Provisioning Flogo Connectors to a Data Plane 

You can now use the POST /v1/dp/connectors/{connector}/{version} API to provision a Flogo Connector to a data plane. 

- API for Listing Connector Supplements Uploaded on a Data Plane 

You can now use the GET /v1/dp/supplements API to retrieve a list of all uploaded connector supplements on a data plane. 

- API for Listing Flogo Versions Available on a Control Plane 

You can now use the GET /v1/cp/flogoversions API to retrieve a list of all TIBCO Flogo versions available on a control plane. 

- API for Provisioning Flogo Versions to a Data Plane 

You can now use the POST /v1/dp/flogoversions/{version} API to provision a Flogo version to a data plane. 

- API for Deleting a Flogo Version from a Data Plane 

You can now use the DELETE /v1/dp/flogoversions/{version} API to delete a specific Flogo version from a data plane. 

For more information on these APIs, see APIs for Provisioning Software and Connectors . 

## TIBCO Developer Hub 

Import Flow Enhancements 

To support more advanced import flow scenarios, the following enhancements are done: 

- Two new actions (Git clone and Push) are added. This speeds up the import flow. 

- Custom filter: base64 Decode and Encode are added. 

- Global flags in Regex expression are supported. 

For more information, see Import Flows . 

Version 1.6.0 

TIBCO Platform CLI 

In this release, the command-line tool TIBCO Platform CLI is introduced. You can now interact with TIBCO Control Plane, data plane, and capabilities by using the CLI. The CLI for the TIBCO Platform enables you to create platform environments (Data plane, Capabilities) automatically in a scripted and repeatable way. Currently, this feature is available as a Developer preview. For more information, see TIBCO Platform CLI . 

APIs for Capability Provisioning 

APIs for provisioning capabilities: TIBCO BusinessWorks Container Edition, TIBCO Flogo, and TIBCO Developer Hub are published. For more information, see TIBCO Platform APIs . 

Observability Enhancements 

Control Plane hosted Prometheus for Query Service and Exporter: You can now use Control Plane hosted Prometheus for Query Service and Exporter instead of bringing your own Prometheus. Local Store on Data Plane for Query Service and Exporter: You can now use a local store on a data plane to store metrics data. If this option is enabled, you do not need to configure your own Traces server. For more information, see Configuring Observability Resource . 

## TIBCO Flogo Capability 

Retain Failed App 

A new option Retain Failed App is now available to retain the app if the deployment fails when deploying an app using Helm charts. For more information, see Deploying a Flogo App using Helm Charts . 

Fluentbit Sidecar Option 

You can now enable or disable the Deployment of fluentbit sidecar for Application logs toggle during the provisioning or upgrading of TIBCO Flogo Enterprise Capability. You can also update this preference using the Update Configuration option after the capability has been provisioned. For more information, see Updating TIBCO Flogo Capability Configuration . 

APIs to List Flogo Apps 

You can now use the new API GET /v1/dp/apps to list all Flogo apps running in the data plane. This API supports query parameters for filtering the app list. For more information, see Application and Build Management APIs . 

Enhanced Build Lookup 

The API GET /v1/dp/builds has been updated to include query parameters for filtering, sorting, and ordering the build list. For more information, see Application and Build Management APIs . 

Build ID-to-App Mapping 

You can now use the new API GET /v1/dp/builds/{buildID}/apps to identify which apps are associated with a specific Build ID. For more information, see Application and Build Management APIs . 

APIs for Managing Connector Supplements 

You can now use the new API POST /v1/dp/supplements/{connector} to upload connector supplements to the data plane, and the API DELETE /v1/dp/supplements/{connector} to delete them from the data plane. For more information, see APIs for Provisioning Software and Connectors . 

## TIBCO Developer Hub 

Custom PostgreSQL Database Support 

You can now use your own PostgreSQL database to store TIBCO Developer Hub data. When provisioning TIBCO Developer Hub, you need to specify the database resource which contains custom PostgreSQL database configuration. For more information, see PostgreSQL Database Config . 

## Previous Versions Complete Release Notes 

Version Release Notes 

1.21.0 View 

1.20.0 View 

1.19.0 View 

1.18.0 View 

1.17.0 View 

1.16.0 View 

1.15.0 View 

1.14.0 View 

1.13.0 View 

1.12.0 View 

1.11.0 View 

1.10.0 View 

1.9.0 View 

1.8.0 View 

1.7.0 View 

1.6.0 View 

1.5.1 View 

1.5.0 View 

1.4.0 View 

1.3.0 View
