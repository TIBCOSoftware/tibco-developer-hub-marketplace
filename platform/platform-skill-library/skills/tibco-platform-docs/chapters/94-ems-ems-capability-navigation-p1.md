# EMS: EMS Capability Navigation (Part 1)

## EMS Capability Navigation

After provisioning the EMS capability, click the card and navigate through the following tabs: 

Tab Description 

Dashboard System overview of the EMS server. 

Queues Overview where you can view pending messages and most active queues. 

Topics Overview where you can view the pending messages and the most active topics. 

Consumers Provides an overview of the number of consumers and the slowest consumers. 

Durables Provides an overview of the total number of durables over time, and the durable with the highest pending messages right now. 

Connections Provides the overview of the current number of connections and a chart displaying those connections over time. 

Producers Provides an overview of the number of producers over time and the producers with the highest message rates right now. 

Stores Provides an overview of persisted messages and disk usage. 

Routes An overview of the routes that this server is configured to participate in. 

Factories This is a list of the configured factories. 

Bridges This is a list of configured bridges by source to that sources targets. You can view, search, create, and delete bridges. 

Transports Provides viewing and searching of configured transports. 

Permissions Provides viewing, searching, and configuration of all Users, Groups, and ACL Permissions (Access Control List). 

Server Displays information on how you provisioned the capability and client URLs you use to connect the applications to EMS. 

Logs 
Provides viewing, filtering, and searching of EMS logs. 

You can also navigate to these tabs by using the Observability tab. For more information, see Viewing Observability Dashboard . 

Subtopics


## Dashboard

This is a homepage where you can view a system overview of the EMS server. 

Overview 

You can view the number of connections to your capability, duration for which the pod was running, number of topics, queues, and messages (pending, inbound, and outbound) on the dashboard. You can change the duration of the charts between 1h and 24h, which changes the time span of historical data for all pages. This switch is available on every page that has a historical component. 

Note: The connection total includes admin and client connections. 

Note: The tibemsd server property statistics must be enabled for some of the rate-based statistics to be available. If not enabled, those statistics report 0. For more information, see the statistics section in the TIBCO Enterprise Message Service User Guide . 

To create a new alert, perform the following steps: 

- Click the New Server Alert button on the header of the page to open the create alert form with this Data Plane and server preselected. 

- Fill the form and enter a unique name to create a new alert for this server. 

Interactive Charts 

It displays the historical data, such as Active Server CPU, Active Server Memory, Disk Rates, Messages per Second, Pending Messages, and Message Memory. 

Chart Actions 

Some charts on the dashboard have a three-dot menu that allows creating a new alert based on the series shown in the chart. To create a new alert, perform the following steps: 

- Click the three-dots menu on the upper-right corner of the chart. 

- Select New alert to open the create alert form with prefilled fields. 

Destinations Highlights 

At the bottom, you have Destination Highlights, which displays the high pending messages and the most active queues and topics.


## Queues

The queue is the main messaging component. The Queues tab provides the overview of the pending messages and the most active queues. You can create, edit, purge, and delete queues. 

On the Queues tab, you can perform the following tasks: 

- Creating Queues 

- Creating a New Alert, Editing, Purging, Promoting, and Deleting Queues 

- Sorting Queues by Columns 

- Searching for Queues 

- Viewing Queues Details 

###### Creating Queues 

- Click the new queue button . 

- On the Create a new queue page, enter the details for Name and Properties fields. 

- Click Create . 

###### Creating a New Alert, Editing, Purging, Promoting, and Deleting Queues 

- Click the three-dots menu next to a queue to perform a task. 

- Select New alert , Edit , Purge , Promote , or Delete as per your requirements. 

- If you choose New alert , it opens a form for a new pending message backlog alert for the chosen queue. 

- Complete the form to set up the new alert. 

Note: 

- Dynamically created queues cannot be edited. 
- Purging or deleting a queue permanently deletes pending messages for that queue. 
- Some system queues cannot be purged or deleted. 
- Wildcard queues cannot be purged. 
- Temporary queues cannot be promoted to static. 

##### Sorting Queues by Columns 

You can sort queues by clicking the arrows on a column heading. 

These columns are described in the following table: 

Column Description 

Pending Messages The total number of messages waiting to be delivered to consumers. 

