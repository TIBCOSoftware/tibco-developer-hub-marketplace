# Monitoring (Part 1)

## Monitoring

TIBCO Control Plane uses the Monitor Agent to monitor data planes, capabilities, applications, and infrastructure components. Monitor Agent is an infrastructure component, which gets deployed in your Kubernetes cluster when you register a data plane. Monitor Agent uses the Kubernetes API to communicate with the Kubernetes API server in the cluster and sends the health status to TIBCO Control Plane . 

For Control Tower data planes, TIBCO Control Plane monitors the connection status of Hawk domains and tunnel connectivity. TIBCO Control Plane also monitors the connection status of agents and the infrastructure components deployed after Control Tower data plane registration. TIBCO Control Plane uses agent and Hawk to monitor bare-metal TIBCO products. 

## Viewing Data Plane Status 

The data planes Running card on the Home page provides the following information: 

- Number of data planes running successfully. 

- Number of data planes running with warnings. 

- Number of data planes reporting critical errors. 

This includes both Kubernetes data planes and Control Tower data planes. 

To view detailed status, click View status in detail . 

The Monitoring details page displays the runtime status of all the data planes and capabilities provisioned on the data plane. The data plane status is a rollup of health status of all the capabilities and infrastructure components deployed on the data plane. The Capability status is the rollup of health status of capability services. 

For example, if the bwprovisioner service for the BW6 (Containers) capability is in error state, the BW6 (Containers) capability displays the error status and therefore the data plane displays the status as error. Health monitoring for capabilities only takes into account the mandatory components required for the capabilities to function successfully. 

For Control Tower data plane, connectivity status of TIBCO Hawk domains, agents, tunnel connection status, and infrastructure component status are displayed. 

The following table displays the possible health statuses for Kubernetes data planes: 

Status Meaning 

Success 
Data Plane status is success if all of its capabilities are in Success status, and all of its infrastructure components are in running state, and the tunnel for the data plane is in connected status. 

Warning 

- If capability services or infrastructure components have few running replicas but not the desired number of replicas, the data plane status is warning. 

- If the tunnel is not connected and running, initially status is Warning. After five minutes, if tunnel is still not connected, status changes to Error. 

Error 

- The data plane indicates error status if an “essential” service of a capability or an infrastructure component has zero running replicas. 

You can hover over data plane status to know more about the issue occurred. 

Click the data plane card to view detailed status about capability or domain. 

## Capability Service Priority Labels 

A label is displayed next to a capability service such as Essential, Helper, or Optional. This label displays priority of capability service in the monitoring status of capability and infrastructure component. Refer the following table for more information: 

Label Description 

Essential 

- Essential services are required by their capability instances or infrastructure components. 

- When an Essential service status is red, its capability instance or infrastructure component status changes to Error. 

- When an Essential service is amber, assuming no other Essential service in that capability instance or infrastructure component is red, the capability instance or infrastructure component status is Warning. 

Optional or Helper 

- Optional and Helper services are relevant to their capability instances or infrastructure components, but they are not required. 

- When a Helper or Optional service is red, assuming no Essential service in that capability instance or infrastructure component is red, the capability instance or infrastructure component status is Warning. 

- When a Helper service is not running at all, the Helper service status changes to red. 

- When an Optional service is not running at all, it is not mentioned on the monitoring details page. 

## View Control Tower Data Plane Status 

Monitoring Details page for Control Tower data plane. 

The following table displays the possible health statuses for Control Tower data planes: 

Status Meaning 

Success 
For Control Tower data plane, if all of the following are connected and running then data plane displays status as Success: 

- tunnel 

- Hawk domains 

- Agents 

- Messaging servers 

- Infrastructure Components 

Warning 
Control Tower data plane indicates Warning status in the following scenarios: 

- If the tunnel is not connected and running, the data plane
status will initially be set to Warning, but if the condition
persists for more than 5 minutes, the data plane status will
change to Error. 

- If the tunnel is up and running, and all Infrastructure
components are up and running, and at least one Domain or Agent
or Messaging server is Connected or Running but also at least
one Domain or Agent or Messaging server is not Connected or
Running, the data plane status will be shown as Warning. 

- If the tunnel is up and running, and all Domains and Agents and
Messaging servers are Connected or Running, but some
Infrastructure component is in Warning while the others are in
Success, the data plane's status will be shown as Warning. 

Error 

Control Tower data plane indicates Error status in the following scenarios: 

- Its tunnel has been disconnected for more than the past 5
minutes. 

