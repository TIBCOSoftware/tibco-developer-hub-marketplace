# Requirements and Prerequisites (Part 2)

## Preparing a Kubernetes Cluster for Data Plane Registration

You must be aware of the concepts and configuration of the cloud platform you are using. Before you register a Kubernetes cluster as a Data Plane , it must meet the following requirements. 

## Namespace 

You can use an existing namespace when registering a data plane or you can create one by running the command provided on the last screen of the Configure Data Plane wizard. The namespace you are using for data plane must have certain labels. 

When you run the helm command specified on the last screen of the Configure Data Plane wizard, the required labels are applied to the specified namespace. This namespace is used to deploy TIBCO Control Plane infrastructure components, capabilities, and capability applications. 

If you are using an existing namespace, apply the label platform.tibco.com/dataPlane-id:<data plane id> to the existing namespace when registering data plane. You can get data plane id from the last screen of data plane registration wizard. 
kubectl label namespace <namespace-name> platform.tibco.com/dataPlane-id:<data plane id> 

## Service Account 

You can use an existing service account when registering a data plane or you can create a one by running the command provided on the last screen of the Configure Data Plane wizard. The Kubernetes Service account used when registering data plane must be bound to the appropriate Kubernetes role with required permissions. If you are using an existing service account, specify the parameter --set rbac.createServiceAccount=false in the service account creation command on the last screen of data plane registration wizard. 

When you run the helm command specified on the last screen of the Configure Data Plane wizard, the required role bindings are applied to the specified service account. For more information about Kubernetes service accounts and role-based access control (RBAC), see Kubernetes documentation . 

## Network Policies 

To secure communication between pods, TIBCO Control Plane uses Kubernetes network policies. In TIBCO Control Plane , creation of network policies are disabled by default. To enable the creation of default network policies, see Data Plane Network Policies . 

## Data Plane Kubernetes Compatibility 

TIBCO Control Plane supports Cloud Native Computing Foundation (CNCF) certified Kubernetes platforms and is certified on Kubernetes version 1.35. 

Subtopics


## Data Plane RBACs

You can use Role Based Access Control (RBAC) to secure access to Kubernetes resources based on user roles. When you register a data plane, by default it creates ClusterRole, ClusterRoleBinding, Role, and RoleBinding for all capabilities as displayed in the following image. If you do not want to provision any capability, you can disable RBAC creation for that capability by using the parameters mentioned in the following table. 

By default, service account has cluster-scope permissions. If you do not want to give cluster-scope permissions to service account, you can disable cluster-scope permissions when registering a data plane from TIBCO Control Plane UI. If you disable cluster-scoped permissions, cluster-scoped role-bindings are not created. It creates namespace-scoped Role and RoleBindings in the namespace where the dp-configure-namespace chart is deployed. 

The following table describes the parameters you can specify in the service account creation command to enable or disable creation of RBAC for capabilities: 

Parameter Description Default 

rbac.bwce Enables or disables creating RBAC for TIBCO BusinessWorks 6 (Containers) capability true 

rbac.bw5ce Enables or disables creating RBAC for TIBCO BusinessWorks 5 (Containers) capability true 

rbac.flogo Enables or disables creating RBAC for Integration - Flogo capability true 

rbac.ems Enables or disables creating RBAC for TIBCO Enterprise Message Service capability true 

rbac.devHub Enables or disables creating RBAC for Developer Hub capability true 

The following scenarios describe how you can configure RBAC per your needs: 

Provision all capabilities 

If you want to provision all capabilities then there is no change in the Service Account creation command that is displayed on the last screen of data plane registration wizard. 

Provision a particular capability with ClusterRole 

To enable ClusterRole creation for a particular capability, you must disable creation of RBAC for other capabilities by setting the parameters specified in the preceding table. 

For example, if you want to deploy TIBCO BusinessWorks 6 (Containers) capability with ClusterRole, set the RBAC parameters for other capabilities as false in the service account creation command on the last screen of the data plane creation wizard. 

Example service account creation command: 
helm upgrade --install -n merci-01 dp-configure-namespace dp-configure-namespace --repo https://tibcosoftware.github.io/tp-helm-charts/gh-pages --set global.tibco.dataPlaneId=cnpatg4olrk2n9sq2jeg --set global.tibco.primaryNamespaceName=merci-01 --set global.tibco.serviceAccount=test-sa --set rbac.flogo=false --set rbac.ems=false --set rbac.devHub=false 
Provision a particular capability without ClusterRole 

