# Observability in TIBCO Control Plane (Part 6)

## Application Memory Usage

Application Memory utilization displays the average memory usage distribution of the number of unique applications running over the selected time range. Memory utilization is the ratio of the amount of memory (in unit of bytes) consumed by the main app container over the limit of memory allocated for the container. 

Note: BW6 (Containers) application currently allocate a limit of 4 GB for the main app engine container in the Kubernetes deployment.

Flogo application currently allocate a limit of 1 GB for the main app engine container in the Kubernetes deployment. 

## Application Memory Usage Details 

The details page provides a graphical view to analyze average memory usage by an application over the period of time. You can click icon to hide top graph and expand the table below. 

You can view the following information on the Application Memory Usage details page: 

Column Description 

All capabilities Name of capability in which application is deployed 

App name Name of the application. Click application name to view app details page in a new window. If you click drop down arrow in the last column, you can view application instances names. 

Data Plane name Name of the data plane on which the application is deployed. 

Average % Working Set / Limit The average ratio of memory usage over the allocated limit for the app container in the target time range. 

Avg Working Set The average amount of memory in use by the App in MB. 

Current Status The status column displays the current runtime status of an application. The status is reported by monitor agent. For more information about app status, see Viewing Application Status . 

To view logs and traces, click the Expand icon in the first column. For more information, see Analyzing Logs and Traces .


## EMS Server Messages

EMS Server Messages card displays total number of messages processed by EMS server instances during the selected time range. You can view total number of outbound messages, total number of inbound messages, and the total number of pending messages. 

## EMS Server Messages Details Page 

It displays a graphical view of number of EMS server messages processed in the selected time range. By sliding the time range, you can narrow down to the exact participating EMS server in the server list. 

You can view the following information on the EMS Server Messages details page. 

Column Description 

All capabilities Name of capability 

Server name Name of the EMS server. Click the server name to view the server details page in a new window. 

Data Plane name Name of the data plane on which the EMS server is deployed. 

Pending Message Count Total number of pending messages on the EMS server. 

Message Count In Total number of inbound messages on the EMS server. 

Message Count Out Total number of outbound messages on the EMS server. 

The data displayed in the table is updated based on the time range that you select in the graph.


## EMS Server CPU Utilization

EMS Server CPU utilization card displays the average percentage CPU usage distribution of the EMS servers running in the selected time range. 

## EMS Server CPU Utilization Details Page 

It displays a graphical view to analyze average CPU utilization by an EMS Server instance in the time period. The time graph gives an observability of the number of EMS server instances that are under CPU load recorded in the selected time window. By using the time range slider, you can narrow down to the exact participating EMS server instance in the bottom list to do further analysis of the cause of the high CPU load. 

You can view the following information on the EMS Server CPU Utilization details page. 

Column Description 

All capabilities The name of capability. 

Server name The name of the EMS server. Click the server name to view the server details page in a new window. 

Data Plane name The name of the data plane on which the EMS server is deployed. 

Average % CPU / Limit This is the ratio of CPU utilization and the allocated limit for the EMS server instance. 

Average % CPU / Request This is the ratio of CPU utilization and the allocated CPU requests for the EMS server instance. 

Avg CPU The overall average millicore utilized independent of the allocated limit. 

The data displayed in the table is updated based on the time range that you select in the graph.


## EMS Server Memory Usage

EMS Server Memory usage card displays the average memory usage distribution of EMS server instances running in the selected time range. 

## EMS Server Memory Usage details page 

It displays a graphical view to analyze average memory usage by EMS server instances in the selected time range. By using the time range slider, you can narrow down to the exact participating EMS server instance in the bottom list to do further analysis of the cause of the high memory usage. 

You can view the following information on the EMS Server Memory Usage details page. 

Column Description 

All capabilities The name of capability. 

Server Name EMS Server name. Click the server name to view the server details page in a new window. 

Data Plane Name The name of the data plane on which the EMS Server instance is deployed. 

Avg % Memory / Limit The ratio of memory usage and the allocated limit for the EMS Server instance in the selected time range. 

Avg % Memory / Request The ratio of memory usage and the memory request for the EMS Server instance in the selected time range. 

Avg Working Set The average memory utilized by EMS server instance independent of the allocated limit. 

The data displayed in the table is updated based on the time range that you select in the graph.


## Enterprise Message Service Health

Enterprise Message Service Health card shows the health of all the Enterprise Message Service instances that are on dataplanes. You can view the instances, and the card can be added to the observability dashboard. For more information, see Enterprise Message Service Estate .


## Control Tower Application Instances

Application Instances card displays the number of running TIBCO ActiveMatrix BusinessWorks™ 5.x applications ( Healthy and Unhealthy ). If Adapters Service instances are part of a TIBCO ActiveMatrix BusinessWorks™ 5.x application then only a service instance count is added in the total instance count on the Applications Instances card. The application instances data is real time. To view details, click Expand . 

## Application Instances Details Page 

This page provides a graphical view to navigate quickly to the number of user application instances running in the selected time range. You can view the unhealthy incidents captured during the life cycle of the running application instances. The time graph gives an observability of the number of running application instances that have unhealthy incidents recorded in the selected time range. Using the slider, select the time range to narrow down to the exact participating applications in the app list. You can use this detailed dashboard to analyze the cause of unhealthy incidents. 

You can view the following information on the Application instances details page. The data displayed in the table is updated based on the time range that you select in the graph. The following table provides the descriptions of the fields. 

Column Description 

All Capabilities Name of the capability in which the application is deployed 

