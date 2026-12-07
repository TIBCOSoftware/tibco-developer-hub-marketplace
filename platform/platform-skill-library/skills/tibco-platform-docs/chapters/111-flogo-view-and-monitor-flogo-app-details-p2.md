# Flogo: View and Monitor Flogo App Details (Part 2)

## Viewing Logs

You can view logs for your Flogo app on the Logs tab of an Application Details page. For details on how logs are collected, see Configuring Fluent Bit for TIBCO Flogo in a Dataplane . 

Historical logs are displayed from a selected time range (5 minutes by default), or can be viewed in a scrolling real-time display. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click a running Flogo app from the listed apps. 

- Click the Logs tab. By default, all the log information is summarized in a table format. 
On the Logs tab, you can: 

- Use the search box to find specific entries. 

- Click Raw to view raw logs. 

- Click Table to return to the table view. 

- Click Filters , select one or more log levels to filter the displayed logs. 

## Viewing Real-Time Logs 

Procedure 
- Click the Realtime control to toggle on real-time logs. App logs for the last hour are displayed on a scrolling window on the Logs tab, and they continue to update in real time. Logs are refreshed every 10 seconds, and new log data is added to the top of the display. 

- To return to historical logs, click the Realtime switch and toggle it off, or select a range in the Time range control. 

Note: You need to configure observability to view the logs under History . For more information, see Configuring Observability Resource . 

## Correlating Logs with Traces 

You can enrich your application logs with tracing information to facilitate auditing and debugging. When you enable the FLOGO_OTEL_TRACE=true environment variable for any Flogo application running inside the Data Plane, the TraceID and spanID are automatically included in the logs. 

This allows you to correlate specific log entries with their corresponding traces. Additionally, the log_type field helps distinguish between user-generated logs and engine logs. 

Note: The spanID and TraceID values are only visible in the logs when the FLOGO_OTEL_TRACE environment variable is set to true . Without this setting, these values will not be present. 

Subtopics


## Configuring Fluent Bit for TIBCO Flogo

# Configuring Fluent Bit for TIBCO Flogo in a Dataplane 

When provisioning the TIBCO Flogo capability in a dataplane, you can provide custom Fluent Bit configuration to control how logs are collected and processed. This applies to both services logs (emitted by Flogo service containers) and application logs (emitted by deployed Flogo applications). 

Fluent Bit configuration can be provided: 

- During initial provisioning of the Flogo capability 
- After provisioning, via the Update Configuration screen 

## Fluent Bit Customization 

To customize the Fluent Bit configuration, you must provide values that override the defaults in the Helm chart. For a complete example of the customizable values, refer to the values.yaml file located in the TIBCOSoftware/tp-helm-charts GitHub repository . The section related to Fluent Bit begins with the fluentbit: key.


## Viewing Traces

Note: Traces are disabled by default. As a prerequisite, to enable the traces for an app, set the FLOGO_OTEL_TRACE variable to True on the Environment Control tab and Push Updates to apply your changes. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click a running Flogo app from the listed apps. 

- Click the Traces tab. 

The traces are collected via an OpenTelemetry collector. Tracing allows you to log information about an app's behavior during its execution. 

Note: Traces depend on observability configuration. For more information, see Configuring Observability Resource . 

You can view detailed information using the Deep Dependency graph button or download results for further analysis using the Download Results button. Also, Flogo apps allow you to view tracing information using the Jaeger backend. 

As the app travels through different services, each segment is recorded as a span. A span is a building block of a trace and represents work done with time intervals and associated metadata. All the spans of an app are combined into a single trace to give you a picture of an entire request.


## Viewing Helm Configuration

To view and update Helm chart configurations for your Flogo applications in TIBCO Control Plane , use the Helm Configuration tab to access release details and manage configuration files. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card, click Go to Data Plane . 

- In the Applications section, select a running Flogo application. 

- Go to the Helm Configuration tab. 

- The Release Status field shows the current Helm chart release status. 

- To view more release information, click the View more details link. 

This displays Release Status , Release Description , Deployed Date , Updated Date , Chart Name , Chart Version , and revision details, including Revision number and Actions . 

- To roll back to a previous revision, select Rollback next to the desired revision number. 

- To download the YAML file for a specific revision, select Download next to the corresponding revision number. 

- In the YAML Editor , update the application configuration as needed. Then: 

- Select Push Changes to apply the updated configuration. 

- Select Download to download the YAML file. 

- Select Cancel to discard configuration changes. 

Note: Review all changes before pushing updates to avoid unintended configuration modifications.
