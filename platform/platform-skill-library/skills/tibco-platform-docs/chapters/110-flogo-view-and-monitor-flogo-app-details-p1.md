# Flogo: View and Monitor Flogo App Details (Part 1)

## View and Monitor Flogo App Details

This section explains how to view and monitor Flogo app details. 

Subtopics


## Viewing App Endpoints

You can view the endpoint information for Flogo apps on the Endpoints tab of the Application Details page. 

To view the app monitoring information, perform the following steps: 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click a running Flogo app from the listed apps. 

- Click the Endpoints tab. The following controls for each endpoint are available. 

Note: When the endpoint visibility is set to Public , the Ingress Class Name , Ingress Controller , and FQDN details are displayed in the Endpoints tab. If the visibility is set to Private , these fields are not displayed. 

Item Description 

Service Name Name of the service. 

Description Description of the service. 

Service PathPrefix The path prefix is used for routing incoming HTTP requests the Service Port over ingress for public endpoints. This is available for public endpoints only. 

Visibility Displays whether the application's endpoint visibility is set to Private or Public. By default, all endpoints are set to Private. 

Service Port The service port is used to specify the port number on the service to which the Ingress should route traffic. Service port is available for public endpoints only. 

Action Contains actionable items, such as View Spec , Public URL , and Internal URL , available in the kebab menu, and Test button. 

Public URL 
This is located under the Action sub-section. Clicking the button copies the app endpoint URL to the clipboard. The public URL is available for public endpoints only. 

Internal URL 
This is located under the Action sub-section. Clicking the button copies the app endpoint URL to the clipboard. 

Note: When you deploy a Flogo app , only the Internal URL is exposed by default. 

View Spec Click to open the application's API specification in a new browser tab. 

Test This is located under the Action sub-section. Displays the contents of the endpoint in Swagger. This is only available for public endpoints, apps with REST endpoints, and when the app is in Running state.


## Viewing Monitoring Details

You can monitor the flow and activity instrumentation statistics for your Flogo app on the Monitoring tab of the Application Details page. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click a running Flogo app from the listed apps. 

- Click the Monitoring tab. 

- Select an app instance from the Instance list if multiple instances of the app are running. 

- The tabs and panes that are displayed on the Monitoring tab and the monitoring information vary, based on the app type. 

- On the Flows tab, there is a refresh button to the right of each statistics table. Click Refresh to view the latest statistics. 

- On the Resource Metrics tab, you can view the following metrics: 

- CPU and Memory tab displays average CPU throughput and memory utilization metrics for apps. 

- Execution tab displays up-time statistics for when apps attempt to connect to endpoints. This can be seen under Success and Failure . 

The Flows and Resource Metric tabs are explained in detail below. 

- The Flow tab shows information on flows, such as the number of instances that have started, completed, and failed, the execution time. Select a flow from the list on the left to see its details. You can also use the search control to find a flow in the list. You can see statistics such as Flow instances (count) , Flow Execution Time(ms) , Activity Instances(count) , and Activity Execution Time(ms) . 

Field Description 

Flow Instances (count) 

Started Total number of flow instances started 

Completed Total number of flow instances completed 

Failed Total number of flow instances failed 

Flow Execution Time (in milliseconds) 
Note: The Flow Execution Time (ms) for a faulted flow is always displayed as 0, even if the activities within the flow took time to run. 

Average Average execution time of the flow for successful executions 

Maximum Maximum execution time for the flow 

Minimum Minimum execution time for the flow 

Activity Instances (count) 

Name Name of Activity 

Started Total number of Activity instances started 

Completed Total number of Activity instances completed 

Faulted Total number of Activity instances failed 

Activity Execution Time (in milliseconds) 

Name Name of Activity 

Average Average execution time of a given Activity for successful executions 

Maximum Maximum execution time for a given Activity 

Minimum Minimum execution time for a given Activity 

- The Resource Metrics tab contains two panes. Click one of the panes on the left for more information: 

- The CPU & Memory pane shows gauges for peak, minimum, and average CPU and memory used over the last 24 hours. A graph shows CPU and memory used in a selected time period. The default time period is two hours; click a button to show a different time range. Hover over a point in the graph to see the measurement at that time period. 

- The Executions pane shows a graph of the number of executions that were successful or failed since the start of that instance for a maximum of the last 24 hours for the selected instance. Hover over a point in the graph to see the execution count at that time period.


