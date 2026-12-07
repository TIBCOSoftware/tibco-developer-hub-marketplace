# Upgrades (Part 2)

## Upgrading tibco-cp-addon-eventprocessing Chart

This topic outlines steps for upgrading tibco-cp-addon-eventprocessing chart. 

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
helm upgrade --install -n <control_plane_namespace> tibco-cp-addon-eventprocessing tibco-platform/tibco-cp-addon-eventprocessing --version=1.22.0 -f tibco-cp-addon-eventprocessing-values.yaml


## Upgrading Infrastructure Components

When a new version of infrastructure components is available, you can see the Upgrade available message on the data plane card. You must do the upgrade to use the latest features. It is a best practice to have infrastructure components on the latest version to ensure that all capabilities and services are running without any issues. 

Most of the infrastructure components can be upgraded by using the TIBCO Control Plane UI, but some infrastructure components must be upgraded by running helm commands in the registered cluster. You do not lose any data in the upgrade. 

Before you begin 

- You must do a Control Plane upgrade first before upgrading data plane infrastructure components. After TIBCO Control Plane upgrade, you will see an upgrade available for data planes and capabilities. 
- You must have Data plane Manager permission. For more information, see Permissions . 
- If cluster scoped permissions are disabled for data plane, ask the cluster admin to run cluster level commands. For more information, see Creating ClusterRole and ClusterRoleBinding . 
- You must have Helm version 3.17.0 or later installed. 

- If you have configured custom Helm repository, ensure that the latest charts from TIBCO Helm repository are available in your custom repository. 

Procedure 
- On the data plane card, click Upgrade available . Alternatively, on the data plane details page, you can see Upgrade available pop-up and button in the top pane. 

- On the Infrastructure Components tab, helm command to upgrade either of dp-configure-namespace or dp-core-infrastructure charts is displayed. Command for Helm repository configuration is displayed. Copy and run the commands in your Kubernetes cluster. Alternatively, you can also download and run upgrade script which will run these all commands. 

If only dp-configure-namespace is available for upgrade then helm command for dp-configure-namespace is only displayed, if dp-core-infrastructure is available for upgrade then helm upgrade command for it is displayed and if both are available for upgrade then both the commands are displayed. You must have dp-core-infrastructure chart version 1.1.8 or later to view both commands. 

- Click Upgrade now . It takes some time to upgrade the infrastructure components. 

Result 
When upgrade is successful and all components are up to date, you can see the message that 'Infrastructure components are up to date’. 

If any infrastructure component fails to upgrade, the upgrade failure message is displayed. If upgrade fails, the failed component’s helm chart is in the failed state, but no existing functionality of data plane or capability is affected. The infrastructure components are available for upgrade again. 

## Upgrading Infrastructure Components in Secondary Namespace 

Primary namespace is the namespace used when registering a data plane. You can deploy apps in other secondary namespace but this namespace must be existing and accessible by the same service account used during the data plane registration. Use the following steps to upgrade infrastructure components in secondary namespace also. 

Procedure 
- On the data plane card, click Upgrade available . Alternatively, on the data plane details page, you can see Upgrade available pop-up and button in the top pane. 

- On the Upgrade/Rollback page , click the Secondary Namespace tab. 

- (Optional) Click Download Secondary Namespaces button to view all secondary namespaces configured in the data plane. 

- Helm command to upgrade dp-configure-namespace chart is displayed. Command for Helm repository configuration is displayed. Copy and run the commands in your Kubernetes cluster. Alternatively, you can also download and run upgrade script which will run these all commands. 

Note: If you have multiple secondary namespaces, only a single namespace can be upgraded by using commands displayed on UI. 
By using upgrade script all the secondary namespaces available can be upgraded.


## Upgrading a Capability

When a new version of a capability is available, you can see the Upgrade available message on the capability card. You must do the upgrade to use the latest features. You do not lose any data in the upgrade. 

Before you begin 

- You must do a Control Plane upgrade first before upgrading data plane infrastructure components and capabilities. After TIBCO Control Plane upgrade, you will see an upgrade available for data planes and capabilities. 
- For data planes created earlier than TIBCO Control Plane 1.4.0, you must have upgraded infrastructure components before upgrading a capability. For more information, see Upgrading Infrastructure Components . 
- You must have Capability Manager permission. For more information, see Permissions . 
- If you have configured custom Helm repository, ensure that the latest charts from TIBCO Helm repository are available in your custom repository. 

Procedure 
- From the sidebar, click the Data Planes menu. 
- To navigate to the data plane details page, click Go to Data Plane . 
- To upgrade a capability, on the capability card, click Upgrade available . 

- On the Capabilities tab, click Upgrade now next to the version that you want to upgrade to. 

- Click Yes, upgrade to confirm. The Capability Upgrade wizard opens. 
- On the Upgrade version tab, you can view the capability version to which you are upgrading. Click Next . 

- (For TIBCO Flogo and TIBCO BW6 (Containers) capability) On the Confirmation tab, you can view the path prefix used in the previous version. This is in the read-only mode. 

For more information on upgrading TIBCO Developer Hub, see Upgrading TIBCO Developer Hub Capability . 

- You must accept the EUA before proceeding. 
- Click Upgrade Capability . To confirm, click Yes, upgrade . It takes some time to upgrade a capability. 

Result After the upgrade is completed, you see the message as Upgrade Completed Successfully . You can verify the new capability version on the capability card. If all capabilities are upgraded to the latest version, on the Upgrades > Capabilities tab, you can see the message as "All capabilities are up to date.
