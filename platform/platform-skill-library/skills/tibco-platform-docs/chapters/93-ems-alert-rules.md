# EMS: Alert Rules

## Alert Rules

Alerts can be created for an Enterprise Message Service server on a data plane. 

## Alert Rule: Pending Messages 

Triggers alerts when the number of pending messages, or pending message bytes, exceeds the given threshold. 

### Rule Settings 

## Target 

Possible values are Server total , Queue , and Topic . Determines which metrics to test for the alert. 

## Name 

Only appears when Target is Queue or Topic . Indicates the specific queue or topic to which the alert applies. You can use EMS wildcards to specify a set of topics or queues. 

## Backlog 

Possible values are Count (messages) and Size (bytes) . Determines which metrics to test. 

## Threshold 

When the number of messages or number of bytes exceeds this value, the alert is triggered. 

## Duration 

Determines how long the condition must be met before the alert is triggered. 

## Alert Rule: Failover 

Triggers alerts when the server changes state from standby to active. 

### Rule Settings 

There are no configurable settings for this rule. 

## Alert Rule: System Usage 

Triggers alerts when the specified system resource usage exceeds the given threshold. 

### Rule Settings 

## Resource Type 

Possible values are CPU Usage , Memory Usage , and Disk Usage . Determines which metrics to use for the alert. 

## Threshold 

Percentage of total used. When the usage exceeds this value, the alert is triggered. 

## Duration 

Determines how long the condition must be met before the alert is triggered. 

## Alert Rule: License Expiration 

Alerts when the lease or license expiration is within 7 or 90 days. This alert can trigger for all servers running in a fault-tolerant environment. 

### Rule Settings 

## Days until expiration 

Possible values are 7 days and 90 days . The 7 days value checks both the lease and license expiration. The 90 days value checks only the license expiration. 

## Alert Rule: Server Metrics 

Alerts when the selected metric is outside the specified range. 

### Rule Settings 

## Server Metric 

Possible values are Total Connection Count and Message Memory Size . 

## Lower Bound 

(Optional) If specified, the alert is triggered if the metric is less than this value. 

## Threshold 

The alert is triggered if the metric is greater than this value. 

## Duration 

Determines how long the condition must be met before the alert triggers.
