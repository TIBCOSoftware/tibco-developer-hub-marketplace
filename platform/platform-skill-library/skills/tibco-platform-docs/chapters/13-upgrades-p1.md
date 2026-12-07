# Upgrades (Part 1)

## Upgrades

The following topics provide more information about upgrading self-hosted TIBCO Control Plane , data plane, and capabilities. You must do a TIBCO Control Plane upgrade first before data plane upgrade. After TIBCO Control Plane upgrade, you will see an upgrade available message on UI for data planes and capabilities. 

Subtopics


## Upgrading TIBCO Control Plane

You can upgrade self-hosted TIBCO Control Plane by upgrading updated Helm charts. Refer to the following topics for upgrading TIBCO Control Plane from a previous or any earlier version: 

Subtopics


## Upgrading TIBCO Control Plane from version 1.21.0 to version 1.22.0

Before you begin 

- If you are using a custom container registry, you must push the updated images to your custom registry. For more information, see Pushing Images to Custom Container Registry . 
- You can use prerequisites validation script to validate that all prerequisites for TIBCO Control Plane upgrade are completed. 
- If manageDbSchema in Helm chart values is set to false, the chart does not manage database schemas. You must use the script provided in GitHub repository to create, upgrade, and delete databases externally. For more information, see PostgreSQL Database Management Script . 

Note: You cannot change default container registry and Helm chart repository when upgrading from an earlier version. 

You can upgrade from version 1.21.0 to version 1.22.0 in one of the following ways: 

- By using script OR 

- By running Helm Upgrade Commands sequentially 

## Upgrading by using Script 

Procedure 
- Update your local helm repository with the latest charts. 
helm repo update 
- Refer to the GitHub repository for Readme and script to run for upgrading to version 1.22.0 . 

What to do next 
After upgrading TIBCO Control Plane, you must upgrade the capability charts. For more information, see Upgrading Capability Charts . 

## Upgrading by running Helm Upgrade Commands 

Procedure 
- Update your local helm repository with the latest charts. 

Copy 
helm repo update 

- Fetch the current values of tibco-cp-base chart installed. 

Copy 
helm get values -n <control_plane_namespace> tibco-cp-base > tibco-cp-base-values.yaml 

- Upgrade tibco-cp-base by using the following command. 

Copy 
helm upgrade --install --wait --timeout=1h -n <control_plane_namespace> platform-base tibco-platform/tibco-cp-base -f tibco-cp-base-values.yaml --version=1.22.0 

What to do next 
After upgrading TIBCO Control Plane, you must upgrade the capability charts. For more information, see Upgrading Capability Charts . 

## Removing the Stale o11y-exporter.yaml Recipe (Optional) 

With the single-recipe implementation, the observability recipe is written to /private/tsc/config/capabilities/infra . Data planes that had Resources configured before the upgrade still have an old recipe file, o11y-exporter.yaml , in /private/tsc/config/capabilities/platform on the Control Plane PVC. The upgrade does not remove this file. 

The file is not read or referenced by any component, so leaving it in place has no functional impact. Only the recipe under capabilities/infra is used. You can delete the stale file as an optional step. 

Note: This step applies only if one or more of your data planes had Resources configured before the upgrade. If none did, no action is required. 

Before you begin 

- The upgrade to version 1.22.0 is complete. 
- You have kubectl access to the Control Plane namespace, with permission to run exec on pods. 

The following table lists the location of the stale file. 

Item Value 

PVC control-plane-pvc (default). If you set global.external.storage.pvcName , the PVC has that name instead. 

Path on the PVC tsc/config/capabilities/platform/o11y-exporter.yaml 

Path inside a pod /private/tsc/config/capabilities/platform/o11y-exporter.yaml 

Run the commands in a running pod that mounts the Control Plane PVC with subPath: tsc/config at /private/tsc/config . Examples are the orchestrator, web-server, identity-management, and cronjobs pods. 

Important: Do not use the o11y-service pod. It mounts the same PVC, but only under the o11y/discovery and o11y/dashboard subpaths, so /private/tsc/config is not visible in that pod. If you check there, you might wrongly conclude that the file is already gone. The o11y recipe job that originally wrote the file does mount tsc/config , but the job exits after it runs, so you cannot exec into it. 

Procedure 
- Identify a running Control Plane pod that mounts the config path, for example a pod of the orchestrator deployment. 

Copy 
kubectl get pods -n <control_plane_namespace> 

- Confirm that the stale file is present. 

Copy 
kubectl exec -n <control_plane_namespace> <pod_name> -- ls -l /private/tsc/config/capabilities/platform/o11y-exporter.yaml 

If the command returns "No such file or directory", the file is not present and no further action is needed. 

- Verify that the consolidated recipe exists under infra/ before you delete anything. 

Copy 
kubectl exec -n <control_plane_namespace> <pod_name> -- ls -l /private/tsc/config/capabilities/infra/ 

- Remove the stale file. 

Copy 
kubectl exec -n <control_plane_namespace> <pod_name> -- rm -f /private/tsc/config/capabilities/platform/o11y-exporter.yaml 

