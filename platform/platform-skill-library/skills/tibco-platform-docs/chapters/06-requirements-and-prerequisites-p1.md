# Requirements and Prerequisites (Part 1)

## Requirements and Prerequisites

Subtopics


## System Requirements

The minimum system requirements to run TIBCO Control Plane and data plane are listed here. 

## Kubernetes Compatibility 

TIBCO Control Plane supports Cloud Native Computing Foundation (CNCF) certified Kubernetes platforms and is certified on Kubernetes version 1.35. 

## Database Requirements 

Self-hosted TIBCO Control Plane supports the following database: 

- PostgreSQL 16 

Note: You must enable the extension uuid-ossp in PostgreSQL before installing TIBCO Control Plane . For example, to enable the extension for Azure Kubernetes Service, see Azure documentation . 

If manageDbSchema in Helm chart values is set to false, the chart does not manage database schemas. You must use the script provided in GitHub repository to create, upgrade, and delete databases externally. For more information, see PostgreSQL Database Management Script . 

## Helm Requirements 

You must have Helm version 3.17.0 or later installed. 

## Browser Requirements 

For TIBCO Control Plane , current versions of the following browsers are supported: 

- Google Chrome 

- Mozilla Firefox 

## Ingress Controller Compatibility 

For TIBCO Control Plane , the following ingress controllers are supported: 

Ingress Controller Highest Version certified 

Traefik 
3.3.4 

OpenShift Container Platform router 
ocp-v4.0 

For Data plane and capabilities, the following ingress controllers are supported: 

Ingress Controller Highest Version certified 

Traefik 
3.3.4 

Kong 

(Kong ingress controller is supported for BusinessWorks Container Edition and TIBCO Flogo app endpoints only) 
2.33.3 

OpenShift Container Platform router (For OpenShift data plane) 

Note: Only OpenShift default ingress controller is supported. 
ocp-v4.0 

HAProxy 1.47.3 

## Gateway API Controller Compatibility 

For TIBCO Control Plane , the following Gateway API Controllers are supported: 

Gateway API Controller Highest Version certified 

NGINX Gateway Fabric 
2.3.0 

Istio 
1.28.2 

Traefik traefik-39.0.7 

Netscaler netscaler-cpx-with-gateway-controller-2.0.0 

For data plane the following Gateway API Controllers are supported: 

Gateway API Controller Highest Version certified 

NGINX Gateway Fabric 
2.3.0 

Istio 
1.28.2 

GKE Gateway Controller Gateway API v1 (GA) – managed by GKE 1.33.x 

Traefik traefik-39.0.7 

NetScaler netscaler-cpx-with-gateway-controller-2.0.0 

Other Gateway API Controller If Gateway API Controller you want to use is not listed above, you can use the Other Gateway API Controller option. 

## Observability Requirements 

- You must have configured the Logs server, Traces server, and Metrics server in your Kubernetes cluster. TIBCO Control Plane is tested with the following third-party tools: 

- Logs server : Elasticsearch 8.15.2, OpenSearch 2.14.0 

- Traces server : Elasticsearch 8.15.2, OpenSearch 2.14.0 

- Metrics server : Prometheus 2.45, Prometheus Helm chart version 48.3.4. 

Alternatively, you can also use Prometheus hosted by default with TIBCO Control Plane to store app metrics and local store on data plane to store app traces. 

## System Requirements for Control Tower Data Plane 

Note: TIBCO Control Tower supports Cloud Native Computing Foundation (CNCF) certified Kubernetes platforms. 

- Host operating system: Linux 

- Minimum hardware requirements: 

- CPU: 4-core Processor 

- Memory: 8 GB RAM 

- Storage: 20 GB disk space 

- CPU architecture: x86_64 

- Ingress Controller 

- Supported Ingress Controllers: 

Ingress Controller Highest Version certified 

Traefik 
3.3.4 

OpenShift Container Platform router 

(For Control Tower data plane on OpenShift) 

Note: Only OpenShift default ingress controller is supported. 
ocp-v4.0 

HAProxy 1.47.3 

- Gateway API Controller 

Gateway API Controller Highest Version certified 

NGINX Gateway Fabric 
2.3.0 

Istio 
1.28.2 

GKE Gateway Controller Gateway API v1 (GA) – managed by GKE 1.33.x 

Traefik traefik-39.0.7 

NetScaler netscaler-cpx-with-gateway-controller-2.0.0 

Other Gateway API Controller If Gateway API Controller you want to use is not listed above, you can use the Other Gateway API Controller option. 

- Host Storage Class 

- Persistence for Hawk Console 

- Observability backend resources for collecting OpenTelemetry data for TIBCO BusinessWorks applications 

- Metrics collection: Prometheus 

- Traces collection: ElasticSearch 

The following section lists the minimum software requirements for machines on which the following products are going to be deployed: 

## TIBCO ActiveMatrix BusinessWorks™ 5 and TIBCO ActiveMatrix® Adapters 

