# Requirements and Prerequisites (Part 3)

## Data Plane Network Policies

You can use Kubernetes network policies to control incoming and outgoing traffic from pods. Network policies provide better security by limiting traffic to and from pods. To create network policies defined by TIBCO Control Plane , they can be enabled by setting flags as described in the following section. 

Note: Network policies are supported for Control Tower data planes also. 

## Enabling Deployment of Network Policies 

To enable deployment of network policies, perform the following steps. Network policies must be created in all data plane namespaces, including primary and application namespaces. 

Procedure 
- Configure the dp-configure-namespace chart values.yaml file with the flags for network policies. For more information, see the table below Network Policies Configuration in chart values. 
- Perform one of the following steps: 

- For new data planes: When you register a data plane from the UI, the network policies are created as per flags configured in the dp-configure-namespace chart values.yaml file. 
- For existing data planes: If you need to change existing network policy configuration, you can upgrade the dp-configure-namespace chart with the new values. 

Result 
After you install or upgrade the dp-configure-namespace chart, the default network policies defined in the dp-configure-namespace chart get created. 

## Network Policies Configuration in Chart Values 

You must install or upgrade the dp-configure-namespace chart by using the required values.yaml file with the following parameters. 

Parameter Description 

networkPolicy.create The networkPolicy.create flag must always be true for any policies to be created. 

createClusterScopePolicy Enables or disables the creation of cluster-scoped policies, such as cluster-egress and cluster-ingress. 

createInternetScopePolicy Enables or disables the creation of internet-scoped policies, such as internet-web-egress, internet-ingress, and internet- egress. 

Note: If createInternetScopePolicies is disabled in a data plane, Flogo provisioner will not be able to create the application builds as it needs the internet access to download the application dependencies. As an alternative, you can create a Flogo application build outside TIBCO Platform using flogo-maven-plugin or TIBCO Flogo - App Build Command Line Interface and then import the app build in your data plane. For more information, see Flogo App Builds . 

Note: TIBCO Developer Hub always requires internet access enabled. The createInternetScopePolicies must be enabled in a data plane if you are using TIBCO Developer Hub capability. 

## Implementing Network Policies in EKS 

To use network policies on AWS, it is recommended to use the Amazon VPC CNI plug-in for Kubernetes. For more information on setting up the Amazon VPC CNI plug-in, refer Amazon EKS documentation . 

## Implementing Network Policies in AKS 

Azure provides two ways to implement network policies: Azure Network Policy Manager and Calico Network Policies. You must select a Network Policy option when you create an AKS cluster. For more information, refer Azure documentation . 

## Supported Network Policies and Labels 

The following network policies and labels are supported in the data plane to control the Ingress and Egress traffic: 

Network Policy Name Label Description 

default 

- platform.tibco.com/dataplane-id : "" 

- networking.platform.tibco.com/non-dp-ns : "" 

- Egress to pods within namespaces of the same data plane on all ports 

- Egress to pods with label networking.platform.tibco.com/non-dp-ns:enable 

- Ingress from the pods within namespaces of the same data plane on all ports 

- Ingress from the pods with label networking.platform.tibco.com/non-dp-ns:enable 

cluster-ingress 

networking.platform.tibco.com/cluster-ingress: enable 
Apply this label to pods in TIBCO Control Plane namespaces to receive the traffic from cluster CIDR (the node CIDR and pod CIDR). 

cluster-egress 

networking.platform.tibco.com/cluster-egress: enable 
Apply this label to the pods in the TIBCO Control Plane namespace to enable outgoing calls to the cluster, which includes egress to both node and pod address spaces. 

internet-egress 

networking.platform.tibco.com/internet-egress: enable 
Apply this label to pods in data plane namespaces to allow the pods to connect to the Internet on all ports. 

internet-web-egress 

networking.platform.tibco.com/internet-web-egress: enable 
Apply this label to pods in data plane namespaces to allow the pods to connect to the Web only (HTTP port 80, HTTPS port 443). 

internet-ingress 

networking.platform.tibco.com/internet-ingress: enable 

Apply this label to pods to receive traffic from the internet on all ports. 

kubernetes-api 

networking.platform.tibco.com/kubernetes-api: enable 

Apply this label to pods in data plane namespaces to allow outgoing traffic and receive incoming traffic from the Kubernetes API server. 

Egress traffic on TCP port 443 and 6443, and Ingress on all ports is supported. 

This does not allow authentication to the Kubernetes API server. It is done by Kubernetes RBAC. This enables only network access. 

Note: For the policies related to Kubernetes API and kubedns, if your Kubernetes API server CIDR and port is different than default then declare those values in chart values. 

Note: For managed services such as databases, email services, or container registries, specifying a fixed CIDR range is often not feasible. In such cases, you need to apply the internet-egress NetworkPolicy or define a custom policy to allow outbound access from the pods. 

## Configuring kubeApiServer policy 

This configuration controls network access to the Kubernetes API server within your cluster. If the CIDR and port values are left empty, the policy will automatically use the cluster’s default Service CIDR, Node CIDR, and Pod CIDR as the allowed source ranges. The default ports 6443 and 443 will be used for API server access. To restrict access further, you can specify custom CIDR ranges and ports as needed based on Kubernetes cluster configuration. If no values are provided, these defaults ensure secure and functional access to the Kubernetes API server out of the box. 
kubeApiServer:
CIDR: ""
port: "" 

## Configuring kube-dns policy 

An additional network policy needs to be created for the pods to access the DNS server within the cluster. This policy is mandatory. If it is not created, communication between pods and services break. This policy is applied to all the pods of a data plane namespace. By default, the egress traffic to pod with label key k8s-app and value kube-dns on port 53 with protocol TCP and UDP is allowed. 

