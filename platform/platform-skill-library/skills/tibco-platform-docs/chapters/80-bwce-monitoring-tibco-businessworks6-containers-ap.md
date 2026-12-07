# BW6: Monitoring TIBCO BusinessWorks6 (Containers) applications

## Monitoring TIBCO BusinessWorks6 (Containers) applications

The following topics describe how to view and monitor the provisioned TIBCO BusinessWorks6 (Containers) applications from the Web UI. 

• Viewing Implementation Process 

• Viewing Application Endpoints 

• Viewing Monitoring Details 

• Viewing Environmental Controls 

• Viewing Logs 

• Viewing Traces 

Subtopics


## Viewing Implementation Process

You can view a process list of a TIBCO BusinessWorks6 (Containers) app on the Processes tab of an App Details Page. This presents a read-only static tree view of all the processes deployed for the TIBCO BusinessWorks6 (Containers) apps. 

To view the processes: 

Procedure 
- Log in to TIBCO Control Plane and go to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Processes tab. 

The process list is displayed in the Processes tab. Each process contains the following properties if available: 

- Created By 

- Date Created 

- Modified By 

- Date Modified


## Viewing Application Endpoints

To view the endpoint of an application: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Endpoints tab. All the endpoints are shown. 

The Internal URL is used to invoke endpoints of service applications from another application. For more information, see Application to Application communication using Internal URL . 

The app's endpoint visibility can be private or public. By default, all the endpoints are private. 

Note: For public endpoints to work over the Nginx ingress, add config use-forwaded-headers to True in Nginx ConfigMap ingress-nginx-controller under Namespace ingress-nginx . 

## Changing Endpoint Visibility 

To change an app's endpoint visibility to private or public: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Endpoints tab. 

- Click Set Endpoint Visibility to change from Private to Public or vice versa. Select the Ingress Controller Name option that you want to change. 
You are shown a warning that this can cause a service outage for the clients. 

- Click Save Changes or Cancel . 

Note: The Visibility toggle button is now available individually for all Service Port options. 

## Application to Application communication using Internal URL 

You can invoke the endpoints of service applications using the internal URLs. 

Procedure 
- Go to the service application having an endpoint and select the Internal URL button to copy its internal URL. For example, bw-cldhe2qo25gi896buhs0.bw-qa-pol-tru-app-ns.svc.cluster.local:9473 . 
- Navigate to TIBCO Business Studio for BusinessWorks and create a client application. Configure the Invoke activity or HTTP Client Shared Resource and provide the internal URL and append the service path at the end of the URL. For example, http://bw-cldhe2qo25gi896buhs0.bw-qa-pol-tru-app-ns.svc.cluster.local:9473/resource/test . 
- Create a container application EAR and deploy the application to the platform and then scale the application. 

Result After deploying, the application can invoke the endpoint of a service application. 

## Configuring UDP endpoints for BW6 (Containers) applications 

Procedure 
- Deploy the app using Helm managed way. 
- In deploy flow, YAML configuration page, edit the service section to add the port and set protocol to UDP. 
For example, service:
allocateLoadBalancerNodePorts: true
type: LoadBalancer
ports:
- name: udp-port
port: 8080 
targetPort: 8080
protocol: UDP
serviceDescription: "" 

This will create a service resource with UDP protocol and port 8080 
You can then hit it using "nc -v -u <<host>> 8080 

Note: The host can be <app-name>.<dp-namespace>.svc.cluster.local from within K8s cluster or external ip of the load balancer.


## Viewing Monitoring Details

You can monitor the process and activity instrumentation statistics of your TIBCO BusinessWorks6 (Containers) apps on the Monitoring tab of the Application Details page. 

To view the app monitoring information: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Monitoring tab. 
- Select an app instance from the instance list. 

- The tabs and panes within the Monitoring tab and the monitoring information displayed vary, based on the app type. This is described in the following sections. 

- There is a refresh button above and to the right of each statistics table. Click the Refresh button. 

Subtopics


## Monitoring Tab

The Monitoring tab contains the following: 

- The Processes tab shows information on processes, such as the number of instances that have started, completed, and failed, the execution time, and the elapsed time. Select a process from the list on the left to see its details. You can also use the search control to find a process in the list. 

- The Resource Metrics tab contains two panes. Click one of the panes on the left for more information: 

- The CPU & Memory pane shows gauges for peak, minimum, and average CPU and memory used over the last 24 hours. A graph shows CPU and memory used in a selected time period. The default time period is 2 hours; click a button to show a different time range. Hover over a point in the graph to see the measurement at that time period. 

- The Executions pane shows a graph of the number of executions that were successful or failed since the start of that instance for a maximum of the last 24 hours for the selected instance. Hover over a point in the graph to see the execution count at that time period.