TIBCO Control Plane Release Number Minimum Software Requirements 

1.22.0 

- TIBCO Runtime Agent 5.13.0 HF5 

- TIBCO ActiveMatrix BusinessWorks 5.16.1 HF5 

- TIBCO ActiveMatrix Adapter for Files for Unix/Win 7.1.1 HF1 

- TIBCO ActiveMatrix Adapter for SAP 7.3.1 HF2 

- TIBCO ActiveMatrix Adapter for Database 7.3.2 

- TIBCO ActiveMatrix Adapter for LDAP 6.1.2 

## TIBCO ActiveMatrix BusinessWorks™ 6 

For platform integration, the machines must have TIBCO ActiveMatrix BusinessWorks 6.8.x and above requirements. 

## TIBCO Enterprise Message Service™ 

TIBCO Control Plane Release Number Minimum Software Requirements 

1.22.0 

- TIBCO Enterprise Message Service™ 10.4.x and later 

## TIBCO BusinessEvents Enterprise Edition 

TIBCO Control Plane Release Number Minimum Software Requirements 

1.22.0 

- TIBCO BusinessEvents 6.3.2 

- TIBCO® Operational Intelligence Hawk® RedTail 7.2.2. 

- TIBCO Enterprise Message Service™ 10.3 (if EMS is used as transport). 

- TIBCO Rendezvous® 8.7.0 (if RV transport is used for BE microagent). 

- TIBCO Runtime Agent™ 5.12.4 Hotfix 2. 

- TIBCO Administrator™ - Enterprise Edition 5.12.4.


## Preparing a Kubernetes Cluster for TIBCO Control Plane Deployment

You can deploy TIBCO Control Plane in Kubernetes cluster which meets following requirements. 

- Namespace 

- Service Account 

- Network Policies 

## Namespace 

You must create a namespace where TIBCO Control Plane and its components will be deployed. Specify the namespace when installing TIBCO Control Plane Helm charts. The namespace used must have the label platform.tibco.com/controlplane-instance-id with value controlPlaneInstanceId . 

## Service Account 

You can use an existing service account when deploying TIBCO Control Plane or a service account is created when you install Helm charts. When deploying TIBCO Control Plane , the Kubernetes Service account used must be bound to the appropriate Kubernetes role with required permissions. 

When you install the helm charts, RBACs with necessary permissions are created with this service account. For more information about Kubernetes service accounts and role-based access control (RBAC), see Kubernetes documentation . 

## Network Policies 

To secure communication between pods, TIBCO Control Plane uses Kubernetes network policies. In TIBCO Control Plane , creation of network policies is disabled by default. Optionally, to enable the creation of default network policies, see TIBCO Control Plane Network Policies . 

## TIBCO Control Plane Kubernetes Compatibility 

TIBCO Control Plane supports Cloud Native Computing Foundation (CNCF) certified Kubernetes platforms and is certified on Kubernetes version 1.35. 

Subtopics


## RBAC Permissions

Kubernetes role defines the permissions required to access Kubernetes resources. The following permissions in a role are required in the TIBCO Control Plane namespace for deploying self-hosted TIBCO Control Plane . 
- apiGroups: [""]
resources: ["serviceaccounts"]
verbs: ["list", "watch", "create", "update", "delete"] 
- apiGroups: ["autoscaling"]
resources: ["horizontalpodautoscalers"]
verbs: ["create", "delete", "update"]
- apiGroups: [""]
resources: ["persistentvolumeclaims"]
verbs: ["get", "list", "create", "delete"]
- apiGroups: ["networking.k8s.io"]
resources: ["ingresses", "networkpolicy"]
verbs: ["list", "get", "create", "update", "delete"]
- apiGroups: ["batch"]
resources: ["jobs", "cronjobs"]
verbs: ["create", "get", "delete", "update", "list", "watch"]
- apiGroups: ["cloud.tibco.com"]
resources: ["tibcoresourcesets", "tibcoroutes", "tibcoroutes/status", "tibcointercomrules", "tibcoclusterenvs", "tibcorouteoverrides", "tibcotunnelroutes", "tibcotunnelroutes/status", "tibcoresourcesets", "tibcoresourcesets/status", "tibcoresourcesettemplates", "tibcoresourcesettemplates/status"]
verbs: ["*"]
resources: ["endpoints"]
verbs: ["get", "list", "watch"]
- apiGroups: [""]
resources: ["services"]
verbs: ["*"] 
- apiGroups: [""]
resources: ["pods", "secrets", "configmaps"]
verbs: ["*"]
- apiGroups: ["apps"]
resources: ["deployments"]
verbs: ["*"]
- apiGroups: [""]
resources: ["events"]
verbs: ["*"]


## TIBCO Control Plane Network Policies

You can use Kubernetes network policies to control incoming and outgoing traffic from pods. Network policies provide better security by limiting traffic to and from pods. When you deploy TIBCO Control Plane , network policies are created as per parameters configured in the tibco-cp-base chart values file. By default network policies are not created. 