App Name Name of the application. Click the application name to view the application details page in a new window. 

Data Plane name Name of the data plane on which an application is deployed. 

Instances Number of running application instances 

Health History 
The Health History column displays the health history of an application. 

Healthy: On the graph, the Healthy count represents the count of running application instances that are running and responding to health checks 

Unhealthy: On the graph, the Unhealthy count represents the count of running application instances that are running but unable to respond to health checks either temporarily or indefinitely. 

The app Health History is unhealthy if one or more incidents have happened. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about app status, see Viewing Application Status . 

To view the traces, click the Expand icon in the first column. For more information, see Viewing Traces for Control Tower Applications .


## Control Tower Application Request Counts

The Application Request Counts card displays the number of requests (Successful and Failed) processed by the TIBCO ActiveMatrix BusinessWorks™ 5.x applications. 

## Application Request Counts Details Page 

The Application Request Counts Details page provides a graphical view of the number of requests processed over time. You can get an overview of the success and failure rate captured during the life cycle of the running application instances. By using slider, select the time range to narrow down to the exact participating app in the app list. This enables you to do further analysis of the cause of the failures. 

You can view the following information on the Application Request Counts details page. The data displayed in the table is updated based on the time range that you select in the graph. The following table provides the descriptions of the fields. 

Column Description 

All capabilities Name of the capability in which the application is deployed. 

App name Name of the application. Click the application name to view the app details in a new window. If you click the dropdown arrow in the last column, you can view service instance names. 

Data Plane name Name of the data plane on which the application is deployed. 

Requests 
The total number of requests processed by all the instances of the app. You can view the distribution of successful and failed counts in the selected time range in the context of the graph at the top. 

When you expand the application row, the Requests column displays the percentage distribution of requests across multiple service instances. 

Failures 
The percentage of failed requests from the total number of requests processed by an application. 

When you expand the application row, the Failures column displays the percentage of failed requests for each service instance. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about app status, see Viewing Application Status . 

To view traces, click the Expand icon in the first column. For more information, see Viewing Traces for Control Tower Applications .


## Control Tower Application CPU Utilization

Application CPU Utilization card displays the average percentage CPU usage distribution of the number of unique TIBCO ActiveMatrix BusinessWorks 5.x applications running in the selected time range. The percentage is the ratio of the amount of CPU utilization consumed by the application and the total available CPU capacity. 

## Application CPU Utilization Details 

Application CPU Utilization details page provides a graphical view to analyze average CPU utilization by an application over the time period. The time graph gives an observability of the number of apps that are under CPU load recorded in the target time window. Using the time range slider, you can narrow down to the exact participating apps in the app list to do further analysis of the cause of the high CPU load. 

You can view the following information on the Application CPU utilization details page. The data displayed in the table is updated based on the time range that you select in the graph. The following table provides the descriptions of the fields. 

Column Description 

All capabilities Name of the capability in which the application is deployed. 

App name Name of the application. Click the application name to view the app details page in a new window. If you click the dropdown arrow in the last column, you can view service instance names. 

Data Plane name Name of the data plane on which the application is deployed. 

Average Percentage The average ratio of CPU utilization and the allocated limit for the application. 

Average CPU The overall average millicore utilized independent of the allocated limit. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about application status, see Viewing Application Status . 

To view traces, click the Expand icon in the first column. For more information, see Viewing Traces for Control Tower Applications .


## Control Tower Application Memory Usage

Application Memory Usage displays the average memory usage distribution of the number of unique TIBCO ActiveMatrix BusinessWorks™ 5.x applications running in the selected time range. Memory usage is the amount of memory in use by the application. 

## Application Memory Usage Details 

The details page provides a graphical view to analyze average memory usage by an application in a selected time period. 

You can view the following information on the Application Memory Usage details page. The data displayed in the table is updated based on the time range that you select in the graph. The following table provides the descriptions of the fields. 

Column Description 

All capabilities Name of capability in which application is deployed 

Application name Name of the application. Click the application name to view the application details page in a new window. If you click the dropdown arrow in the last column, you can view service instance names. 

Data Plane name Name of the data plane on which the application is deployed. 

Avg Working Set The average amount of memory in use by the application in GB. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about app status, see Viewing Application Status . 

To view traces, click the Expand icon in the first column. For more information, see Viewing Traces for Control Tower Applications .


## History Logs

History logs card displays collected logs from various user applications of all capabilities at a single place. This card provides a single, convenient location to view all collected logs, eliminating the need to navigate through specific application instances. 

To add History Logs card on the Observability dashboard, click Add Card button in the top-right corner and select History Logs card from the General section. 

- If you click next to the log, you can view the details page. 

- You can search in the logs by using keyword or different search criteria available. 

- You can save the search criteria by using Save Search Criteria option. 

- To change view of card, click settings icon . 

## Setting the Time Range 

You can set the time range of the logs that are shown. The time range also determines the logs that you download. 

- Click 1h , 6h , 1d , or 7d to show the logs of the last hour, 6 hours, 1 day, or 7 days. 

- Click the calendar icon ( Add custom Date ) to set a custom range. Select the From and To date and time, and then click Apply . 

The Time filter shows the applied time range. To remove the time range, click x on the filter. 

## Accessing the History Logs from the Application Details Page 

On the application details page, click History Logs tab to view the Logs data for an application. 

## Downloading the History Logs 

You can download the logs that match the applied time range and filters as plain text or CSV. For more information, see Downloading Application Logs . 

## Accessing the History Logs from the Card Details Page 

On the card details page, click History Logs tab to view the Logs data for the app list.
