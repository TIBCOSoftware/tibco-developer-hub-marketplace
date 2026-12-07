# Observability in TIBCO Control Plane (Part 1)

## Observability in TIBCO Control Plane

You can use the TIBCO Control Plane observability capability to debug and troubleshoot issues in your cloud infrastructure by using telemetry data such as logs, traces, and metrics. TIBCO Control Plane provides a centralized observability dashboard to monitor and troubleshoot your entire infrastructure. DevOps teams can use observability capability to identify and debug issues quickly in production environments. TIBCO Control Plane provides several dashboards in TIBCO Control Plane UI to give you centralized view of telemetry data. 

A few key benefits of Observability are as follows: 

- Better visibility : Observability makes your complex IT systems easier to monitor and troubleshoot by providing greater visibility into that system's functioning. 

- Increased developer productivity: Observability helps developers to identify and diagnose issues quickly that gives them more time to fix bugs. This results in increased speed of delivery. 

- Reduce operational costs: By using observability, you can understand system performance metrics such as CPU usage and optimize your systems for the future. 

In TIBCO Control Plane, on the Observability page, you can view the following information: 

- Get an overview of requests received by the application endpoint, successful and failed request count. 

- View metrics charts for application memory usage and application CPU utilization. 

- Monitor the health of applications and identify the issue occurred. 

- Analyze logs and traces for applications 

Subtopics


## Configuring Observability Resource

You can configure the observability resource at the global level or at the data plane level. Observability resource configured at a global level can be applied to all data planes. It is not applied by default. You must link the data planes to the global resource. Observability resource at the data plane level applies specifically to the chosen data plane. 

You can use either the global scope resource or the data plane scope resource for a data plane at any given time. Global scope allows multiple data planes to be linked to the same set of observability stack for collecting the telemetry data. This allows observability and monitoring of telemetry data across data planes in a single view. 

The following are some of the scenarios for using global scope observability resource: 

- Traces that span across data plane when an app in data plane A is invoking an app in data plane B. 

- Metrics that monitor the high CPU or memory usage of apps in all data planes. 

- Logs from multiple app instances in multiple data planes to be collated in a single view sorted by time. 

Before you begin 

- You must have configured the Logs server, Traces server, and Metrics server in your Kubernetes cluster. See System Requirements for supported tools. 
- To configure the Logs server, Traces server, and Metrics server in your Kubernetes cluster to collect data from data planes, see the following topics: 

- Preparing Metrics Server 
- Preparing Logs and Traces Servers 

- You must have installed Kubernetes Metrics Server. For more information, see Kubernetes Metrics Server on GitHub. 

- You must have following permissions: 

- To configure the Observability resource at the global level, you must have Owner or Team Admin permission. 
- To configure the Observability resource at the data plane level, you must have Data plane Manager permission. For more information, refer Permissions . 

### Configuring Observability Resource at the Global level 

Procedure 
- In the TIBCO Control Plane UI, click Data Planes . 
- Click Global configuration in the upper-right corner. 

- On the Observability page, click Create Global Resources . 

- Specify the configuration for Logs Server, Traces Server, and Metrics Server. For more information about the configuration fields, refer Observability Resource . 

You can create multiple Query Services and Exporters for each of the Logs Server, Metrics Server, and Traces Server and select one of each to associate with the Observability resource of Global and Data Plane level scopes. 

- Click Save . 

To access the list of Query Services and Exporters of each of Logs, Metrics and Traces at the global level scope, navigate to the sub tabs of under Observability menu. 

At the Global level, the Data Planes column indicates the list of associated data planes (if any) that are currently in use. 

Note: You cannot edit or delete the Query Services and Exporters if it is used by any Data Plane or the Global Observability Resource Configuration. You cannot delete the global configuration if the data plane is linked to it. 

### Configuring Observability Resource at the Data Plane level 

You can configure Observability Resource Configuration at individual data plane so it is not shared across multiple data planes like the Global Observability resource. 

Procedure 
- In TIBCO Control Plane UI, click Data Planes . 
- Click the data plane card for which you want to configure the Observability resource. 
- Click Data Plane Configuration and then navigate to the Observability page. 

- Perform one of the following tasks: 

- To use the global resource for the data plane, click Use Global resource . 
- To create a separate observability resource at the data plane level with the same global resource configuration, click Copy the Global Resource . 
- To create a new observability resource at the data plane level, click Create new Data Plane Resources . 

- Specify the configuration for Logs Server, Traces Server, and Metrics Server. For more information about the configuration fields, refer Observability Resource . You can select Query Service and Exporter for Logs, Metrics and Traces that are created at both the Global Observability resource and Data Plane level resource. When creating data plane level configuration, Query service or Exporter from global configuration is visible to use. 
- Click Save . 

To access the list of Query Services and Exporters of each of Logs, Metrics and Traces at the data plane level scope, navigate to the sub tabs of under Observability menu. 

The listings of the Query Services and Exporters under the sub tabs of Logs, Metrics and Traces servers display only those that are created for this data plane. You cannot view the Query Services and Exporters that are created in the Global Observability resource configuration. 

Note: You can edit Query Services and Exporters at the data plane level although they are in use by a data plane. You cannot delete a Query Services and Exporters at the data plane level if they are in use. When editing, changing query service or exporter type, such as change from Kafka to elastic search is not allowed. To change type, edit the data plane observability configuration and select the type you want to use. You can edit a custom header when editing a query service or exporter of a observability configuration. 

Result 
The Observability resource is added successfully. 

You can switch between Global resource and data plane level resource by clicking the Switch to Global resource button. When you switch from data plane level resource to global level resource, data plane level resources are unlinked and deleted in the Control Plane and updated with global level resources. 

What to do next 
After the Observability resource is added, click the Observability menu. The Observability page displays dashboards such as application instances, requests count, CPU utilization, and memory usage. 

Subtopics


## Preparing Metrics Server

Before you start using your Prometheus as the Metrics server configured for observability resource, you must update additional scrape configuration to collect metrics collected by the Open Telemetry collector running in the Kubernetes data plane. 
- job_name: tibco-platform-otel-collector
scrape_interval: 30s
kubernetes_sd_configs:
- role: pod
relabel_configs:
- action: keep
regex: "true"
source_labels:
- __meta_kubernetes_pod_label_prometheus_io_scrape
- action: keep
regex: "infra"
source_labels:
- __meta_kubernetes_pod_label_platform_tibco_com_workload_type
- action: keepequal
source_labels: 
- __meta_kubernetes_pod_container_port_number
target_label: __meta_kubernetes_pod_label_prometheus_io_port
- action: replace
regex: ([^:]+)(?::\d+)?;(\d+)
replacement: $1:$2
source_labels:
- __address__
- __meta_kubernetes_pod_label_prometheus_io_port
target_label: __address__
- action: replace
source_labels: 
- __meta_kubernetes_pod_label_prometheus_io_path
target_label: __metrics_path__
regex: (.+)
replacement: /$1
