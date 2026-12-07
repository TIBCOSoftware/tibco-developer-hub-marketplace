# Control Tower: Control Tower Data Plane: Products (Part 3)

## Monitoring

The Monitoring tab displays the details of the selected Service Instances of TIBCO ActiveMatrix BusinessWorks™ 5 or TIBCO ActiveMatrix® Adapters . 

Note: For the graphical process definition diagram of a BW5 service instance, see Processes . 

For TIBCO ActiveMatrix BusinessWorks5 the below process KPI metrics are listed: 

- Created Processes : The processes created by the process engine. 

- Suspended Processes : The process is suspended. 

- Swapped Processes : The total number of times processes were swapped up to current. 

- Queued Processes : The processes are currently queued. 

- Aborted Processes : The processes that are canceled. 

- Completed Processes : The processes that are completed. 

- Checkpoint Processes : The processes currently check-pointed. 

- Total Execution : The total execution time for all the processes. This refers to the total time that the process was running but does not include any wait times. 

- Average Execution : Average duration for execution of a process. 

The below section displays different TIBCO ActiveMatrix BusinessWorks™ 5.x process types: 

Fields Description 

Active Processes 
The active processes display the active process engines. As a rule, this includes process engines that are suspended or waiting. 

- Process ID : The process ID for this component. 

- State : The state of the process engine. Click the tab to filter the state according to Active, Inactive, or Suspended . 

- Start Time(in EPOCH) : The start time of the process engine. You can sort according to start time (By default in ascending order). 

- Process Definition : The process definition describes the business process. 

- Current Activity : Displays the current activity. 

- Starter : The name of the process instance to handle incoming events. 

Note: You can now Kill, Suspend, Resume, Export, and Filter active processes from the list. 

When user clicks on "View" button ; any exceptions in the active processes would be displayed as follows: 

Process starter 
Displays the process instance names that handle incoming events. 

- Starter : The name of the process instance to handle incoming events. 

- Status : Displays the status of the starter process. Click the tab to filter the different statuses according to All, Active, and Inactive . 

- Enable/Disable: A list of all process starters will display. You can select individual process starters or multiple process starters from this list and use the Enable or Disable option, as required. 

Process Definition 
Displays the business process details with the following information: 

- Activity Name : The activity for which throughput is displayed. The activity name is search able. 
- Called Process : This field only shows information if you are running a
process engine called by another process engine. 

- Execution Count : The number of jobs in which this activity is
currently participating. 

- Elapsed Time (ms) : The average time this activity took to complete. 

- CPU Time (ms) : The CPU time used by this activity. 

- Errors : The number of errors encountered for this activity. 

- Status : The activity status. Click the tab to sort the status according to All, Ok, Dead, or Waiting. 

- Function : The name of the activity resource. 

The execution count, elapsed time, errors, and CPU time can be sorted. 

Locks 
This section shows information about the list of lock owners and its waiting list. 

- Process ID : The Process ID for this component. 
- Lock Name : The name of the lock acquired by the user. 
- Wait Position : Displays the sequence number of the lock to be cleared. (0 being the first priority) 

- Requestor : The name of the requesting group. 

Note: You can now Kill, Export, and Filter the list of locks. 

Recoverable Process 
Displays the process instances that have been checkpointed but not restarted. 

- Process ID: The ID of the checkpointed process instance. 
- Process Name: The name of the checkpointed process instance. 
- Status: The status of the process. 

- Restart: Clicking on Restart button after selecting one or more recoverable processes will restart the checkpointed process. 

- Remove : Clicking on Remove button will remove the checkpointed process from listing. 

For TIBCO ActiveMatrix® Adapters the details of AdaptersService Info and AdapterComponent Info are displayed: 

Fields Description 

AdaptersService Info 
The AdaptersService Info returns information about the services implemented by the adapter application. The information is a summary of available adapter services. 

- Service Name : The name of the adapter service defined at design-time. Click the tab to search the Service Name. 

- Endpoint Name : The name of the endpoint used for a particular service. 

- Type : The type of the endpoint. For example: publisher or
subscriber. 

- Quality Of Service : The quality of service for the endpoint. For example: RVCM or JMS persistent. 

- Subject : The subject defined for the endpoint. 

- Class : The class associated with the endpoint. 

- Number Of Messages : The number of messages processed for a particular endpoint. Click the tab to sort the number of messages. 

AdapterComponent Info 
The AdapterComponent Info returns information about the currently active TIBCO Hawk components such as publishers, subscribers, or timers. 

- Instance ID : The name of this adapter instance defined at
design-time. 