- Confirm that the file is removed. 

Copy 
kubectl exec -n <control_plane_namespace> <pod_name> -- ls -l /private/tsc/config/capabilities/platform/o11y-exporter.yaml 

Result 
The command in the last step returns "No such file or directory". You do not need to restart any component, because nothing reads the file.


## Upgrading TIBCO Control Plane from an earlier version to version 1.22.0

Before you begin 

- If you are using a custom container registry, you must push the updated images to your custom registry. For more information, see Pushing Images to Custom Container Registry . 
- You can use prerequisites validation script to validate that all prerequisites for TIBCO Control Plane upgrade are completed. 
- If manageDbSchema in Helm chart values is set to false, the chart does not manage database schemas. You must use the script provided in GitHub repository to create, upgrade, and delete databases externally. For more information, see PostgreSQL Database Management Script . 

Procedure 

You can upgrade your TIBCO Control Plane from an earlier version (1.10.0 or later) to selected target version (or latest) through sequential upgrades by using the script available in the GitHub repository . 

Important: Starting with version 1.18.0, email server configuration is moved from tibco-cp-base chart to TIBCO Platform Console. After upgrading tibco-cp-base chart, sign in to TIBCO Platform Console and configure email server to send and receive emails from TIBCO Control Plane. If email server is not configured, you will get an error message on UI "Your Control Plane does not have an email server configured. Contact your admin to configure an email server via the TIBCO Platform Console". For more information, see Configuring Email Server . 

What to do next 
If you are upgrading TIBCO Control Plane to version 1.13.0 or later, after upgrading TIBCO Control Plane, you must upgrade the capability charts. For more information, see Upgrading Capability Charts .


## Upgrading Capability Charts

After upgrading TIBCO Control Plane , the next step is to install or upgrade the decoupled capability charts, as capability charts are no longer included in the base chart. 

After the tibco-cp-base chart is deployed and verified, install or upgrade the capability charts. 

See the following topics for capability charts upgrade: 

Subtopics


## Upgrading tibco-cp-bw chart

All TIBCO BusinessWorks charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-bw chart. This topic outlines steps for upgrading tibco-cp-bw chart. 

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
helm upgrade --install -n <control_plane_namespace> tibco-cp-bw tibco-platform/tibco-cp-bw --version=1.22.0 -f tibco-cp-bw-values.yaml 
(Optional) To clean up TIBCO BusinessWorks related EFS data during any future uninstallation of the tibco-cp-bw chart, install the chart using the following command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-bw tibco-platform/tibco-cp-bw --version=1.22.0 -f tibco-cp-bw-values.yaml --set bw5ce-utilities.bw5CleanupJob=true --set bwce-utilities.bwCleanupJob=true --set bw-recipes.recipeCleanupJob=true


## Upgrading tibco-cp-flogo chart

All TIBCO Flogo charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-flogo chart. This topic outlines steps for upgrading tibco-cp-flogo chart. 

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
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version=1.22.0 -f tibco-cp-flogo-values.yaml 
(Optional) To define resources for Flogo provisioner, specify the values in the install command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version=1.22.0 -f tibco-cp-flogo-values.yaml \
--set flogo-recipes.flogoprovisioner.resources.requests.cpu=500m \
--set flogo-recipes.flogoprovisioner.resources.requests.memory=512Mi \
--set flogo-recipes.flogoprovisioner.resources.limits.cpu=1 \
--set flogo-recipes.flogoprovisioner.resources.limits.memory=1Gi 
(Optional) To clean up TIBCO Flogo specific EFS data during the future uninstallation of the tibco-cp-flogo chart, install the chart using the following command: 
helm upgrade --install -n <control_plane_namespace> tibco-cp-flogo tibco-platform/tibco-cp-flogo --version=1.22.0 -f tibco-cp-flogo-values.yaml --set flogo-utilities.cleanupJob=true --set flogo-recipes.cleanupJob=true


## Upgrading tibco-cp-devhub chart

All TIBCO Developer Hub charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-devhub chart. This topic outlines steps for upgrading tibco-cp-devhub chart. 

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
helm upgrade --install -n <control_plane_namespace> tibco-cp-devhub tibco-platform/tibco-cp-devhub --version=1.22.0 -f tibco-cp-devhub-values.yaml


## Upgrading tibco-cp-messaging chart

All Messaging charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-messaging chart. This topic outlines steps for installing or upgrading new tibco-cp-messaging chart. 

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
helm upgrade --install -n <control_plane_namespace> tibco-cp-messaging tibco-platform/tibco-cp-messaging --version='1.22.*' -f tibco-cp-messaging-values.yaml


## Upgrading tibco-cp-hawk chart

All TIBCO Hawk charts are now decoupled from the platform-base chart and are now merged into a single tibco-cp-hawk chart. This topic outlines steps for upgrading tibco-cp-hawk chart. 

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
helm upgrade -n <control_plane_namespace> --install tibco-cp-hawk tibco-platform/tibco-cp-hawk --version='1.22.*' -f tibco-cp-hawk-values.yaml