- All of its Domain, Agents and Monitoring servers are
Disconnected or in Error. 

- At least one of its Infrastructure components is in Error. 

## Viewing Tunnel Status 

TIBCO Control Plane communicates to the data plane using tunnel. The tunnel is an infrastructure component, which gets deployed in your Kubernetes cluster. You can view the tunnel status on a data plane card on the Monitoring Status page. If the tunnel status is error, there might be an issue with connectivity between the data plane and TIBCO Control Plane . 

Subtopics


## Viewing Application Status

You can view the health status of applications and number of instances from the data plane details page. The Status column in the Applications list displays the runtime status of applications deployed on the data plane. The Instances column displays the number of instances of an application. 

The following table displays the possible application health statuses: 

Status Description 

Running The application is running. 

Scaling If you scale the application, the status becomes Scaling until the application reaches to the desired number of replicas. 

Warning The application is partially scaled up. At least one replica is running, but the number of running replicas is less than desired number of replicas. 

Failure If there is no running replica of the application, the status becomes failure. 

Unknown 
Application is in Unknown status in one of the following scenarios: 

- If there is a connectivity problem between TIBCO Control Plane and Monitor Agent. 
- If the Monitor agent cannot make a connection with an application. 

- The Monitor Agent does not recognize the application as been deployed to the data plane. 

Stopped Application is stopped. 

## Viewing Application Status for Control Tower Applications 

For more information about bare-metal application health statuses, see Control Tower Data Plane: Products .


## Viewing Infrastructure Components Status

Infrastructure components are TIBCO components, which are required for connectivity between data plane and TIBCO Control Plane . Infrastructure components are also required to manage and monitor data plane by using TIBCO Control Plane . When you register a data plane, Infrastructure components get deployed in your Kubernetes cluster. 

Procedure 
- In TIBCO Control Plane Home page, on the Data Planes Running card, click View status in detail . 
- Click the data plane card. 
- Click the Infrastructure components tab. 

Note: Do not remove the infrastructure components from your cluster. Infrastructure Components must be in running state to monitor and manage data plane by using TIBCO Control Plane . 

The following table displays the possible health status values for infrastructure components: 

Status Description 

Success Infrastructure component is in running state with desired number of replicas. 

Error If none of the Infrastructure component replica is in running state, the status is error.


## Alerts and Notifications

The alerts and notifications in TIBCO Control Plane improve user visibility into system events, failures, and performance thresholds, enhancing overall operational awareness and reducing response time to critical issues. 

## Key Benefits 

- Improved monitoring : Improve your application monitoring by configuring alerts that help get to the root cause of the problem being reported. 

- Reduced operational overhead : By configuring alerts, you can get notified when an issue happens. This helps with faster and more focused troubleshooting. Instead of days and hours, issues can be identified in minutes. 

Users have a centralized way to configure alerts and related notifications in TIBCO Control Plane. This helps with better visibility and management. 

## Terminology 

- Alert rule : Alert rule is the predefined test condition or logic. 

- Time range : The time range is the amount of historical data used to evaluate the alert rule. 

- Alert : When an alert rule condition computed over the time range is met, an alert is triggered. 

- Alert Receiver : Alert receiver is the configuration for a particular type of notification channel. It is a pre-requisite for configuring an alert notification. 

- Notification channel : Notification channel is the way in which the user is notified. For example: email. 

## Using Alerts in TIBCO Control Plane 

Note: In this release, configuring alerts on TIBCO BusinessWorks 6 (Containers), TIBCO BusinessWorks 5 (Containers), and TIBCO Flogo apps is supported. Currently, alerts are only supported for Kubernetes data planes. 

You can use the Control Plane UI to configure alerts. Some key points to remember: 

- When creating alerts, ensure that they are monitoring unique conditions. Creating duplicate alerts to monitor the same metric may impact system performance. 

- Alerts are at capability level in a data plane. By default, an alert will be applied on all the applications of the specified capability in a particular Data Plane. 

- You must have Data Plane manager permission to configure an alert at data plane level. 

- You must have capability provisioned in the particular data plane. 

- If no applications are deployed in the particular data plane, then the alert will be applied on all the applications which will be deployed in that particular capability in the data plane. 

- You need to create at least one alert receiver to configure an alert. If not created then the system prompts you to create one before proceeding. 

Subtopics


## Configuring Alerts

This section talks about configuring alerts using TIBCO Control Plane . Follow the steps below to configure your first alert in TIBCO Control Plane. 