To deploy a particular capability without ClusterRole, you must first disable the Allow cluster scoped permissions option in the data plane registration wizard. Then set the RBAC parameters for other capabilities as false in the service account creation command on the last screen of the data plane creation wizard. 

For example, if you want to deploy TIBCO BusinessWorks 6 (Containers) capability without cluster-scoped permissions then you can disable all the other RBACs in the Service Account creation command (this deploys TIBCO BusinessWorks 6 (Containers) Role and RoleBinding only). As Allow cluster scoped permissions option is disabled in the data plane registration wizard, ClusterRole does not get created. 

Example service account creation command: 
helm upgrade --install -n test-ns dp-configure-namespace dp-configure-namespace --repo https://tibcosoftware.github.io/tp-helm-charts/gh-pages --set global.tibco.dataPlaneId=cnpatg4olrk2n9sq2jeg --set global.tibco.primaryNamespaceName=test-ns --set global.tibco.serviceAccount=test-sa --set rbac.flogo=false --set rbac.ems=false --set rbac.devHub=false --set global.tibco.enableClusterScopedPerm=false 
Deploy a new capability and retain RBACs of another already-provisioned capability 

In this scenario, enable creation of RBAC for new capability by setting the capability RBAC parameter to true. Use --reset-then-reuse-values parameter to retain the RBACs of the already provisioned capability. For using --reset-then-reuse-values , Helm version 3.14 or later is required. 

Upgrade data plane registered in an earlier version to latest version of TIBCO® Control Plane 

To upgrade a data plane registered in an earlier version to current version of TIBCO® Control Plane , you must use --reset-then-reuse-values parameter in the upgrade command to to retain the RBACs of already provisioned capabilities. 

Example service account creation command: 
helm upgrade --install -n test-rbac dp-configure-namespace dp-configure-namespace --repo https://tibcosoftware.github.io/tp-helm-charts/gh-pages --set global.tibco.dataPlaneId=cnpcdu4olrk2n9sq2k30 --set global.tibco.primaryNamespaceName=test-rbac --set global.tibco.serviceAccount=test-rbac --reset-then-reuse-values 
Deploy an app in a different namespace than the data plane namespace 

You can deploy apps in a different namespace than the data plane primary namespace. Primary namespace is used when registering a data plane. 

Consider a scenario in which you have already deployed the data plane with TIBCO BusinessWorks 6 (Containers) RBAC disabled in primary namespace. In this case, if you want to deploy TIBCO BusinessWorks 6 (Containers) apps in another namespace, you must enable creation of TIBCO BusinessWorks 6 (Containers) RBAC for the primary namespace. 

Example service account creation command: 
helm upgrade --install -n test-rbac dp-configure-namespace dp-configure-namespace --repo https://tibcosoftware.github.io/tp-helm-charts/gh-pages --set global.tibco.dataPlaneId=cnpcdu4olrk2n9sq2k30 --set global.tibco.primaryNamespaceName=test-rbac --set global.tibco.serviceAccount=test-rbac --set rbac.bwce=true --set --reset-then-reuse-values 
After the RBACs are enabled, you can deploy TIBCO BusinessWorks 6 (Containers) app in a different namespace than the data plane namespace.


## Creating ClusterRole and ClusterRoleBinding

When the Allow cluster scoped permissions option is disabled, you must manually create cluster-scoped ClusterRole and ClusterRoleBinding resources. The cpdpproxy component uses HAProxy which needs ClusterRole. For multiple namespace data plane, ClusterRole is required to scrape metrics from other namespaces. These steps must be performed before registering a data plane or upgrading an existing data plane in which cluster scoped permissions are disabled. 

## For single namespace data plane 

Permissions included in this ClusterRole 

The ClusterRole provides HAProxy with essential cluster-scoped permissions: 

- IngressClasses : List all ingress classes for routing configuration 

- Namespaces : List all namespaces for multi-tenant routing 

- CustomResourceDefinitions : Get/list CRDs for extended functionality 

