# Monitoring (Part 2)

## Alerts Audit Trail

On the Alerts page, The Alerts Audit Trail is a dedicated page within the user interface. It records every significant alert-related event. This trail serves as a historical record of system health and rule performance. 

## Key Features 

- Automated Logging: The system automatically generates an audit event when an alert rule transitions to a Firing state. 

- Capability Coverage: Logging is consistent across all supported capabilities. This includes, for example, TIBCO BusinessWorks Container Edition and TIBCO Flogo, and their respective rule categories. 

- Real-time Updates: The audit trail supports both manual and auto-refresh functionality. This ensures that new logs display immediately without requiring a page reload. 

- Payload Transparency: Each log entry captures the essential metadata of the event. This includes: 

- Webhook Request: You can view the actual payload sent to the notification receiver. 
- Rule Parameters: This shows the specific thresholds and conditions that triggered the alert. 
- Source Details: You see unique identifiers and system details of the affected data plane or capability. 

## Filtering and Usability 

The Alert Viewer includes advanced tools for organizing and searching through historical logs. You can manage large volumes of data efficiently. 

Search and Filter 

You can refine the Audit Trail view using key attributes: 

- Date Range: Specify time windows to investigate past incidents. 

- Severity: Filter by Critical, Warning, or Info levels. 

- Capability: Isolate events coming from specific TIBCO products or engines. 

Saved Views 

You can save specific filter configurations for efficient monitoring. These Saved Views can be reloaded in future sessions. This allows operators to quickly jump to high-priority segments, for example, "Critical Flogo Alerts in Production".
