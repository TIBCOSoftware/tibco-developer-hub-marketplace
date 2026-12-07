# Installation (Part 3)

## Creating Kubernetes Secret for Database TLS Connection

For SSL enabled database, you must create a Kubernetes secret that have the SSL certificate content. Specify the Secret name as input to the tibco-cp-base chart. 

Procedure 
- Create Secret YAML file: 

Example: 
apiVersion: v1
data:
db_ssl_root.cert: LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1
I3TUEwR0NTcUdTSWIzRFFFQkN3VUFNSUdWTVFzd0NRWUQKVlFRR0V3SlZ
JFR0ExVUVDQXdLVjJGemFHbHVaM1J2YmpFaQpNQ0FHQTFVRUNnd1pRVzF
xqRVRNQkVHQTFVRUN3d0tRVzFoCmVtOXVJRkpFVXpFbU1DUUdBMVVFQXd
kind: Secret
metadata:
annotations:
helm.sh/hook: pre-install, pre-upgrade
helm.sh/hook-weight: "0"
name: db-ssl-root-cert
namespace: cp1-tibco-cp
type: Opaque 
In the data section, specify the certificate file name which you use in the tibco-cp-base chart value. Namespace must be already created and it must be the same as namespace where tibco-cp-base chart will be deployed. 

- Run the following command to create secret. 
kubectl create -f <File path of Secret yaml file> 

What to do next After the Secret is created successfully, you must specify the Secret name in the tibco-cp-base chart db_ssl_root_cert_secretname parameter. For more information, see Configuring TIBCO Control Plane Helm Chart Values .


## Installing Capability Charts

After upgrading TIBCO Control Plane , the next step is to install or upgrade the decoupled capability charts, as capability charts are no longer included in the base chart. 

After the tibco-cp-base chart is deployed and verified, install or upgrade the capability charts. 

See the following topics for capability charts installation: 

Subtopics


## Installing tibco-cp-bw chart

All TIBCO BusinessWorks charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-bw chart. This topic outlines steps for installing new tibco-cp-bw chart. 

The tibco-cp-bw chart uses the same values as the tibco-cp-base chart. You can reuse the same values.yaml file. The tibco-cp-bw chart will install the components for the TIBCO BusinessWorks 6 (Containers), TIBCO BusinessWorks 5 (Containers) capabilities and TIBCO BusinessWorks 6, TIBCO BusinessWorks 5 Control Tower capabilities. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Get the values.yaml file from the release platform-base (tibco-cp-base) chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-bw-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- Install tibco-cp-bw chart using the above values.yaml file. 
helm upgrade --install -n <control_plane_namespace> tibco-cp-bw tibco-platform/tibco-cp-bw --version= 1.22.0 -f tibco-cp-bw-values.yaml 
(Optional) To clean up TIBCO BusinessWorks related Control Plane configured File Storage data during the uninstallation of the tibco-cp-bw chart, install the chart using the following command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-bw tibco-platform/tibco-cp-bw --version= 1.22.0 -f tibco-cp-bw-values.yaml --set bw5ce-utilities.bw5CleanupJob=true --set bwce-utilities.bwCleanupJob=true --set bw-recipes.recipeCleanupJob=true


## Installing tibco-cp-flogo chart

All TIBCO Flogo charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-flogo chart. This topic outlines steps for installing new tibco-cp-flogo chart. 

The tibco-cp-flogo chart uses the same values as the tibco-cp-base chart. You can reuse the same values.yaml file. The tibco-cp-flogo chart will install the components for TIBCO Flogo capability. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Extract the values from your existing platform-base release into a new file. The tibco-cp-flogo chart uses the common values from the (platform-base) tibco-cp-base chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-flogo-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- (Optional) You can define the resources values for Flogo provisioner. In the values.yaml you can use the example snippet as following: 
flogo-recipes:
enabled: true
flogoprovisioner:
resources:
requests:
cpu: "500m"
memory: 512Mi
limits:
cpu: "1"
memory: 1Gi 
Flogo provisioner will use the resources which you will mention in the values.yaml file. 

Alternatively, you can pass them as flags in install command. 