- Adapter Name : The name of the adapter. 

- Component Name : The name of the component. Click the tab to search for a component. 

- Component Type : The name of the TIBCO Adapter SDK class for
this component, such as Publisher,
Subscriber, or IODescriptorSource. 

- Session Name : A session encapsulates the transport information of an adapter service. 

- Protocol : Displays the communication protocols, the protocol values can be RV, RVCM, or RVCMQ . 

- Description : The user-defined information about the particular component, such as time interval, signal type, and
validating the publisher or subscriber.


## Logs

The Logs tab displays the details of the logs for the selected service instance and you can apply filters to monitor the log files accordingly. 

Procedure 
- Select the File Name from the dropdown list. These log files contain the service instance logs for the TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters applications. You cannot customize the file names from the Control Plane UI. 

Result The selected log file details are displayed in the table. 

## To apply filters, follow the steps: 

Procedure 
- Click Filters and select the filters from the dialog. 

Filters Description 

Date and Time 
Select the date and time options as per the given format, you can enter the custom range value. 

Set Limit Enter any custom value to set the limit. The default value is 1000. 

Log level 
The log levels show the different log categories.
You can select any one or all log types. By default the log level filter displays all the log levels. 

Click Select all to select all the log levels or click Clear all to remove all the selected log levels. 

- Click Apply or click Cancel to reset the selected filters or click close. 

Result The selected log file details are displayed in the table. 

## To export log details, follow the steps: 

Procedure 
- Select the checkbox on the left side of the table of the individual log files you want to export. If you want to select all the rows, select the checkbox to the left of the Date and Time column name. 

To select all the rows, select the checkbox to the left of the Date and Time column name. You can individually select the rows. 

- Click Export to get the selected rows in a .CSV file in the download folder. 

Result The selected log files are downloaded to the default download location: /home/<username>/Downloads . 

Subtopics


## History Logs

Prerequisites: 

- O11y full stack has to be provisioned. 

- Domain created on TIBCO Runtime Agent™ 5.13.0
HF-005 and TIBCO ActiveMatrix BusinessWorks™ 5.16.1 HF-005 must be registered. 
Note: For Adapter applications, TIBCO ActiveMatrix BusinessWorks 5.x is not mandatory. 

- Configure observability services for dataplane such as Query service and exporter. For more information, see Configuring Observability Resource . 

Note: History Logs must have traces also enabled. 

Important: History Logs for BW5 domains on Linux machines require TIBCO ActiveMatrix BusinessWorks™ 5.16.1 HF-006 and TIBCO Runtime Agent™ 5.13.0
HF-006. 

### BW5 Applications 

Auto mode: For more information, see Auto Mode Details . 

Add the following properties in .tra files. 

- java.property.bw.engine.opentelemetry.traces.enable=true 
- java.property.otel.exporter.otlp.traces.protocol=http/protobuf 
- java.property.otel.exporter.otlp.traces.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane_id>/traces 
- java.property.bw.engine.opentelemetry.logs.enable=true 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.protocol=http/protobuf 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane_id>/logs 

When protocol and endpoints are not provided, it will work with the defaults. 

Manual Mode / Non-auto Mode: For more information, see Manual Mode / Non-auto Mode Details . 

Add the following properties in .tra files. 

- java.property.bw.engine.opentelemetry.disableAutoConfiguration=true 
- java.property.bw.engine.opentelemetry.traces.enable=true 
- java.property.bw.engine.opentelemetry.span.exporter=OTLP-HTTP 
- java.property.bw.engine.opentelemetry.span.exporter.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane_id>/traces 
- java.property.bw.engine.opentelemetry.logs.enable=true 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.protocol=http/protobuf 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.endpoint=http://<hostname>/tibco/agent/o11y/<dataplane_id>/logs 

When protocol and endpoints are not provided, it will work with the defaults
. 

### BW5 Adapters 

Auto mode: 

Add the following properties in the adapter application .tra file and restart it. 

- bw.engine.opentelemetry.autoConfigured true 
- bw.engine.opentelemetry.traces.enable true 
- java.property.otel.exporter.otlp.traces.protocol=OTLP-HTTP 
- java.property.otel.exporter.otlp.traces.endpoint=<http://<hostname>>/tibco/agent/o11y/<dataplane_
id>/traces 
- java.property.bw.engine.opentelemetry.logs.enable=true 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.protocol=http/protobuf 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.endpoint=<http://<hostname>>/tibco/agent/o11y/<dataplane_id>/logs 

Manual Mode / Non-auto Mode: 

Add the following properties in the adapter application .tra file and restart it. 