Procedure 
- In TIBCO Control Plane UI, navigate to Data Planes > Global Configuration > Alert Receiver Configuration . Add an alert receiver. 

- Click the Alerts menu from TIBCO Control Plane left navigation. 

- Click Alerts Configuration . 

- If no alerts are configured, then click Configure Alert . You can also copy an existing alert to create your own alert. 

- Specify the required information as displayed in the following screen: 

Field Description 

Name Name of the alert 

Description Provide some description of the alert 

Severity Select severity for an alert 

Data Plane Data plane for which the alert is applicable 

Capability Capability for which alert is applicable 

Applications 
By default, alert is applied on all the applications of that particular capability provisioned in the data plane. 

If no applications are deployed in the particular data plane, then the alert will be applied on all the applications which will be deployed in that particular capability in the data plane. 

Time Range 
Enter the time range for your alert. The minimum value can be 5 minutes. 

The time range is the amount of historical data used to evaluate the alert rule. 

Alert Rule 
Create your unique Alert Rule. Select the following fields: 

- Category : Select the application metric you want to monitor. 

- CPU (Request/Limit) utilization percentage (Alert generated per instance). 

- Memory (Request/Limit) utilization percentage (Alert generated per instance). 

- Fault Percentage (Alert generated per application). For example: Total request failure percentage of any application processed within the last 5 minutes has exceeded the percentage threshold. 

- Operator and Value : Select the comparison operator with threshold value. 

- Time : Specify the time for which condition specified in a rule must persist before the alert is triggered. 

- On the Configure Notification tab, configure the notification details. 

Supported Receiver Types: 

- Email 

- Webhook: For integration with external monitoring tools, incident management systems, or custom scripts. For more information about webhook receiver, Configuring Webhook Notification Receiver . 

- Click Next . 

- Verify all configurations on the Preview page and click Configure . An alert is created and you can see it in the alerts table. 

## Sample Email Notification 

You can configure email notifications for alerts in TIBCO Control Plane . 

The configured users receive an email notification as displayed below:


## Configuring Webhook Notification Receiver

Configure webhook receivers to send alert notifications to third-party systems. Webhooks use a standardized JSON payload structure. 

## Configuration Fields 

Field Description 

Name Enter a descriptive name for the webhook receiver. 

URL Provide the endpoint URL where the system sends alert notifications. The URL supports both http and https protocols. 

Custom Headers Add optional key-value pairs. Use these for authentication or custom integration, for example, Authorization or X-API-Key. 

Max Alerts Specify the maximum number of alerts to include in a single webhook request. Set this value to 0 to include all alerts. 

Timeout Enter the timeout in seconds for the webhook request. The default value is 30 seconds. 

## Webhook Payload Reference 

Common Fields : Every payload includes version , subscriptionId , region , alertCount , truncated (boolean), and an array of alerts. 

Alert Object Fields : Each alert in the array contains: 

- status (for example: firing), severity , alertName , alertDescription , and timestamp . 

- labels and annotations: Metadata and key-value pairs associated with the alert. 

- eventType , alertRule , value , affectedDP (Dataplane ID), and alertMessage . 

- cpSubscriptionURL : Link to the TIBCO Control Plane subscription. 

## Sample Webhook Payload JSON 
{
"version": "1.0",
"subscriptionId": "d6febsjgd6fc73ejkof0",
"region": "us-west-2",
"alertCount": 1,
"truncated": false,
"alerts": [
{
"status": "firing",
"labels": {
"app_id": "d6ij4c66evrc73bc0e2g",
"app_name": "group-alldatatypes-application",
"app_namespace": "test",
"app_type": "bwce",
"app_version": "1.0",
"k8s_pod_name": "group-alldatatypes-application-d9679b7bf-r5pph",
"k8s_pod_start_time": "2026-03-02 06:46:18 +0000 UTC",
"workload_type": "user-app",
"x_tibco_rule_id": "d6ipgmgpp6ms73fk4r30"
},
"severity": "Critical",
"alertName": "test alert",
"alertDescription": "description of the alert",
"timestamp": "2026-03-02T14:03:23Z",
"eventType": "CpuLimit",
"alertRule": "CpuLimit < 100% (1m)",
"value": "0.42604337999999997",
"affectedDP": "d6iql642140c73f4jcu0",
"alertMessage": "test webhook",
"cpSubscriptionURL": "https://neworg.cp1-my.localhost.dataplanes.pro"
}
]
}