You must configure the following parameter in dp-configure-namespace chart values if you are using a different DNS server in the cluster. 
networkPolicy:
create: true
# Network policies to access kube-dns, if no values are provided, the kube-dns policy is created for a vanilla Kubernetes cluster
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


## Cluster-Scoped Resources

Cluster-scoped resources are Kubernetes resources that are not namespace-scoped and can be used across the cluster. This topic provides details about the cluster-scoped resources in TIBCO Control Plane and data plane. These resources are deployed by default, regardless of whether the Allow cluster scoped permissions option is enabled or disabled. However, when the Allow cluster scoped permissions option is enabled, additional resources may be deployed. 

## TIBCO Control Plane 

## Custom Resource Definitions (CRDs) 

Custom Resource Definitions (CRDs) are extensions of the Kubernetes API that define custom resources. They allow you to define and use custom objects in a Kubernetes cluster, effectively creating your own API objects to store and retrieve structured data. CRDs are powerful tools for extending Kubernetes functionality to meet specific application or operational requirements. 

The following CRDs are deployed by various operators: 

Hybrid Proxy 

The following CRD is deployed to enable TIBCO Control Plane access to HTTP APIs of services running in the data plane: 

tibcotunnelroutes.cloud.tibco.com 

ResourceSet 

The following resources are required for subscription or end-user applications, including Namespace, Network Policy, RBACs. 

- tibcoresourcesets.cloud.tibco.com 

- tibcoresourcesettemplates.cloud.tibco.com 

Router 

The router operator manages the routing of incoming HTTP requests to backend cloud services. Requests can be external (from the Internet) or internal (from another pod deployed in a data plane). 

Router configuration and routing tables use four types of Kubernetes Custom Resources: 

- TibcoRoute : Defines the mapping between a service and its endpoints (public or private, exposed on various listeners). 

- TibcoIntercomRule : Defines access restrictions for endpoints published on the intercom listener. 

- TibcoRouteOverride : Defines listener route overrides. This allows temporary proxy or redirecting of traffic for a given listener to an external URL (For example: To put an FQDN in maintenance mode). 

- TibcoClusterEnv : Defines settings for the router. This is used to change internal router settings. 

CRDs for Router : 

- tibcoclusterenvs.cloud.tibco.com 

- tibcointercomrules.cloud.tibco.com 

- tibcorouteoverrides.cloud.tibco.com 

- tibcoroutes.cloud.tibco.com 

## Data Plane 

## ClusterRoles 

ClusterRoles are Kubernetes resources that define a set of permissions across the entire cluster. ClusterRoles can grant access to cluster-wide resources and non-resource endpoints. They are used in combination with ClusterRoleBindings to provide access control at the cluster level. 

Two ClusterRoles and one cluster binding are created for the service account in the data plane: 

- <dp-id>-ha-proxy-cluster-scope 

- dp-<dp-id> 

These ClusterRoles are used to grant necessary permissions to the data plane components, allowing the data plane components to interact with specific cluster-wide resources. 

## ClusterRoleBinding 

To associate a ClusterRole with a specific service account, a ClusterRoleBinding is used. See the following example of how the dp-<dp-id> ClusterRole is bound to a Service Account: 
roleRef:
apiGroup: rbac.authorization.k8s.io
kind: ClusterRole
name: dp-<dp-id>
subjects:
- kind: ServiceAccount
name: <name>
namespace: <namespace> 
This ClusterRoleBinding does the following: 

- It references the ClusterRole with the name dp-<dp-id> . 

- It binds this ClusterRole to a ServiceAccount with a specific <name> in the <namespace> . 

- This binding grants the permissions defined in the ClusterRole to the ServiceAccount, allowing it to perform the specified actions across the cluster. 

## Cluster-Scope Rules 

The following rules define the permissions for the cluster-scoped resources in the data plane: 
rules:
- apiGroups:
- networking.k8s.io
resources:
- ingressclasses
verbs:
- list
- apiGroups:
- ""
resources:
- namespaces
verbs:
- list
- apiGroups:
- apiextensions.k8s.io
resources:
- customresourcedefinitions
verbs:
- get
- list 
These rules allow specific operations on ingress classes, namespaces, and custom resource definitions. 

- Listing of ingress classes 

- Listing of namespaces 

- Getting and listing of custom resource definitions 

These permissions enable the data plane components to gather necessary information about the cluster configuration and available resources.


## Kyverno Policies

TIBCO Control Plane follows Kubernetes best practices and Pod Security Standards. Kyverno is a Kubernetes-native policy engine to automate security, compliance, and best practices validation. For more information, see Kyverno documentation . 

Note: For TIBCO Flogo and TIBCO BusinessWorks 6 (Containers) applications, you have flexibility to decide on drop "drop-cap-net-raw" and set "require-ro-rootfs" policies based on the application needs. It is configurable during Helm app deployment.


## Default Ports Used in TIBCO Control Plane

The following table lists the default ports used in TIBCO Control Plane . 

Component Service **Direction Default Port 

TIBCO Control Plane 
Data Plane 

Control Tower 
Ingress Inbound 443 

TIBCO Control Plane Postgres Outbound 5432 

TIBCO Control Plane SMTP Outbound 25 

TIBCO Control Plane 
Data Plane 
Container Registry Outbound 443 

TIBCO Control Plane Identity Provider Outbound 443 

Data Plane Helm Repository Outbound 443 

Data Plane Activation Service Outbound 7070 

Data Plane tibtunnel Outbound 443 

Data Plane CP Proxy Outbound 443 

Control Tower Domain EMS Service Outbound 7222 

Control Tower Domain RV Service Outbound 7474 

Control Tower gEMS Service Outbound 7222 

Control Tower gEMS Health Outbound 7220 

** Direction is in reference to TIBCO Control Plane deployment.