Procedure 
- Export the required variables for your data plane configuration: 
export SERVICE_ACCOUNT_NAME="tibco-dp-sa" # ServiceAccount from your chart
export NAMESPACE="tibco-dp-prod" # Dataplane Namespace 
- Create the ClusterRole. This step creates a ClusterRole with permissions required by HAProxy. 
kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
name: dataplane-cluster-role
rules:
- apiGroups: ["networking.k8s.io"]
resources: ["ingressclasses"]
verbs: ["list"]
- apiGroups: [""]
resources: ["namespaces"]
verbs: ["list"]
- apiGroups: ["apiextensions.k8s.io"]
resources: ["customresourcedefinitions"]
verbs: ["get", "list"]
EOF 
- Create ClusterRoleBinding. This step creates a ClusterRoleBinding, allowing multiple ServiceAccounts to be associated with the same ClusterRole. This means a single ClusterRole and its corresponding ClusterRoleBinding can be utilized by several data planes. 
kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
name: dataplane-cluster-rolebinding
roleRef:
apiGroup: rbac.authorization.k8s.io
kind: ClusterRole
name: dataplane-cluster-role
subjects:
- kind: ServiceAccount
name: ${SERVICE_ACCOUNT_NAME}
namespace: ${NAMESPACE}
EOF 

## For multi namespace data plane 

Permissions included in this ClusterRole 

The ClusterRole provides HAProxy and Observability components with essential cluster-scoped permissions: 

HAProxy : 

- IngressClasses: List all ingress classes for routing configuration 

- Namespaces: List all namespaces for multi-tenant routing 

- CustomResourceDefinitions: Get/list CRDs for extended functionality 

Observability : 

- Pods: List/Get/Watch pods for multi-namespace 

- Namespaces: List/Get/Watch for multi-namespace 

- Namespaces/Status: List/Get/Watch for multi-namespace 

Procedure 
- Export the required variables for your data plane configuration. 
export SERVICE_ACCOUNT_NAME="tibco-dp-sa" # ServiceAccount from your chart
export NAMESPACE="tibco-dp-prod" # Dataplane Namespace / Secondary Namespace 
- Create the ClusterRole. This step creates a ClusterRole with permissions required by HAProxy. 
kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
name: dataplane-cluster-role
rules:
# HaProxy
- apiGroups: ["networking.k8s.io"]
resources: ["ingressclasses"]
verbs: ["list"]
- apiGroups: [""]
resources: ["namespaces"]
verbs: ["list"]
- apiGroups: ["apiextensions.k8s.io"]
resources: ["customresourcedefinitions"]
verbs: ["get", "list"]
# Observability
- apiGroups: [""]
resources: ["namespaces", "pods", "namespaces/status", "services"]
verbs: ["list", "get", "watch"]
EOF 
- Create ClusterRoleBinding. This step creates a ClusterRoleBinding, allowing multiple ServiceAccounts to be associated with the same ClusterRole. This means a single ClusterRole and its corresponding ClusterRoleBinding can be utilized by several data planes. 
kubectl apply -f - <<EOF
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
name: dataplane-cluster-rolebinding
roleRef:
apiGroup: rbac.authorization.k8s.io
kind: ClusterRole
name: dataplane-cluster-role
subjects:
- kind: ServiceAccount
name: ${SERVICE_ACCOUNT_NAME}
namespace: ${NAMESPACE}
EOF 

Example: Adding a new Data Plane (when cluster scope permissions are disabled) 

When you deploy a new data plane, add its ServiceAccount to the existing ClusterRoleBinding and reuse the existing clusterRoles. 
# Export variables for the new data plane
export NEW_DATAPLANE_SA="tibco-dp-sa" # ServiceAccount from your chart
export NEW_DATAPLANE_NS="tibco-dp-test" # Dataplane Namespace
export CLUSTER_ROLE_BINDING_NAME="dataplane-cluster-rolebinding"

# Add to existing ClusterRoleBinding
kubectl patch clusterrolebinding ${CLUSTER_ROLE_BINDING_NAME} --type='json' -p="[
{
\"op\": \"add\",
\"path\": \"/subjects/-\",
\"value\": {
\"kind\": \"ServiceAccount\",
\"name\": \"${NEW_DATAPLANE_SA}\",
\"namespace\": \"${NEW_DATAPLANE_NS}\"
}
}
]"