- Install tibco-cp-flogo chart using the values file you just created. 
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version= 1.22.0 -f tibco-cp-flogo-values.yaml 
(Optional) To define resources for Flogo provisioner, specify the values in the install command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version= 1.22.0 -f tibco-cp-flogo-values.yaml \
--set flogo-recipes.flogoprovisioner.resources.requests.cpu=500m \
--set flogo-recipes.flogoprovisioner.resources.requests.memory=512Mi \
--set flogo-recipes.flogoprovisioner.resources.limits.cpu=1 \
--set flogo-recipes.flogoprovisioner.resources.limits.memory=1Gi 
(Optional) To clean up TIBCO Flogo related Control Plane configured File Storage data during the uninstallation of the tibco-cp-flogo chart, install the chart using the following command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version= 1.22.0 -f tibco-cp-flogo-values.yaml --set flogo-utilities.cleanupJob=true --set flogo-recipes.cleanupJob=true


## Installing tibco-cp-devhub chart

All TIBCO Developer Hub charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-devhub chart. This topic outlines steps for installing new tibco-cp-devhub chart. 

The tibco-cp-devhub chart will install the components for the TIBCO Developer Hub capability. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Get the values.yaml file from the release platform-base chart. The tibco-cp-devhub chart uses the same values as the platform-base (tibco-cp-base) chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-devhub-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- Install tibco-cp-devhub chart by using the above values.yaml file. 
helm upgrade --install -n <control_plane_namespace> tibco-cp-devhub tibco-platform/tibco-cp-devhub --version= 1.22.0 -f tibco-cp-devhub-values.yaml


## Installing tibco-cp-hawk chart

All TIBCO Hawk charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-hawk chart. This topic outlines steps for installing new tibco-cp-hawk chart. 

The tibco-cp-hawk chart uses the same values as the tibco-cp-base chart. The tibco-cp-hawk chart will install the components for TIBCO Control Tower. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Extract the values from your existing platform-base release into a new file. The tibco-cp-hawk chart uses the common values from the (platform-base) tibco-cp-base chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-hawk-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- Install tibco-cp-hawk chart using the values file you just created. 
helm upgrade -n <control_plane_namespace> --install tibco-cp-hawk tibco-platform/tibco-cp-hawk --version='1.21.*' -f tibco-cp-hawk-values.yaml


## Installing tibco-cp-messaging chart

All Messaging charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-messaging chart. This topic outlines steps for installing new tibco-cp-messaging chart. 

The tibco-cp-messaging chart uses the same values as the tibco-cp-base chart. The tibco-cp-messaging chart will install the components for the TIBCO Enterprise Message Service capability and TIBCO ActiveSpaces capability. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Extract the values from your existing platform-base release into a new file. The tibco-cp-messaging chart uses the common values from the (platform-base) tibco-cp-base chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-messaging-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- Install tibco-cp-messaging chart using the values file you just created. 
helm upgrade --install -n <control_plane_namespace> tibco-cp-messaging tibco-platform/tibco-cp-messaging --version='1.21.*' -f tibco-cp-messaging-values.yaml


## Installing tibco-cp-addon-eventprocessing Chart

This topic outlines steps for installing tibco-cp-addon-eventprocessing chart. 

The tibco-cp-addon-eventprocessing chart will install the components for TIBCO BusinessEvents product. 

Before you begin Upgrade TIBCO Control Plane by using steps mentioned in Upgrading TIBCO Control Plane . 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts && helm repo update tibco-platform 

- Get the values.yaml file from the release platform-base chart. The tibco-cp-addon-eventprocessing chart uses the same values as the platform-base (tibco-cp-base) chart. 
helm get values -n <control_plane_namespace> platform-base > tibco-cp-addon-eventprocessing-values.yaml 
- Review the generated values.yaml file and make any necessary changes or customizations if required. 

- Install tibco-cp-addon-eventprocessing chart by using the above values.yaml file. 
helm upgrade --install -n <control_plane_namespace> platform-addon-eventprocessing tibco-platform/tibco-cp-addon-eventprocessing --version=1.21.0 -f tibco-cp-addon-eventprocessing-values.yaml


## Installing TIBCO Control Plane by using Platform Provisioner

Platform Provisioner by TIBCO® is a tool which enables you to provision infrastructure and perform the installation and configuration in quick and efficient way. 

You can use Platform Provisioner tool to install self-hosted TIBCO Control Plane in your Kubernetes Cluster. For more information about Platform Provisioner, see Platform Provisioner GitHub repository .


## Deploying TIBCO Control Plane and Data Plane in vCluster

