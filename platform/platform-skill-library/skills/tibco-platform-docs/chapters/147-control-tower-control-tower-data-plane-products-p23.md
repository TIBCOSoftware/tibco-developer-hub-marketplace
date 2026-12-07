# Control Tower: Control Tower Data Plane: Products (Part 23)

## TIBCO BusinessEvents® Enterprise Edition

You can use TIBCO BusinessEvents® Enterprise Edition to abstract and correlate meaningful business information from the events and data flowing through your information systems, and take appropriate actions using business rules. By detecting patterns within the real-time flow of events, TIBCO BusinessEvents can help you to detect and understand unusual activities as well as recognize trends, problems, and opportunities. TIBCO BusinessEvents publishes this business-critical information in real time to your critical enterprise systems or dashboards. For more information, see TIBCO BusinessEvents . 

On the product landing page, you have to configure the Control Tower Data Plane . To add or deploy the product to the registered Control Tower Data Plane . Click Configure , which navigates you to the Data Plane Configuration page. Once you configure the data plane, you can view the product card. 

## View Applications 

The Applications page lists every TIBCO BusinessEvents application deployed on the registered domains of the selected data plane. From here, you can check application health at a glance, expand an application to see its instances, and open an instance to view its metrics and configuration. 

To navigate to the applications home page, click the BusinessEvents product card. 

The page header shows the page title, a short description, the Dataplane ID and Last modified values. Both values have a copy icon ( ) beside them. 

Use More / Less to expand or collapse the description and identifier area. 

The TIBCO BusinessEvents applications across all the domains that are registered in a particular data plane are listed as the following: 

Fields Description 

Application Name The Application Name is the name of the deployed BusinessEvents application.
To view all the instances in that particular application along with its details, click the Application Name . To search for any application, click the filter ( ) icon on the Application Name column. 

Domain The name of the Domain where the application is deployed. To search for the registered Domain, click filter ( ) icon on the Domain column. 

Status 
The status provides the number of instances of this application that are running and stopped. For example, 2 Running 0 Stopped means that this application has two running instances and there no stopped instances. 

Note: The Status column counts the instances of the application, not applications. 

Cluster The name of the Cluster, if it is a clustered BE application. If it is an unclustered BE application, then the Cluster value is NA . 

Last Updated The time the displayed information was last retrieved. 

Sorting: Select the sort ( ) icon in a column header to sort by that column. You can sort every column except Status . 

Filtering: Select the filter ( ) icon in a column header to filter by that column. You can filter by Application Name , Domain , and Cluster . 

The filter panel provides a match-condition list (for example, Contains ), a value field, and Clear and Apply buttons. Filters on different columns apply together. 

Click the dropdown icon to view the instances of a particular application on the same page. 

Note: The data is not auto-refreshed. If you are on the same screen for a long time, click the refresh icon on the upper right. And to refresh a particular application, click the refresh icon in that application row. 

## Viewing Instances of an Application 

Select the arrow at the start of a row to expand it. The instances of that application appear beneath it, with the same columns as the Instances page. 

Select the application name to open the full Instances page instead. 

## Paging Through Results 

A table displays the data in pages. The message displayed below the table indicates the currently viewed rows and the total row count. For example, Showing 1 to 10 of 25 appears. 

You can select the page-size list to select 10 , 25 , 50 , or 100 rows per page. 

If the table contains multiple pages, navigation controls are displayed. These controls allow you to move to the first , previous , next , and last page. If all rows fit on one page, the system hides these controls. Only the current page number is displayed. 

## Display controls 

The following controls are displayed above the table: 

- The Toggle Size button switches between a compact and a comfortable row height. 
- The Columns ( ) icon shows or hides individual columns. 
- The Full Screen ( ) icon opens the table in full screen. 

## Refreshing the Data 

- The Refresh ( ) icon above the table reloads the whole page. 
- The Refresh ( ) icon at the end of each row reloads only that specific application. 

