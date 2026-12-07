# Control Tower: Control Tower Data Plane: Products (Part 4)

## Metrics

The Metrics tab displays the metrics for an application. Metrics are numerical measurements that capture application or infrastructure performance at run-time, such as average CPU usage, average Memory usage, number of successful and failed requests, and so on. 

Prerequisites: 

- O11y Observability full stack has to be provisioned. 

- Observability resource configured on Data plane using Control plane defaults for Metrics. 

To enable tracing at application level, add the required properties in the application TRA file located at <TIBCO_HOME>\tra\domain\<Domain_name>\application\<application_name>\ .

To apply the configuration across all the applications deployed and created from a specific TIBCO_HOME , add the properties to bwengine.tra . 

Configure the following properties: 

Auto mode 
- java.property.bw.engine.opentelemetry.metrics.enable=true 

- java.property.otel.exporter.otlp.metrics.protocol=http/protobuf 

- java.property.otel.exporter.otlp.metrics.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane-id>/metrics 

Manual mode 
- java.property.bw.engine.opentelemetry.metrics.enable=true 

- java.property.bw.engine.opentelemetry.metrics.disableAutoConfiguration=true 

- java.property.bw.engine.opentelemetry.metrics.exporter.protocol=http/protobuf 

- java.property.bw.engine.opentelemetry.metrics.exporter.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane-id>/metrics


## Managing App Properties

In TIBCO ActiveMatrix BusinessWorks™ 5 (BW5), runtime and engine properties for each deployed service instance are stored in the application.tra file. These properties include: 

- Logging levels 

- Tracing configurations 

- Metrics instrumentation 

- JVM arguments 

- Custom engine flags 

Starting with Control Plane 1.21.0, you can view, edit, download, and apply .tra file configurations directly from the Control Plane UI, without logging in to the host machine. 

## Prerequisites 

Component Minimum Required Version 

TIBCO Control Plane 1.21.0 or later 

TIBCO Runtime Agent™ (TRA) 5.13.0 HF7 (Build 130) or later 

Note: If a service instance is managed by a TRA version earlier than 5.13.0 HF7 (Build 130), the Properties tab and related .tra management actions are automatically hidden. 

## Key Features 

- Built-in .tra Editor : View and edit .tra properties directly from the Control Plane UI. 

- State-Aware Updates : Restart running instances or start stopped instances to apply .tra configuration changes. 

- File Download : Download the active .tra file to your local machine at any time. 

- Deployment Synchronization Indicators : Visual indicators identify unsynchronized or modified .tra files during deployment and undeploy workflows. 

- Concurrency Control : Warns you of concurrent modifications to prevent accidental overwrites. A 409 Conflict error is displayed when a conflict is detected. 

- Audit and History : Records whether configuration changes were made from the Control Plane or directly in TIBCO Administrator. 

## Viewing and Editing .tra Properties 

Procedure 
- Log in to the Control Plane UI. 

- In the navigation tree, go to: 

BW5 > Domains > <Domain Name> > Deployments > <Deployment Name> > <Service Instance> 

- Click the Properties tab. 

The integrated editor displays the current contents of the instance's application.tra file. 

- Modify the necessary properties (for example, trace flags, memory settings, or log levels). 

- Click Save . 

## Applying Configuration Changes 

Because .tra parameters are loaded during JVM initialization, configuration changes take effect only after the service instance is restarted or started. After saving, a banner prompts you to take action. 

The action button updates dynamically based on the current state of the service instance: 

Service Instance State Button Label Action 

Running Push Update Initiates a graceful stop-and-start sequence to apply the new configuration. 

Stopped / Standby Start Starts the service instance directly using the updated configuration. 

## Downloading .tra Files 

To export a local backup of the active .tra configuration: 

Procedure 
- Navigate to the Properties tab of the service instance. 

- Click Download . 

The browser saves the file as <ServiceInstanceName>.tra . 

## Monitoring Configuration Sync During Deployment 

When performing deployment or undeployment actions from the application list or the service details view, the dialog includes a Status column indicating whether the local .tra file matches the deployment repository: 

- Green checkmark (In Sync) : The local .tra file matches the deployment repository configuration. 

- Amber warning icon (Unsynced / Modified) : 

- This file has unsynced changes — Indicates configuration discrepancies between the runtime instance and the repository. 

- Service instance not running — Displayed when modifications exist while the instance is offline. 

- An inline Download button allows you to back up modified configuration files before completing the deployment or undeployment. 

## Concurrent Modification Handling 

To maintain configuration integrity when multiple administrators work simultaneously: 

- If another operator saves changes to the same .tra file while you have it open, attempting to save your changes displays a Conflict notification. 

- The editor automatically refreshes with the latest version from the server, allowing you to review and merge your changes.


## Administrator Services

Subtopics


## General Tab

Displays detailed information about the component.


## Audit Logs Tab

By using this tab you can search the default audit log, or a custom log. Click Add Search Condition to restrict the amount of information to return. To add multiple search restrictions, click Add Search Condition multiple times.


## Plugins Tab

- Plugin List 

Each plugin that has been loaded into the administration domain is listed along with its name, specification titles and version, and implementation version. 

- Add Plugin 

Displays a dialog where you can upload a plugin’s WAR file. 

- Delete 

You can delete one or more selected plugins so they are no longer accessible in the administration domain.


## Configuration

This section explains how to use the Configuration Builder to manage deployment options. 

Subtopics