## Viewing Environmental Controls

To view and change application and engine variables, perform the following steps: 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Applications section, click a running Flogo app from the listed apps. 

- Click the Environmental Controls tab. 

## Application Variables 

This section lists the application variables that are user-defined. You need to click Push Updates after modifying the values. 

## Engine Variables 

This section lists the engine variables that are associated with the Flogo runtime environment. You can add variables, modify their values, or delete variables whose names do not start with FLOGO_ . Click Push Updates to apply your changes. The Engine Variables tab includes FLOGO_LOG_LEVEL and FLOGO_OTEL_TRACE . You can add other variables as required. 

### Data Types for Engine Variables 

The supported data types are: 

- string : Text values. 
- boolean : true or false . 
- number : Numeric values. 
- password : Passwords, tokens, keys, and other sensitive values. 

When you select the password data type, the UI masks the value that you enter. The platform stores the value encrypted, and the Flogo engine decrypts it when the application starts. You do not need to change the application to use the value. 

The password data type is supported for applications managed by Flogo Provisioner and Helm charts, for both new deployments and updates to existing deployments. Existing string , boolean , and number variables are unchanged. 

### Adding an Engine Variable 

Procedure 
- On the Environmental Controls tab of the app details page, select Engine Variables . 

- Click Add Variable . 

- In the Name field, enter a name for the variable. 

- From the Type list, select a data type. To store a sensitive value, select password . 

- In the Value field, enter the value. 

- Click Push Updates . 

Result The platform saves the variable and applies it to the application. If you selected password , the platform stores the value encrypted. 

### Changing an Existing Variable to the Password Data Type 

You cannot change an existing engine variable directly to the password data type. Delete the variable, then add it again with the password data type by following the procedure above. 

Note: You cannot delete engine variables whose names start with FLOGO_ , so you cannot recreate them with the password data type. 

### Engine Variable Reference 

Name Type Description 

FLOGO_LOG_LEVEL String 
Used to set a log level for the Flogo app. Supported values are INFO , DEBUG , WARN , and ERROR . 

Default value: ERROR 

FLOGO_LOG_CONSOLE_STREAM 
String 
Used to specify the logging output stream for Flogo engine and app logs. Supported values are stdout and stderr . 

Default value: stderr 

FLOGO_OTEL_TRACE Boolean 
When FLOGO_OTEL_TRACE is set to true , OpenTelemetry tracing is enabled for the flogo app. 

When FLOGO_OTEL_TRACE is set to false , OpenTelemetry tracing is not enabled for the flogo app. 

Default: false 

FLOGO_OTEL_SPAN_KIND 
String 
Used to specify the type of span to be used in OpenTelemetry. The supported values are INTERNAL , SERVER , CLIENT , PRODUCER , and CONSUMER . 

Note: If no value or an invalid value is provided, the default value is set to INTERNAL . 

FLOGO_RUNNER_QUEUE_SIZE Integer 
The maximum number of events from all triggers that can be queued by the app engine. 

The default value is 50. 

FLOGO_RUNNER_WORKERS Integer 
The maximum number of concurrent events that can be run by the app engine from the queue. 

The default value is 5. 

FLOGO_FLOW_CONTROL_EVENTS Boolean 
If you set FLOGO_FLOW_CONTROL_EVENTS as true, the Flow limit functionality is enabled, whenever the incoming requests to trigger reach FLOGO_
RUNNER_QUEUE_SIZE limit the trigger is paused. When all the requests currently under processing are finished, the trigger is resumed again. All the connectors supporting the Flow limit functionality are mentioned in their respective user guides. 

FLOGO_FLOW_EXECUTE_BRANCHES_CONCURRENTLY false When set to true , it enables concurrent execution of activities across parallel transition branches within a flow. Activities on parallel branches execute simultaneously instead of sequentially, improving performance for I/O-bound and CPU-intensive workloads. The default value is false . Only flows with parallel transition branches are affected; sequential flows are unchanged. 

FLOGO_MAX_STEP_COUNT Integer 
The application stops processing requests once the FLOGO_MAX_STEP_COUNT limit is reached. The maximum limit is 10 Million. 

FLOGO_APP_PROP_RECONFIGURE Boolean The engine variable FLOGO_APP_PROP_RECONFIGURE should be set to true for updating an app configuration on runtime without restarting the app instance. 