Pending Size The total byte size of all pending messages. 

Consumers The number of consumers on a queue. 

Inbound Msgs/s The number of inbound messages per second in the most recent rate interval. 

Outbound Msgs/s The number of outbound messages per second in the most recent rate interval. 

Store The name of the store the queue uses to persist messages. 

The default sort is by highest pending messages, so the queues with the most messages appear at the top of the list. 

##### Searching for Queues 

You can use the Queue name or pattern field to search queues. 

You can either search a specific queue or perform a wildcard search. Use Advanced Search to understand the wildcard search rules. 
For more information about these searches and how to combine them to narrow the results, see the Wildcards * and > topic in the TIBCO Enterprise Message Service™ User Guide . 

##### Viewing Queues Details 

The list of queues are displayed on the Queues tab. 

Use the dropdown icon to expand and view configuration details of the queue. 

###### Viewing Queue Metrics 

- By clicking the queue name, you can go to the QUEUE METRICS page that displays details specific to the queue you have selected rather than the whole system. 

- The QUEUE METRICS page displays charts for Message Rate , Pending Messages , and Pending Bytes in that specific queue. By clicking the three-dots menu on the Pending Messages or Pending Bytes chart, you can open the create new alert form with the queue and backlog type prefilled. 

- Under Pending Message Browser section, click Start Browsing to view pending messages in the queue. Additionally, you can enter details in the Message Selector field to narrow your search. These are specific EMS features. For more information see, TIBCO Enterprise Message Service™ documentation. 

###### Deleting a Message 

- Click Start Browsing in the Pending Message Browser section. 

- Find the message that you want to delete 

- To perform a task, click the three-dots menu next to a message. 

- Select Delete . 

Note: A message can only be deleted if it has a JMSMessageID header and the server is configured to track messages by ID.


## Topics

The Topics tab provides the overview of the pending messages and the most active topics. 

You can create, edit, purge, and delete topics. 

On the Topics tab, you can perform the following tasks: 

- Creating Topics 

- Creating a New Alert, Editing, Purging, Promoting, and Deleting Topics 

- Sorting Topics by Columns 

- Searching for Topics 

- Viewing Topics Details 

###### Creating Topics 

- Click the new topic button . 

- On the Create a new topic page, enter the details for Name and Properties fields. 

- Click Create . 

###### Creating a New Alert, Editing, Purging, Promoting, and Deleting Topics 

- Click the three-dots menu next to a topic to perform a task. 

- Select New alert , Edit , Purge , Promote , or Delete as per your requirements. 

- If you choose New alert , it opens a form for a new pending message backlog alert for the chosen topic. 

- Complete the form to set up the new alert. 

Note: 

- Dynamically created topics cannot be edited. 
- Purging or deleting a topic permanently deletes pending messages for that topic. 
- Wildcard topics cannot be purged. 
- Temporary topics cannot be promoted to static. 

##### Sorting Topics by Columns 

You can sort topics by clicking the arrows on a column heading. 

These columns are described in the following table: 

Column Description 

Pending Messages The total number of messages waiting to be delivered to consumers. 

Pending Size The total byte size of all pending messages. 

Subscriptions The total number of subscriptions to this topic. 

Inbound Msgs/s The number of inbound messages per second in the most recent rate interval. 

Outbound Msgs/s The number of outbound messages per second in the most recent rate interval. 

Store The name of the store the topic uses to persist messages. 

The default sort is by highest pending messages, so the topics with the most messages appear at the top of the list. 

##### Searching for Topics 

You can use the Topic name or pattern field to search topics. 

You can either search a specific topic or perform a wildcard search. Use Advanced Search to understand the wildcard search rules. 
For more information about these searches and how to combine them to narrow the results, see the Wildcards * and > topic in the TIBCO Enterprise Message Service™ User Guide . 

##### Viewing Topics Details 

The list of topics are displayed on the Topics tab. 

Use the dropdown icon to expand and view configuration details of the topic. 

###### Viewing Topic Metrics 

- By clicking the topic name, you can go to the Topic metrics page that displays details specific to the topic you have selected rather than the whole system. 

- The Topic metrics page displays charts for Messages per Second , Pending Messages , and Pending Size in that specific topic. By clicking the three-dots menu on the Pending Messages or Pending Size chart and selecting New alert , you can open the create new alert form with the topic and backlog type prefilled.