Important: The page does not refresh automatically. The values shown are a snapshot from the time given in Last Updated . Refresh the page to see current data. 

Subtopics


## View Instances

The Instances page lists every running and stopped instance of a single BusinessEvents application. You can check the state of individual engines and open an instance's metrics on this page. 

To navigate to the Instances page, select an application name on the Applications page. 

Fields Description 

Instance Name The named instance of the application running on a particular machine. To view the metrics and the instance detail of a particular instance, click the Instance Name . 

Process ID The process identifier of the engine on its host machine. 

Processing Unit 
The name of the processing unit for the BE-engine. 

Up Time Displays the number of days and hours that this instance has been running.
You can sort the uptime. 

Machine Name The name of the machine on which this process engine or instance is running. 

Status The state of an instance or process engine. Click the Status tab to filter the state of an instance according to Running , Stopped . 

Service Instance Type The name of the Engine role for the specific instance. For example, Inference or Cache. You can select the service instance type from the dropdown list. 

Sorting: All seven columns can be sorted. Select the sort ( ) icon in a column header to sort by that column. 

Filtering: Select the filter ( ) icon in a column header to filter by that column. 

- Instance Name: Enter a text value to filter by instance name. For example, enter MyInstance . 
- Process ID : Enter a text value to filter by process ID. For example, enter 1234 . 
- Machine Name : Enter a text value to filter by machine name. For example, enter Server01 . 
- Status : Select a value from the provided list to filter by status. For example, select Running . 
- Service Instance Type: Select a value from the provided list to filter by service instance type. For example, select Inference . 

## Paging, Display Controls, and Refresh 

The page provides controls that function the same as those on the Applications page. You can select a page-size list to select 10 , 25 , 50 , or 100 rows per page. Other available controls include the Toggle Size button, the Columns selector ( ), the Full Screen ( ) option, and the Refresh ( ) icon. 
The page does not refresh automatically. 

## Unclustered Applications 

If an application is not clustered, its Cluster value on the Applications page is NA . If you click an unclustered application and go to the Instances page, you see all the unclustered instances for the same application name within that domain. This view does not show the members of a single cluster.


## Instance Details

The Instance Details page shows the configuration and runtime metrics of a single BusinessEvents engine instance. You can use this page to inspect engine properties, chart performance metrics over a time range, and review the configuration values the instance that is used, for instance deployment. 

In the Instance Details section, you can view the Host Name, Deployment Status, Process ID, BE Home, Used Memory, Instance Type, Processing Unit, CPU Usage, JMX Port, Up Time, and Deployment Path of an instance. 

To navigate to this page, select an Instance Name on the Instances page. 

## Instance Details Panel 

The panel at the top of the page lists the properties of the selected instance. 

Fields Description 

Host Name The machine on which the instance runs. 

Deployment Status The status of the instance that is deployed. 

Process ID 
The process identifier of the engine on its host machine. 

BE Home BusinessEvents installation directory. 

Used Memory The current memory usage in megabytes (MB). 

Instance Type The name of the Engine role for the specific instance. For example, Inference or Cache. 

Processing Unit The name of the processing unit configured in the application deployment. 

CPU Usage The current CPU usage in percentage (%). 

JMX Port The JMX port that the engine listens on. 

Up Time The time duration that the instance has been running. 

Deployment Path The directory path that the application is deployed to. 

You can select the arrow at the right of the Instance Details to collapse the panel and provide more room for the charts. Select the arrow again to expand. 

The charts section of the Instance Details page features 3 tabs: 
Monitoring, Entity Monitoring, and Configurations. 

On each tab, you can select parameters from the left-hand list, to view the corresponding charts. 

## Monitoring 

This tab displays the engine-level performance charts. You can select following parameters from the left-hand list to view the corresponding charts. 