FLOGO_APP_PROPS_AWS String 
You can override application properties of an application in the AWS Parameter Store on runtime using a JSON string in the FLOGO_APP_PROPS_AWS engine variable. 

FLOGO_APP_PROPS_CONSUL String 
You can override application properties of an application in the CONSUL on runtime using a JSON string in the FLOGO_APP_PROPS_CONSUL engine variable. 

FLOGO_APP_PROP_SNAPSHOTS Boolean 
When you dynamically override the app properties while the flow is running, it takes the values from the snapshot if this variable FLOGO_APP_PROP_SNAPSHOTS is set to true . 

HTTP_PROXY 
String 
If your data plane has restricted external connectivity through a proxy server, set the HTTP_PROXY and HTTPS_PROXY system variables in your app and explicitly add the proxy service URL to enable the activities to reach external APIs. 

Example: 

HTTP_PROXY=http://squid-service.default.svc.cluster.local:1234 

HTTPS_PROXY=http://squid-service.default.svc.cluster.local:1234 

After setting these variables in the Flogo app, the apps will be able to connect to the internet. 

HTTPS_PROXY 

FLOGO_LOG_CTX Boolean 
Used to enable context logging for the application. 
When set to true, context, such as application name, version, tracing details, and flow details, is added to the engine and connectors logs. 

Note: This context is always logged in JSON format. 

FLOGO_LOG_CTX_FIELDS String 
When context logging is enabled, set custom context fields in the logging. These additional fields are added to the logging context. 

Example: 
FLOGO_LOG_CTX_FIELDS="service.name=Foo,service.version=1.0.0,service.environment=dev" 

FLOGO_LOG_FORMAT String 
Used to set the log output format for the Flogo app. Supported values are TEXT and JSON. When set to JSON, the Flogo app emits logs in structured JSON format. When set to TEXT, the Flogo app emits logs in the default text/console format. 

Default value: TEXT 

Note: When using JSON log format, logs are visible in both the Log Viewer (history and live tabs) and the app pod logs. 

FLOGO_ENV String Used to set the name of the deployment environment, such as dev, staging, and production.
When enabled, by default, the deployment.environment field is set in the logging context (if enabled) and in Flogo OpenTelemetry traces and metrics. 

## Resource Configuration 

Resource Allocation for Deployed Applications: 

- Previously Deployed Apps: If you have already deployed an application using an older version, you can now reconfigure its resource allocation to optimize performance. These applications would have had a default resource allocation set at the time of deployment. 

- Flexibility for All Deployed Apps: Users can modify the resource allocation for any deployed application, regardless of whether it is newly created or an older version. This allows you to fine-tune resource usage and ensure that your applications have the resources they need to run smoothly. 

Subtopics


## Flow Limit

Flow limit is useful when the engine needs to be throttled, as the engine variable FLOGO_
RUNNER_QUEUE_SIZE specifies the maximum number of events that can be started before pausing the process trigger. This ensures that the incoming requests do not overwhelm the engine performance and the CPU and memory is preserved. 

If the number of incoming requests on the trigger exceeds the FLOGO_
RUNNER_QUEUE_SIZE limit, the engine pauses the trigger to get any new requests but continues running the existing ones. The engine resumes this trigger when all the requests currently under processing are finished. 

And this Flow limit is not enforced by the engine unless the FLOGO_FLOW_CONTROL_EVENTS variable is set to true for an application as a user-defined Engine Variable on the Environment Variable tab of the Flogo® runtime environment. 

## Environment variables associated with Flow Limit 

Environment Variable Name Default Values Description 

FLOGO_RUNNER_QUEUE_SIZE 50 The maximum number of events from all triggers that can be queued by the app engine. 

FLOGO_RUNNER_WORKERS 5 The maximum number of concurrent events that can be run by the app engine from the queue. 

FLOGO_FLOW_CONTROL_EVENTS 
N/A 

If you set FLOGO_FLOW_CONTROL_EVENTS as true, the Flow limit functionality is enabled, whenever the incoming requests to trigger reach FLOGO_
RUNNER_QUEUE_SIZE limit the trigger is paused. When all the requests currently under processing are finished, the trigger is resumed again. 

Note: All the connectors supporting the Flow limit functionality are mentioned in their respective user guides.
