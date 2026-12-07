# Observability in TIBCO Control Plane (Part 7)

## Audit History

The Audit History card displays the audit trails to track events that occur during transactions. This gives you more insights into various events happening in the business processes. 

Before you begin 

- You must have already configured the Logs server in your Kubernetes cluster. The following third-party tools are supported: 

- Logs server: Elasticsearch 8.15.2 

- If Control Plane otel-collector service is not enabled, see Enabling Audit trail section below. 
- (Optional) If you don't need Control Plane log service, but want to have audit trail then set the global.tibco.logging.fluentbit.enabled=false and otel-collector.enabled=true in tibco-cp-base chart values . 

## Enabling Audit Trail 

Audit Trail requires the CP otel-collector service. You must enable this service for audit events to be collected. Audit events are stored in the same Elasticsearch instance as logs, but in a separate index. If Control Plane otel-collector service is not enabled, use the following steps to enable it. 

Procedure 
- Export current values of tibco-cp-base chart. Run the following command to export your current Helm chart values. 
helm get values <release-name> -n <namespace> > current-values.yaml 
- Edit current-values.yaml. Add or change the following configurations. 
otel-collector:
enabled: true

global:
tibco:
logging:
fluentbit:
enabled: false # Set to false only if you do NOT need the CP log service
external:
logserver:
endpoint: \"https://<elasticsearch-host>:9200\"
username: \"<es-username>\"
password: \"<es-password>\"
index: \"<log-index-name>\"
auditserver:
index: \"audittrail\" # This is the default value; change it if needed 
Ensure otel-collector.enabled is set to true. Audit trail does not function without it. 

- Upgrade using the values file: Run the helm upgrade command to apply your changes: 
helm upgrade <release-name> tibco-platform/tibco-cp-base \
--version <current-chart-version> \
--namespace <namespace> \
--values current-values.yaml 

## Audit History Card 

To add Audit History card on the Observability dashboard, click Add Card button in the top-right corner and select Audit History card from the General section. 

On the Audit History card you can: 

- View Audit event details 

- Search for Audit Events using filters 

- Change the column view from the Settings dialog 

- Save Search Criteria 

Click hamburger menu icon to view audit event details: 

## Accessing the Audit History from a Custom Card Details Page 

On a custom card details page, click Audit History tab to view the audit trail for the app list. 

## Accessing the Audit History from the Application Details Page 

On the application details page, click Logs > Audit History tab to view the audit trail for an application.


## Business Activities

The Business Activities card provides enhanced capabilities for tracing and monitoring business processes across multiple applications. This enables you to gain visibility into complex business activities, such as "purchase order processing," by tracing their flow across different applications within your environment. Business Process describes the chain of successive and chronological events that need to be recorded. For example: an Order process, a Trade process, a Claim process, an Invoicing process, a Payment process, and so on. This functionality is enabled through a TIBCO Flogo® Connector for TIBCO® AuditSafe. 

Before you begin 

- You must have deployed and set up TIBCO Flogo® Connector for TIBCO® AuditSafe. For more information, see TIBCO Flogo® Extension for Visual Studio Code documentation. 
- Configure the Business Activities fields in the Observability resource. 

To add Business Activities card on the Observability dashboard, click Add Card button in the top-right corner and select Business Activities card from the General section. 

## Accessing the Business Activities tab from a Card Details Page 

On a card details page, click Business Activities tab to view the business processes data for the app list. 

From the Business Activities tab you can: 

- View Transaction Details. 

- Change the column view from the Settings dialog. 

- Search for transactions using filters. 

- Save Search Criteria 

## Accessing the Business Activities tab from the Application Details Page 

On the application details page, click Business Activities tab to view the business processes data for an application.


## PromQL Card

TIBCO Control Plane offers two PromQL card types on the Observability dashboard. You can use these cards to run custom Prometheus queries against connected Data Planes. 

- PromQL Range Query : Runs a range query over a time window and plots the result as a line chart. 

- PromQL Instant Query : Runs a point-in-time query and renders the result in one of six chart styles. 

## Adding PromQL Card 

Use the following steps to add a PromQL card: 

- In TIBCO Control Plane, open the Observability dashboard. 
- Click the Add Card button. This opens the card catalog. 
- Under Integration General > PromQL , select either PromQL Range Query or PromQL Instant Query . 
- The card appears on the dashboard with the filter dialog open. 
- Enter a PromQL expression, configure settings, and click Apply . 

## PromQL Range Query Card 

This card runs a Prometheus range query over a configurable time window, up to 48 hours. It renders the results as a multi-series line chart. 

Tab Contents 

PromQL Query This tab contains a code editor with autocomplete for entering the range query. 

Filters This tab contains a time range slider. 

Example Queries 

Use Case 

Query 

CPU utilization over time 

k8s_container_cpu_limit_utilization_ratio{app_type='flogo'}[1h] 

Memory usage trend 