- Default : The default tab displays metrics for four charts: CPU , Memory , EventThroughput , and Advanced (which includes Locks and RTC Throughput). 
- Counts : In the counts tab, you can view the Pending Counts and the Total Counts . 
- Times : In the times tab, you can view the various time-related metrics, such as TotalDBQueueWaitTime , TotalTimeForSuccessfulTxns , AvgDBQueueWaitTime , and AvgTimeForSuccessfulTxns . 

Click the Refresh ( ) icon to refresh the graph. 

## Entity Monitoring 

This tab displays the per-entity charts. You can select following parameters from the left-hand list to view the corresponding charts. You can select entity URIs on any of the four available charts: RTC , L1 Cache , Operations Count , and Average Operations Time . This selection is then consistently applied to all four charts, enabling a unified view of entity behavior. 

When you select a set of entities on one chart, the system automatically filters and displays the data for the same entities on the other three charts. This eliminates the need to re-select entities for each chart individually. To ensure that you are aware of this feature, the page displays The Entity URI Selection done from filters of any graph will be applicable to all graphs , a reminder above the charts indicating that the entity URI selections apply universally. This helps you compare entity behavior efficiently across all performance metrics. 

- RTC : This graph displays metrics specific to an entity, such as Average Time in PreRTC, Average Time in InRTC, Average Time in PostRTC . 
- L1 Cache : This graph displays entity-specific metrics, such as L1 Hits, L1 Misses . 
- Operations Count : This graph displays entity-specific metrics, such as Get, Put, Remove count . 
- Average Operations Time : This graph displays entity-specific metrics, such as Average operation time for Get, Put, Remove . 

Each chart has its own controls at the upper-right corner. 

- The current time range is shown as text. For example, Last 10 mins , or the start and end of a custom range. 
- The Filter ( ) option opens the filter dialog for that chart. 
- The Refresh ( ) option reloads that chart. 

Where a chart has many series, the legend at the bottom displays in pages. If you want to move through the series, use the left or right arrow. 

## Filtering a Chart 

To filter a chart, perform the following steps: 

Procedure 
- Click Filter on any chart. 
- Click the time range from the Select Time Range option. 
Select Time Range has the following options to select: 

10 mins , 2 hours , 4 hours , 8 hours , 24 hours , or Custom Range . The default is 10 mins . 

- To add a Custom Range , select Custom Range to enter Start and End time. The Start and End field opens a calendar where you can pick a date and time. 

- Select the Entity URIs from the list. 
Some charts provide an additional selection alongside the time range. You can select values from both the lists. 

Chart Additional Selection 

RTC, L1 Cache, Operations Count, Average Operations Time Entity URIs 

EventThroughput Destination URIs 

All other charts 
None — time range only 

Note: 

- The Entity URI selection made from the filters of any graph within the Entity Monitoring tab is applicable to all graphs in that tab. However, the time filter applied to one graph is specific to that graph and does not apply across other graphs. 
- The Entity URIs dropdown list displays the entity URIs configured in the ApplicationMetrics section of the BE application CDD. 

- To apply the filter, click Apply . 

A chart can be empty for one of the following reasons: 

- RTC and L1 Cache apply only to inference engines. If the selected instance is a cache engine, these charts are empty. Check Instance Type in the Instance Details panel. 
- No data is recorded for the time range selected. For example, a shorter range, such as 10 mins , since recent data is most likely to be available. 

## Configurations 

This tab displays the configuration values of the deployed instance. You can view the Global Variables, System Properties, and Application Properties that are configured for a particular application. 
Each list has two columns: Name and Deployed Value . Both the columns can be sorted. Name can also be filtered. The lists are paged, with the same 10 / 25 / 50 / 100 page sizes used elsewhere. 

Click the Name tab to search the variables or the properties. You can sort the Name and the Deployed Value column of the properties and variables. 

Subtopics


## Metrics Configuration

You can configure the Control Plane metrics store through the CDD file. For more information see "Configuring Control Plane as a Metrics Store" in the Configuration Guide of TIBCO BusinessEvents® Enterprise Edition Documentation.
