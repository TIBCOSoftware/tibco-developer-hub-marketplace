# Observability in TIBCO Control Plane (Part 5)

## Viewing Observability Dashboard

TIBCO Control Plane provides the dashboards such as Request Counts, CPU Utilization, Memory Usage, and Application instances. To view the Observability dashboard, in TIBCO Control Plane , click the Observability menu from the left navigation. 

Before you begin 

- You must have either Application Manager or View Applications permission to view observability dashboard. for more information, refer Permissions . 

Observability dashboard provides a graphical view (in the form of a chart, bar graph) for applications, request counts, CPU utilization, memory usage, and other metrics. You can drill down the charts to view more information. You can customize the Observability dashboard. For more information, see Customizing Observability Dashboard . 

You can perform the following tasks on the Dashboard: 

- You can use the data plane filter at the top to filter data for a selected data plane. By default Global Observability Data Planes option is selected. It means data for all the data planes that use the Global Observability resource is displayed. If you have explicitly configured observability resource at the data plane level, those data planes are listed in the filter. 

- To refresh the chart data, click Refresh . 

- To drill down, click Expand on the card. 

- To filter the chart data, click the Filter icon. For more information about Filters, see Filtering Observability Data . 

Note: Observability dashboard displays data from data planes, which are registered in the current region only. 

## Integration Summary Card 

Integration summary cards display the following information: 

- Number of BW6 (Containers) or Flogo apps that are currently running on data planes. 

- Total number of requests processed by the apps in the last 24 hours.


## Customizing Observability Dashboard

You can customize the layout and filters of the Observability dashboard. User-specific profiles are saved automatically and can be restored later. You can also create snapshots of their profiles and reset to a default profile. 

## Customization Options 

Users can customize the dashboard as follows: 

- Adding metrics cards : Select cards from Platform Capabilities, including BW6 (Containers), Flogo, and EMS on Kubernetes Data Plane, and BW5 on Control Tower. 

- Reordering cards : Choose the order in which cards appear on the dashboard. 

- Adding multiple cards of the same type with different filter criteria. 

## User Profile 

Autosave Profile 

Changes in the custom observability dashboard layout and filters are saved automatically as profile unique to the user. This allows the same user to log in on any browser and the saved custom layout and corresponding filters are automatically restored from the autosaved profile. 

Snapshot Profile 

Users can save a snapshot of the current profile as a checkpoint that can be restored later. Click the Ellipsis icon next to the Add card button. Select Save Snapshot to save a snapshot of the current profile. 

Default Profile 

On the first-time login to TIBCO Control Plane , a default profile is loaded with the following set of cards. You must have respective capabilities provisioned to view the default cards. 

Your profile is autosaved if you do any customization in the dashboard. The dashboard data is based on the context of the Data Plane or Global observability resource configuration selected in the main dropdown menu. When you reset your profile back to default, all your previously saved custom layout and filters are removed and will no longer be available. 

Default Cards 

- Integration Summary 
- BW6 (Containers) and Flogo Capabilities on Kubernetes Data Planes 

- Application Request Counts 
- Application CPU Utilization 
- Application Memory Utilization 

- EMS Capability for Kubernetes Data Planes 

- EMS Server Messages 
- EMS Server CPU Utilization 
- EMS Server Memory Usage 

- BW5 Capability on Control Tower 

- Application Request Counts 
- Application CPU Utilization 
- Application Memory Usage 

## Adding a Card to the Dashboard 

To customize Observability dashboard, add metrics cards from the available metrics. 

Procedure 
- In the TIBCO Control Plane UI, click Observability menu from the left navigation. 
- Click Add Card in the upper-right corner. 

- Select metrics to add. 

- Click Add to dashboard . 

The selected metrics card gets added to the dashboard.


## Filtering Observability Data

You can filter the data of the card on the dashboard and details page by using different filters. By default all charts display observability metrics collected during the last 24 hours except for the Application Instances card, which displays real-time data. You can filter data by time maximum up to last 48 hours. 

- You can specify one or more tags to filter data by tags. If multiple tags are applied, data from apps having at least one of the tags is displayed. You can specify a maximum five tags at a single time. 

- For Application CPU Utilization card, you can use the CPU usage threshold to filter by using the custom threshold percentage. 

- For the Application Memory Usage card, you can use the Memory usage threshold to filter by using the custom threshold percentage. 

- On the details pages, click to view more granular data. You must narrow the time range on the graph to enable this icon. To view granular data, the selected time range must be more than 5 hours. 

- You can rename the card. 

## Available Filters 

After you create the dashboard, you can apply the filters to filter the data. Using filters, you can modify your view and explore your data in real-time. 

Time Ago 

Filter data points based on the number of hours ago (up to 48 hours). The default is the last hour. 

Data Plane 

Applicable when the Global Observability Configuration resource is selected in the dropdown on Observability dashboard. This filter allows filtering by a specific data plane. Only one data plane can be selected. To configure the Global Observability resource, see Configuring Observability Resource . 

Value Range 

Filter results based on value range operators (Above, Below, Between). Examples: Filter data points for the ratio of the Application Memory Usage over the Allocated Resource Limit collected that is only above 80%. 

Tags 

Filter based on tags associated with TIBCO BusinessWorks 6 (Containers) and TIBCO Flogo apps. 

Metrics Labels 

Further narrow down the results using metrics labels collected in Prometheus. Every metrics label value added is added as a “AND” matching criterion. If multiple values of the same metrics label are added, it is treated as an “OR” match criterion. 

Examples: 

To filter on the application name = myApp1 or myApp2 deployed in the application namespace = myAppNamespaceC, add the following app labels: 