## Viewing Environmental Controls

To view and change the application variables: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Environmental Controls tab.


## Viewing Execution History

Note: Execution history tab is visible only when database resource is selected while provisioning BW6 (Containers) capability. 

You can view the execution history of all the running TIBCO BusinessWorks6 (Containers) apps on the Execution History tab of the app details page for up to 45 days. 

To view the execution history of an application: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Execution History tab. 

Note: If execution history is not enabled for an application, the following message is displayed on the Execution History tab: 

Execution history includes the following information: 

Option Description 

Process Name The process name. 

Status 
Indicates whether this execution of the app is completed successfully or had errors. Status includes: 

- Completed 

- Faulted 

- Cancelled 

Process Instance ID The process instance ID. 

App Instance ID The app instance ID. 

Duration(ms) Length of time for this execution of the app in hours:minutes:seconds. 

Start Time The start time of the app execution. 

End Time The end time of the app execution. 

Refresh Execution History Refreshing displays all the latest activity data. 

Search Input/Output Data Search for the input or output data. 

View Details 

Displays the Activity Name, Status, and the date and time the activity was created on. 

Displays any sub-process available for the process. 

Execution History Filters 

Field Description 

Time Range 
Limits results by the time of execution. Ranges include: 

- Last 2 hours 

- Last 4 hours 

- Last 24 hours 

- Yesterday 

- This week 

- Last 30 days 

- Last 45 days 

- Custom 

Status 
Limits result based on the selected Status. 

- Completed 

- Faulted 

- Cancelled


## Viewing Logs

You can view logs for your TIBCO BusinessWorks6 (Containers) applications on the Logs tab of an app details page. Historical logs are displayed from a selected time range (5 minutes by default), or can be viewed in a scrolling real-time display. 

Note: To support logstash json format output, set the environment variable BW_LOG_FORMAT = Logstash JSON in Environmental Controls > Engine variable . 

To view logs: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Logs tab. 

The last 24 hours of logs are shown. 

- On selecting the Filters control, a Select Filters window is displayed. Click a range in the Time range list to select a different range of logs to view. 

- In addition to the predefined times in the Time range control, you can also specify a custom time range by selecting the Custom range and entering a range. 

- You can search through log entries using the search box. 

- By default, logs are summarized in a table format. You can also view the raw logs by clicking the Raw tab. Return to the table view by clicking the Table tab. 

- By default, all log information is shown. You can also filter logs to only show specified levels of logs, such as only showing error logs. To filter logs, select one or more log levels in the Level control. 

In addition to historical logs, you can also view real-time logs, which are continually updated in real time. 

## Viewing Real-time Logs 

To view the real-time logs: 

Procedure 
- Click the Realtime control to toggle on real-time logs. 

The last hour of app logs is displayed in a scrolling window in the Logs tab, and continually update in real time. They are refreshed every 10 seconds, and new log data is added to the top of the display. 

- To return to historical logs, click the Realtime switch and toggle it off, or select a range in the Time range control.


## Viewing Traces

To view the traces for an application: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Traces tab. 

- On selecting the Filters control, a Filters window is displayed. 

The Time range field filters different range of traces to view based on time. 

The Limit field displays the number of traces on the page. 

To enable logging for OpenTelemetry traces and metrics, configure the following environment variables at runtime: 

- OTEL_TRACES_EXPORTER="otlp,logging" 

- OTEL_METRICS_EXPORTER="otlp,logging" 

- BW_LOGGER_OVERRIDES="io.opentelemetry=ALL"


## Viewing Helm Configuration

You can view all the helm chart configurations on the Helm Configuration tab of the app details page. 

Note: The Helm Configuration tab is visible only for helm chart deployed apps. 

To view helm chart configurations: 

Procedure 
- Log in to TIBCO Control Plane and navigate to the Data Plane details page. 
- On the Applications tab, click a running TIBCO BusinessWorks6 (Containers) application from the listed apps. 
- Click the Helm Configuration tab. 

- The Release Status field displays the helm chart release status. 

- To view additional information about the helm chart release and helm revision history, click View more details link. This displays additional release details like Release Status , Release Description , Deployed Date , Updated Date , Chart Name , and Chart Version . Also, it shows all helm revision history for the application in table format. For each helm revision, Release Status , Release Description , Deployed Date , Updated Date , Chart Name , and Chart Version are shown. There is Actions column at the end, with two actions: Rollback and Download .
Using Rollback , you can rollback to that particular revision. Use Download to download the computed values yaml for that particular revision. 

- In the YAML Editor, you can update the app configuration details and click Push Changes to update the changes. To download the computed or user supplied values as a yaml file, click Download . 

- To view the computed values for the helm chart, select the All Computed Values toggle button. If the toggle button is not selected the user supplied values are displayed.