## Enabling Deployment of Network Policies 

To enable deployment of network policies, update the following flags in the tibco-cp-base chart values.yaml file as per your requirement: 

Parameter Description 

createNetworkPolicy The createNetworkPolicy flag must always be true for any policies to be created. 

createClusterScopePolicy Enables or disables the creation of cluster-scoped policies, such as cluster-egress and cluster-ingress . 

createInternetScopePolicy Enables or disables the creation of internet-scoped policies, such as internet-web-egress , internet-ingress , and internet-egress . 

If you need to change existing network policy configuration, you can upgrade the tibco-cp-base chart with the new values. 

## Implementing Network Policies in EKS 

To use network policies on AWS, it is recommended to use the Amazon VPC CNI plug-in for Kubernetes. For more information about setting up the Amazon VPC CNI plug-in for Kubernetes, see Amazon EKS documentation . 

## Implementing Network Policies in AKS 

Azure provides two ways to implement network policies: Azure Network Policy Manager and Calico Network Policies. You must select a Network Policy option when you create an AKS cluster. For more information, refer Azure documentation . 

## Supported Network Policies and Labels 

The following network policies and labels are supported in TIBCO Control Plane to control the Ingress and Egress traffic: 

Network Policy Name Label Description 

default 

- platform.tibco.com/dataplane-id: "" 

- networking.platform.tibco.com/non-cp-ns: "" 

- Outgoing traffic to pods within all namespaces of the same TIBCO Control Plane instance ID on all ports. 

- Pods with the networking.platform.tibco.com/non-cp-ns:enable label . 

- Incoming traffic from all the pods within all namespaces of the same TIBCO Control Plane instance id on all ports 

- Incoming traffic from the pods with label networking.platform.tibco.com/non-cp-ns:enable 

cluster-egress 

networking.platform.tibco.com/cluster-egress: enable 
Apply this label
to pods in TIBCO
Control Plane
namespace to
make an
outgoing call to
the cluster.
This includes
egress to node
or pod address
spaces. 

cluster-ingress 

networking.platform.tibco.com/cluster-ingress: enable 
Apply this label to pods in TIBCO Control Plane namespaces to receive the traffic from cluster CIDR (the node CIDR and pod CIDR). 

internet-egress 

networking.platform.tibco.com/internet-egress: enable 
Apply this label to pods in TIBCO Control Plane namespace to allow the pods to connect to the Internet on all ports. 

internet-web-egress 

networking.platform.tibco.com/internet-web-egress: enable 
Apply this label to pods in TIBCO Control Plane namespace to allow the pods to connect to the Web only (HTTP port 80, HTTPS port 443). 

internet-ingress 

networking.platform.tibco.com/internet-ingress: enable 

Apply this label to pods to receive traffic from the Internet on all ports. 

kubernetes-api 

networking.platform.tibco.com/kubernetes-api: enable 

Apply this label to pods in TIBCO Control Plane namespace to allow outgoing traffic and receive incoming traffic from the Kubernetes API server. 

Egress traffic on TCP port 6443 and HTTPS, and Ingress on all ports is supported. 

dp-egress networking.platform.tibco.com/dp-egress: enable This is required to deploy Control Plane with hybrid connectivity disabled. 

Note: For the policies related to Kubernetes API and kubedns, if your Kubernetes API server CIDR and port is different than default then declare those values in chart values. 

Note: For managed services such as databases, email services, or container registries, specifying a fixed CIDR range is often not feasible. In such cases, you need to apply the internet-egress NetworkPolicy or define a custom policy to allow outbound access from the pods. 

## Configuring kubeApiServer policy 

This configuration controls network access to the Kubernetes API server within your cluster. If the CIDR and port values are left empty, the policy will automatically use the cluster’s default Service CIDR, Node CIDR, and Pod CIDR as the allowed source ranges. The default ports 6443 and 443 will be used for API server access. To restrict access further, you can specify custom CIDR ranges and ports as needed based on Kubernetes cluster configuration. If no values are provided, these defaults ensure secure and functional access to the Kubernetes API server out of the box. 
kubeApiServer:
CIDR: ""
port: "" 

## Configuring kube-dns policy 

An additional network policy needs to be created for the pods to access the DNS server within the cluster. This policy is mandatory. If it is not created, communication between pods and services break. This policy is applied to all the pods of a Control Plane namespace. By default, the egress traffic to pod with label key k8s-app and value kube-dns on port 53 with protocol TCP and UDP is allowed. 

Add the following in tibco-cp-base chart values if you are using a different DNS server in the cluster. 
global:
tibco:
createNetworkPolicy: true
# Network policies for access kube-dns, if no values are provided, the kube-dns policy is created for a vanilla Kubernetes cluster
kubeDns:
egress:
- to:
- namespaceSelector: {}
podSelector:
matchLabels:
k8s-app: kube-dns
ports:
- protocol: UDP
port: 53
- protocol: TCP
port: 53