## Consumers

Provides an overview of the number of consumers and the slowest consumers. 

Slow consumers : For the top few destinations with the highest number of pending messages, it shows the slowest consumer by byte rate. If there are no consumers at all, that is noted. 

You can click View in table to filter the page to all existing consumers of the destination. 

On the Consumers tab, you can perform the following tasks: 

- Sorting Consumers by Columns 

- Searching for Consumers 

##### Sorting Consumers by Columns 

You can sort consumers by clicking the arrows on a column heading. 

These columns are described in the following table: 

Column Description 

ID Unique ID of the consumer. 

Destination The queue or topic from which this consumer is receiving messages. 

Pending Msgs The total number of messages waiting to be delivered to consumers. 

Pending Size The total byte size of all pending messages. 

Selector Message selector for filtering messages sent to the consumer, if provided. 

Msgs/s Number of messages per second sent to this consumer over the last rate interval. 

Bytes/s Bytes rate per second of messages sent to this consumer over the last rate interval. 

##### Searching for Consumers 

You can use the Destination name or pattern field to search consumers. 

Note: 

- Use a pattern (same pattern rules as topics or queues page). 

- Select Topics or Queues to search by pattern; you cannot search both. 

- View all Topics or Queues by choosing it in the dropdown and leaving the name and pattern empty.


## Durables

The Durables tab provides an overview of the total number of durables over time and the durables with the highest pending messages. Use this page to tab messages from durables. Durables only apply to topics. 

On the Durables tab, you can perform the following tasks: 

- Creating Durables 

- Purging, Promoting, and Deleting Durables 

- Sorting Durables by Columns 

- Searching for Durables 

- Table Actions 

##### Creating Durables 

- Click the New Durable button. 

- On the Create a New Durable Subscription page, enter the details for Topic Name and Durable Name, and any additional fields as needed. 

- Click Create . 

Note: When creating a Routed durable, you must set the Route name to an existing route. No other fields can be set when creating a routed durable. 

##### Purging, Promoting, and Deleting Durables 

- Click the three-dots menu next to a durable to perform a task. 

- Select Promote , Purge , or Delete as per your requirements. 

##### Sorting Durables by Columns 

You can sort durables by clicking the arrows on a column heading. 

These columns are described in the following table: 

Column Description 

Name Unique name for the durable. 

Topic The name of the topic for which this durable is saving messages. 

Active Active when the durable has a connected consumer. 

Selector The message selector for filtering messages, if provided. 

Pending Msgs The total number of messages waiting to be delivered to consumers. 

Pending Size The total byte size of all pending messages. 

Consumer ID Unique ID of the active consumer. 

##### Searching for Durables 

You can use the Topic name or pattern field to search durables. One topic can have many durables. You can either search for durables of a specific topic or perform a wildcard search. 

##### Table Actions 

Purge durable: Permanently delete all pending messages of the selected durable.


## Connections

The Connections tab provides an overview of the current number of connections and a chart displaying those connections over time. 

Note: The total number of connections in the chart is the sum of client and admin connections. 

On the Connections tab, you can perform the following tasks: 

- Sorting Connections by Columns 

- Searching for Connections 

- Creating a New Alert 

##### Sorting Connections by Columns 

You can sort connections by clicking the arrows on a column heading. 

These columns are described in the following table: 

Column Description 

ID The connection's unique ID. 

Host Connection's host name or IP address. 

Client ID Client ID of the connection. 

Consumers Number of consumers on this connection. 

Producers Number of producers on this connection. 

Sessions Number of sessions on this connection. 

Flags 
S (Secure) - The connection uses TLS. 

A (Admin) - The connection is administrative. 

F (Fault-tolerant) - A system connection to the fault-tolerant server. 

X (XA) - Indicates whether the connection is X or Open XA compliant. 

##### Searching for Connections 

You can use the Connection hostname field to search connections. Input the full hostname and press Enter to see connections from only that host. 

##### Creating a New Alert 

- Click the three-dots menu at the upper-right corner of the Connections over Time chart. 

- Select the New alert option to open the form for a new total connections alert for this server. 

- Complete the form to set up the new alert.