k8s_container_memory_request_utilization_ratio[30m] 

Request rate 

rate(http_requests_total{job='api-server'}[5m]) 

Error ratio 

sum(rate(http_requests_total{status=~'5..'}[5m])) / sum(rate(http_requests_total[5m])) 

## PromQL Instant Query Card 

This card runs a Prometheus instant query at the current time. It renders the result in one of six visualization styles. 

Enter your Prometheus Query Language expression in this field. The query is run against the connected data plane to fetch real-time metric data. 

Select the visualization type to determine how the query results are rendered. Choose the format that best fits the nature of the data returned by your query. 

Single Stat 

Bar 

Gauge 

Arc gauge showing a ratio within a configurable [min, max] range. 

Pie Chart 

Table 

When query results include Prometheus labels, clickable chips appear above the visualization. 

Instant Query Examples 

Use Case 

Suggested Chart 

Query 

Target health 

Single Stat 

count(up == 1) 

Running pods 

Gauge (max=50) 

count(kube_pod_status_phase{phase="Running"}) 

CPU by pod 

Bar 

k8s_container_cpu_request_utilization_ratio 

Memory breakdown 

Pie 

k8s_container_memory_limit_utilization_ratio 

All series 

Table 

up


## Analyzing Logs and Traces

You can use TIBCO Control Plane to debug issues with applications by analyzing logs and traces. TIBCO Control Plane provides single interface to view logs and traces for applications deployed on data planes. 

## Viewing Logs and Traces 

You can view Logs and Traces by using one of the following ways: 

From the Observability page 

- On the Observability page, click Expand on a card. 

- You can view logs and traces for an application in one of the following ways: 

- In the list of applications, click the Expand icon. The Logs and traces window is opened. You can keep this window open and view logs and traces as you click on other application names in the list. 

- Click an application name to open application details page in a new tab. 

From the Application Details page 

On the application details page, click Logs and Traces tabs to view the Logs and Traces data for an application. 

## Logs 

The Logs tab displays both Real-time logs and historical logs. Real-time logs are refreshed every 10 seconds. In historical logs, logs for last 5 minutes are displayed. Log level (Info, Debug, Warning, Error) is displayed in the first column. You can switch between Table view and Raw view. You can search through log entries using the search box. 

To filter the log data, click Filters . You can filter the data by using time range, custom date and time range, Log level, and application instances. 

## Traces 

The Traces tab displays the traces for an application. A trace represents a complete execution made up of single or multiple spans. By default the graph displays 100 traces and traces data for the last hour. Click a trace on the graph to view trace details. 

On the Traces tab, you can perform the following tasks: 

- To filter data, click Select filters . You can filter by using time range and number of traces. 

- To download the traces, click Download Results . 

- Sort the data based on predefined options from the Sort dropdown. 

- To view dependency between services, click Deep Dependency Graph . 

The Deep Dependency Graph displays transitive dependency between services. The deep dependency graph describes how the services in traces are connected.


## Downloading Application Logs

You can download the application logs from the Control Plane UI and use them to troubleshoot issues. You do not need access to the log server to download the logs. 

You can download two kinds of logs: 

- History Logs : the logs stored in the log server. You can download them as plain text or CSV. The downloaded file contains the logs that match the time range and filters applied in the History Logs viewer. 

- Real Time Logs : the live logs of the running application. You can download them in text format. 

## Prerequisites 

- A log server is configured for the data plane. For more information, see Preparing Logs and Traces Servers . 

## Downloading History Logs 

- Navigate to the Application details page. 

- Click Logs tab, and then click History Logs . 

- Set the time range, and apply any search criteria or filters. The downloaded file contains only the logs that match search criteria and filter. 

- Click the more options ( ... ) button next to the search bar, click Download Logs As , and then select Plain Text or CSV . 

Your browser saves the file in its default download location. The file contains the latest logs first. 

## Downloading Real Time Logs 

- Navigate to the Application details page. 

- Click Logs tab, and then click Real Time Logs . 

- Apply any filters, such as log level or instance. 

- Click Download . 

## Downloading History Logs from the Observability Dashboard 

On the History Logs card, use the same Download Logs As option to download the logs. For more information about the card, see History Logs . 

## Limits and Considerations 

- A history log download is limited to a maximum of 5 MB. To download more logs, narrow the time range or add filters, and download again. 

- A real-time log download contains up to 500 log lines.


## Viewing Traces for Control Tower Applications

The Traces tab displays the traces for an application. A trace represents a complete execution made up of single or multiple spans. By default the graph displays 100 traces and traces data for the last hour. Click a trace on the graph to view trace details. 

Trace Details View 

On the Traces tab, you can perform the following tasks: 

- To filter data, click Select filters . You can filter by using time range and number of traces. 

- To download the traces, click Download Results . 

- Sort the data based on predefined options from the Sort dropdown. 

- To view dependency between services, click Deep Dependency Graph .