- Label application_name = myApp1 

- Label application_name = myApp2 

- Label application_namespace = myAppNamespaceC 

## Chart Presentation 

You can select the chart display type as Line chart or Treemap.


## Adding Multiple Dashboards

In TIBCO Control Plane, you can create multiple Observability dashboards. Control Plane provides a default dashboard. You can add more dashboards as per your needs. 

To add a dashboard, on the Observability page, click Add dashboard button. Specify unique name for the dashboard and click Save . 

You can add cards on newly created dashboard. You can switch between different dashboards from the dropdown at the top. To delete a dashboard, click delete icon next to dashboard in the dropdown.


## Observability Dashboard Cards

Subtopics


## Application Instances

Application instances card displays the number of running app instances (Healthy and unhealthy). Each application can have one or more instances (replicas) running. The application instances data is real time. To view details, click Expand . 

## App Instances Details Page 

The App instances details page provides a graphical view to navigate quickly to the number of user app running instances over time in the selected time range. You can view the unhealthy incidents captured during the life cycle of the running app instances. The time graph gives an observability of the number of running app instances that have unhealthy incidents recorded in the selected time range. By selecting the time range using the slider, you can narrow down to the exact participating apps in the bottom app list. This enables you to do further analysis on the causes of the unhealthy incidents. You can click icon to hide top graph and expand the table below. 

You can view the following information on the App instances details page. The data displayed in the table is updated based on the time range that you select in the graph. 

Column Description 

All Capabilities Name of capability in which application is deployed 

App Name Name of the application. Click application name to view the app details page in a new window. If you click the dropdown arrow in the last column, you can view application instances names. 

Data Plane name Name of the data plane on which an application is deployed. 

Instances Number of application running instances 

Health History 
The Health History column displays the health history of an app. 

Healthy: On the graph the Healthy count represents the count of running app instances that are running and responding to health checks 

Unhealthy: On the graph, Unhealthy count represents the count of running app instances that are running but not able to respond to health checks either temporarily or indefinitely. 

The app Health History is unhealthy if there are one or more incidents happened. Click the dropdown arrow in the last column to view incident history. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about app status, see Viewing Application Status . 

To view logs and traces, click the Expand icon. For more information, see Analyzing Logs and Traces . 

Note: For BW6 (Containers) apps, traces can be enabled by setting the engine variable BW_OTEL_TRACES_ENABLED to true. By default, it is false. 

Note: For Flogo apps, traces can be enabled by setting the engine variable FLOGO_OTEL_TRACE to true. By default, it is false.


## Application Request Counts

Application Request Counts card displays the number of requests (successful and failed) processed by applications. 

## Application Request Counts Details Page 

The Application Request Counts Details page provides a graphical view of number of request processed over time. You can get an overview of success and failure rate captured during the life cycle of the running app instances. By sliding the time range, you can narrow down to the exact participating app in the app list. This enables you to do further analysis of the cause of the failures. You can click icon to hide top graph and expand the table below. 

You can view the following information on the Application Request Counts details page. The data displayed in the table is updated based on time range you select in the graph. 

Column Description 

All capabilities Name of capability in which application is deployed 

App name Name of the application. Click application name to view app details page in a new window. If you click drop down arrow in the last column, you can view application instances names. 

Data Plane name Name of the data plane on which the application is deployed. 

Requests 
The total number of requests processed by all the instances of the app and the distribution of successful and failed counts in the selected time range in the context of the graph at the top. 

When you expand application row, Requests column displays the percentage distribution of requests across multiple application instances. 

Failures 
Displays the percentage of failed requests from the total number of requests processed by an application. 

When you expand application row, Failures column displays the percentage of failed requests for each application instance. 

Current Status The status column displays the current runtime status of an application. The status is reported by monitor agent. For more information about app status, see Viewing Application Status . 

To view logs and traces, click the Expand icon in the first column. For more information, see Analyzing Logs and Traces .


## Application CPU Utilization

Application CPU utilization card displays the average percentage CPU usage distribution of the number of unique applications running over the selected time range. The percentage is the ratio of the amount of CPU utilization (in unit of core as 1 CPU) consumed by the main app container over the limit of CPU allocated for the container. 

Note: BW6 (Containers) application currently allocates a limit of 1 CPU for the main app engine container in the Kubernetes deployment.

Flogo application currently allocates a limit of 0.5 CPU for the main app engine container in the Kubernetes deployment.

The unit of display in the UI is using millicore (commonly abbreviated as m) where 1000m = 1 CPU. 

## Application CPU utilization Details 

The details page provides a graphical view to analyze average CPU utilization by an application over the time period. The time graph gives an observability of the number of apps that are under CPU load recorded in the target time window. By using the time range slider, you can narrow down to the exact participating apps in the bottom app list to do further analysis of the cause of the high CPU load. 

You can view the following information on the Application CPU utilization details page. The data displayed in the table is updated based on the time range that you select in the graph. 

Column Description 

All capabilities Name of capability in which application is deployed 

App name Name of the application. Click the application name to view the app details page in a new window. If you click the dropdown arrow in the last column, you can view application instances names. 

Data Plane name Name of the data plane on which the application is deployed. 

Average Percentage The overall average ratio of CPU utilization over the allocated limit for the app container in the selected time range. 

Average CPU The overall average millicore utilized independent of the allocated limit. 

Current Status The status column displays the current runtime status of an application. The status is reported by the monitor agent. For more information about app status, see Viewing Application Status . 

To view logs and traces, click the Expand icon in the first column. For more information, see Analyzing Logs and Traces .