vCluster is a virtual cluster that runs on top of an existing Kubernetes cluster. It provides a separate control plane for each virtual cluster, allowing multiple teams or users to have their own Kubernetes environment without the need to manage and maintain a separate physical cluster. For complete steps on deploying TIBCO Control Plane and Data Plane in vCluster, see vCluster Workshop on GitHub .


## Uninstalling TIBCO Control Plane

Run the following commands to uninstall self-hosted TIBCO Control Plane components from your Kubernetes cluster: 
helm uninstall tibco-cp-base -n <Control Plane namespace>
kubectl delete ns <Control Plane namespace> 
Run the following commands to delete the CRDs: 
kubectl delete crd tibcoclusterenvs.cloud.tibco.com

kubectl delete crd tibcointercomrules.cloud.tibco.com

kubectl delete crd tibcorouteoverrides.cloud.tibco.com

kubectl delete crd tibcoroutes.cloud.tibco.com

kubectl delete crd tibcoresourcesets.cloud.tibco.com

kubectl delete crd tibcoresourcesettemplates.cloud.tibco.com

kubectl delete crd tibcotunnelroutes.cloud.tibco.com


## Uninstalling Capability Charts

The following topic lists the commands you can run to uninstall capability charts. 

Note: After uninstalling the capability chart, the capability card on the data plane details page will be disabled. 

## Uninstalling tibco-cp-flogo chart 

Before you begin Delete your deployed TIBCO Flogo apps before uninstalling the tibco-cp-flogo chart. If you do not delete the TIBCO Flogo apps, they will continue to run but cannot be accessed from the UI. 

Procedure 

To uninstall the tibco-cp-flogo chart, run the following command. This uninstalls TIBCO Flogo Capability from your environment. 
helm uninstall -n <control_plane_namespace> tibco-cp-flogo 
If you install the tibco-cp-flogo chart with the cleanupJob flags set to true ( --set flogo-utilities.cleanupJob=true --set flogo-recipes.cleanupJob=true ), then Flogo related Control Plane configured File Storage data is cleaned up automatically during uninstallation. 

If you did not set the cleanup flags during installation and need to clean up ControlPlane configured File Storage data, re-install the tibco-cp-flogo chart with the cleanupJob flags enabled using the following command, then uninstall the chart: 
helm get values -n <control_plane_namespace> tibco-cp-flogo -o yaml | helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version=1.13.0 --set flogo-utilities.cleanupJob=true --set flogo-recipes.cleanupJob=true -f - 

## Uninstalling tibco-cp-bw chart 

To uninstall the tibco-cp-bw chart, run the following command. This uninstalls TIBCO BusinessWorks 6 (Containers) and TIBCO BusinessWorks 5 (Containers) capabilities from your environment. 
helm uninstall -n <control_plane_namespace> tibco-cp-bw 
If you install the tibco-cp-bw chart with the cleanupJob flags set to true ( --set bw5ce-utilities.bw5CleanupJob=true --set bwce-utilities.bwCleanupJob=true --set bw-recipes.recipeCleanupJob=true ), then BW-specific EFS data is cleaned up automatically during uninstallation. 

If you did not set the cleanup flags during installation and need to clean up Control Plane configured File Storage data, re-install the tibco-cp-bw chart with the cleanupJob flags enabled using the following command, then uninstall the chart: 
helm get values -n <control_plane_namespace> tibco-cp-bw -o yaml | helm upgrade --install -n <control_plane_namespace> tibco-cp-bw tibco-platform/tibco-cp-bw --version=1.13.0 --set bw5ce-utilities.bw5CleanupJob=true --set bwce-utilities.bwCleanupJob=true --set bw-recipes.recipeCleanupJob=true 

## Uninstalling tibco-cp-devhub chart 

To uninstall the tibco-cp-devhub chart, run the following command. This uninstalls TIBCO Developer Hub Capability from your environment. 
helm uninstall -n <control_plane_namespace> tibco-cp-devhub 

## Uninstalling tibco-cp-messaging chart 

To uninstall the tibco-cp-messaging chart, run the following command. This uninstalls TIBCO Enterprise Message Service capability from your environment. 
helm uninstall -n <control_plane_namespace> tibco-cp-messaging 

## Uninstalling tibco-cp-hawk chart 

To uninstall the tibco-cp-hawk chart, run the following command. This uninstalls TIBCO Control Tower from your environment. 
helm uninstall -n <control_plane_namespace> tibco-cp-hawk