- bw.engine.opentelemetry.traces.enable true 
- java.property.bw.engine.opentelemetry.span.exporter=OTLP-HTTP 
- java.property.bw.engine.opentelemetry.span.exporter.endpoint=<http://<hostname>>/tibco/agent/o11y/<dataplane_id>/traces 
- java.property.bw.engine.opentelemetry.logs.enable=true 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.protocol=http/protobuf 
- java.property.bw.engine.opentelemetry.otlp.logs.exporter.endpoint=<http://<hostname>>/tibco/agent/o11y/<dataplane_id>/logs 

History Logs: 

Details View: 

Auto Mode Details 

This is the default behavior . In this mode, the BW5 engine relies on the standard OpenTelemetry SDK mechanisms to set itself up. 

- How it works: You enable the feature, and the SDK automatically handles the internal plumbing for exporters and protocols. 

- Configuration Logic: It uses a standard otel.* system properties. If you don't specify a protocol or endpoint, it reverts to the OTel defaults (usually OTLP/gRPC). 

- Key Property: java.property.bw.engine.opentelemetry.traces.enable=true 

- Best For: Standard environments where the default OTel SDK behavior meets your infrastructure needs. 

Manual Mode / Non-auto Mode Details 

This mode is triggered when you explicitly tell the engine not to use the default SDK setup. This allows for more granular control over the exporter type (like forcing gRPC) and specific endpoints. 

- How it works: You "kill" the automatic setup and manually define the exporter and endpoint using BW-specific OTel properties. 

- Configuration Logic: It uses bw.engine.opentelemetry.* properties to override the standard SDK behavior. 

- Key Property: java.property.bw.engine.opentelemetry.disableAutoConfiguration=true 

- Best For: Specific architectural requirements where you need to force a specific exporter type (e.g., setting span.exporter=GRPC) that might differ from the standard environment defaults.


## Audit History

Prerequisites: 

- O11y Observability full stack has to be provisioned.


## Traces

The Traces tab displays the traces for an application. A trace represents a complete execution made up of single or multiple spans. For more information, see Traces . 

## Configuration requirements to enable tracing for TIBCO ActiveMatrix BusinessWorks5 

To enable tracing at application level, add the necessary properties in the application TRA file located at <TIBCO_HOME>\tra\domain\<Domain_name>\application\<application_name>\ . 

To apply the configuration across all the applications deployed and created from a specific TIBCO_HOME , add the properties to bwengine.tra . 

Auto mode 
- java.property.bw.engine.opentelemetry.traces.enable=true 

- java.property.otel.exporter.otlp.traces.protocol=http/protobuf 

- java.property.otel.exporter.otlp.traces.endpoint=http://<BareMetal_DP_MachineName>/tibco/agent/o11y/<dataplane-ID>/traces 

Manual mode 
- java.property.bw.engine.opentelemetry.traces.enable=true 

- java.property.bw.engine.opentelemetry.disableAutoConfiguration=true 

- java.property.bw.engine.opentelemetry.span.exporter=OTLP-HTTP 

- java.property.bw.engine.opentelemetry.span.exporter.endpoint=http://<BareMetal_DP_
MachineName>/tibco/agent/o11y/<dataplane-ID>/traces 

## View Traces 

On the Traces tab, click Filters , and select the Time range and Limit . By default the graph displays 100 traces and traces data for the last hour. Click Apply Filters . 

## Trace Detail View 

Note: Traces is not applicable for TIBCO Adapters. 

## Configure Custom Tags in TIBCO Designer 

You can configure custom tags for BW5 activities in TIBCO Designer. This allows you to define custom tags using XPath expressions. 

Procedure 
- Go to the Tags tab. You can find this tab on any BW5 activity in the TIBCO Designer. 

- Define your custom tag: 

- In the Name field, enter a name for your custom tag. 
- In the Expression field, enter the XPath expression for the tag. 

After configuration, you can view the custom tags on TIBCO Control Plane or any tracing service provider UI configured with BW5 applications. 

System Properties for OTel Span Attributes 

The following system properties control the prefix prepended to OTel span attribute names: 

- java.property.bw.engine.clear.otel.tag.prefix : its default value is 'false' 

- java.property.bw.engine.override.otel.tag.prefix : you must provide tag prefix name in string format


## Active Alerts

Displays information about the active alerts for this component: 

- Date/Time : The date and time at which the alert occurred. 

- Alert Level : The alert level set when the alert was created. 

- Source : Alert source, such as Machine, Software Container, or Process. 

- Text : Description defined when creating the alert.
