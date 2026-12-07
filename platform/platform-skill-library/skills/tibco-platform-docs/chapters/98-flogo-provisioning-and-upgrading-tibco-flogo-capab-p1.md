# Flogo: Provisioning and Upgrading TIBCO Flogo Capability (Part 1)

## Provisioning and Upgrading TIBCO Flogo Capability

TIBCO Flogo® (formerly known as TIBCO Flogo® Enterprise) enables AI orchestration and intelligent automation through a visual flow designer integrated into Visual Studio Code.
Built on a high-performance Go (Golang) engine, it delivers superior runtime efficiency, an ultra-light memory footprint, fast startup, and low-latency processing across edge, cloud, serverless, and on-premises environments.
With its AI-ready architecture and powerful set of connectors, Flogo® transforms enterprise data into intelligent, event-driven, AI-ready workflows. 

By provisioning the TIBCO Flogo® capability, you can deploy, manage, and monitor TIBCO Flogo applications using the TIBCO® Control Plane . 

For more information, see TIBCO Flogo® documentation and TIBCO Flogo® Extension for Visual Studio Code documentation . 

## Building Flogo Applications in a Data Plane 

Each time you trigger an application build, the Flogo capability creates a separate Kubernetes job in the data plane to perform the build. The build job allocates resources independently of the flogoprovisioner pod, allowing multiple builds to run in parallel without competing for the provisioner's resources. The build job is removed after the build completes. 

Build execution is internal to the data plane. There is no change in how you trigger a build or in the resulting application image. 

### Configuring Resources for the Build Job 

You can configure the resources and time limits for the build job. If the capability was provisioned from the Control Plane, set the parameters in the capability YAML file used to provision the capability. If the capability was installed using the Flogo Helm chart, set the parameters in the chart's values.yaml file. 

CPU values use Kubernetes CPU units, such as 2000m for two cores. Memory values use Kubernetes memory units, such as 1.5Gi . 

Parameter Description 

FLOGO_APP_BUILD_CPU_REQUEST CPU reserved for the build job. The job is scheduled only on a node that can satisfy this request, so it also determines how many builds can run in parallel on the available worker nodes. 

FLOGO_APP_BUILD_CPU_LIMIT Maximum CPU the build job can consume. Leave this empty for no upper limit, allowing the job to use available CPU on the node. 

FLOGO_APP_BUILD_MEMORY_REQUEST Memory reserved for the build job. Increase this value for large applications that fail to build or are evicted because of insufficient memory. 

FLOGO_APP_BUILD_MEMORY_LIMIT Maximum memory the build job can consume. Leave this empty for no upper limit. If the build exceeds a configured limit, Kubernetes terminates the job and the build fails. 

FLOGO_APP_BUILD_TIMEOUT_SECONDS Maximum time, in seconds, that a build job can run after it starts. If the build does not complete within this period, the job is terminated and the build is marked as failed. 

FLOGO_APP_BUILD_MAX_QUEUED_SECONDS Maximum time, in seconds, that a build job can remain queued while waiting to be scheduled. If the job is not scheduled within this period, the build fails. 

Note: If you do not set these parameters, the default values shipped with the release are used. Setting resource requests too high can prevent build jobs from being scheduled. Setting resource limits or timeouts too low can cause builds of large applications to fail. 

Before you begin 

- Ensure that the Nginx Ingress Controller is deployed with a valid domain name. For more information, see Ingress Controller . 
- Create a data plane by following the registration steps. For more information, see Registering a Data Plane . 

## Provisioning TIBCO Flogo Capability 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, click Provision a capability . 

- On the Provision TIBCO Flogo® card, click Start . 

- Select the required Storage Class and Ingress Controller to provision the capability. 

- If there are no existing storage resources, you can add a storage resource. For more information, see Managing Resources . 

- Click Next . 

- Enter the path prefix in the Path Prefix text box for the ingress resource used to provision public APIs. 

- (Optional) To disable the fluentbit sidecar deployment for the Flogo applications, turn off the Deployment of fluentbit sidecar for Application logs toggle. By default, this toggle is turned on. 

- (Optional) To add custom Fluent Bit configuration, refer to Configuring Fluent Bit for TIBCO Flogo in a Dataplane . 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Next . 

- On the Provsion Capability tab, you can optionally customize the recipe configuration to adjust the provisioning settings for your Flogo capability. Any changes you make in this section will override the default values when the capability is provisioned. This allows you to fine-tune resource allocations or other provisioning parameters based on your environment's specific requirements. 

- Click Provision Flogo Version . 

It takes some time to provision the capability. 

Result The Capability card is added to Data Plane . When the capability is successfully provisioned, the card displays the Success icon. 

## Upgrading TIBCO Flogo Capability 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- On the TIBCO Flogo® Capability card, click Upgrade Capability . 

- Verify that the required Storage Class and Ingress Controller are selected. 

- If there are no existing storage resources, you can add a storage resource. For more information, see Managing Resources . 

- Click Next . 

- Review the Path Prefix in the text box for the ingress resource used to provision public APIs. 

Note: Path Prefix is read-only and cannot be modified at this step. 

- Review the Deployment of fluentbit sidecar for Application logs toggle settings for TIBCO Flogo Edition applications. 

- The toggle reflects the setting from when the capability was provisioned. You can modify the toggle settings at this step if needed. 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Upgrade Capability . 

The capability is upgraded. 

What to do next After the capability is provisioned or upgraded, you can start deploying your apps. 

Subtopics


## Updating TIBCO Flogo Capability Configuration

To update the fluentbit sidecar deployment preference for Flogo applications after the capability has been provisioned, use the Update Configuration option. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, click FLOGO capability. 

- On the TIBCO Flogo® capability page, click the Update Configuration link at the upper-right corner. 

- On the Provisioning TIBCO Flogo® Capability page: 

- Storage Class section : Review the configured Storage Class information. This section is read-only and cannot be modified using the Update Configuration option. 

- Ingress Controller section : 

- Review the list of available ingress controllers. 

- You can either: 

- Select an existing ingress controller from the list, or 

- Click Add Ingress Controller , configure the required fields, and click Add to create and add a new ingress controller to the selection list. 

- Click Next . 

- Review and, if necessary, edit the Path Prefix in the text box for the ingress resource used to provision public APIs. 

- Review the Deployment of fluentbit sidecar for Application logs toggle settings for TIBCO Flogo applications. 

- The toggle reflects the deployment preference set during the initial provisioning or the last upgrade. You can update the toggle settings at this step. 

- (Optional) To add or modify custom Fluent Bit configuration, refer to Configuring Fluent Bit for TIBCO Flogo in a Dataplane . 

- Select the I have read and accepted the TIBCO End User Agreement (EUA) checkbox to accept the End-User Agreement. 

- Click Next . 

- On the Update Configuration tab, you can customize the recipe configuration to adjust the update settings for your Flogo capability. Any changes you make in this section will override the default values when the capability is updated. This allows you to fine-tune resource allocations or other update parameters based on your environment's specific requirements. 

- Click Update Configuration . 

Result 

- The Flogo provisioner is successfully updated with the selected ingress controller. 

- The Fluentbit sidecar deployment preference is updated successfully.


## Configuring app-init Init Container Resources

Capability managers can configure CPU and memory resource requests and limits for the app-init init container at the Flogo provisioner level. This provides centralized, persistent control over app-init resources for all Flogo applications deployed by that provisioner, and eliminates the need for manual kubectl edits that are overwritten on every provisioner reconcile cycle. 

Without this configuration, app-init resource values are fixed at defaults and cannot be customized through the provisioner. In environments with heavier workloads, strict QoS requirements, or during cloud provider maintenance events such as EKS node upgrades, this can lead to OOMKilled or CrashLoopBackOff failures on the app-init container. 

Before you begin 

- Ensure you have capability managers-level access to manage the Flogo capability in your data plane. 
- Ensure you have access to the flogoprovisioner Helm chart values for your environment. 

## Configuration Keys 

The following configuration keys are available in the flogoprovisioner Helm chart values under the config: section. 

Configuration Key Description Default Value 

APP_INIT_CPU_REQUEST CPU request for the app-init init container. 100m 

APP_INIT_MEMORY_REQUEST Memory request for the app-init init container. 100Mi 

APP_INIT_CPU_LIMIT CPU limit for the app-init init container. 200m 

APP_INIT_MEMORY_LIMIT Memory limit for the app-init init container. 400Mi 

## Setting app-init Resources During Provisioning 

To configure custom app-init container resources, set the values in the flogoprovisioner Helm chart's config: section during initial provisioning of the Flogo capability. For instructions on provisioning the capability, see Provisioning and Upgrading TIBCO Flogo Capability . 

The following example shows a config: section with custom app-init resource values: 
config:
APP_INIT_CPU_REQUEST: "250m"
APP_INIT_MEMORY_REQUEST: "256Mi"
APP_INIT_CPU_LIMIT: "500m"
APP_INIT_MEMORY_LIMIT: "512Mi" 
Result The Flogo capability is provisioned with the configured app-init resource values. All Flogo application deployments managed by this provisioner use the specified CPU and memory values for the app-init init container. 

## Updating app-init Resources After Provisioning 

To update the app-init container resource configuration after the Flogo capability is already provisioned, update the same APP_INIT_* keys in the flogoprovisioner Helm chart values and perform a capability update (Helm upgrade). For instructions on updating the capability, see Updating TIBCO Flogo Capability Configuration . 

Result 

- The flogoprovisioner pod restarts with the updated configuration. 
- All subsequent Flogo application deployments use the updated app-init resource values. 
- Existing deployed applications pick up the new values on the next reconcile cycle — that is, on the next application start, stop, or redeploy. 

## Partial Overrides 

You do not need to set all four configuration keys. If only a subset of APP_INIT_* keys are configured, the specified values are applied and any unset keys fall back to their defaults: 

- Requests: CPU 100m , Memory 100Mi 
- Limits: CPU 200m , Memory 400Mi 

For example, to override only the memory limit while keeping all other values at their defaults: 
config:
APP_INIT_MEMORY_LIMIT: "1Gi" 
Note: When no APP_INIT_* override values are configured, the app-init container uses the default resource values and existing deployments are completely unaffected. 

## Verifying the Configuration 

To verify that the configured resource values are applied to a deployed Flogo application's init container, run the following command: 
kubectl get pod <pod-name> -o jsonpath='{.spec.initContainers[?(@.name=="app-init")].resources}' 
The output reflects the configured override values, or the defaults if no overrides are set. 

What to do next Provision the Flogo Capability or Update the Flogo Capability Configuration to apply the configured values.


## Provisioning Flogo and Connectors

You can provision Flogo runtime and its supported connectors for the specified version on a given Data Plane . 

Before you begin Ensure that you have a registered Data Plane in your Control Plane . For more information, see Registering a Data Plane . 

Procedure 
- In TIBCO Control Plane , click Data Planes from the left navigation. 

- On the Data Plane card of your choice, click Go to Data Plane . 

- In the Capabilities section, select the FLOGO capability. 

- In the Available TIBCO Flogo & Connectors on this data plane section, click Provision Flogo & Connectors . 

- Select the Flogo version from the Select Flogo Version to Provision dropdown. 
- Select the connectors to be provisioned from the Select one or more Connectors to Provision section. 

- To find a specific connector, enter its name in the Search field. 

- To select or deselect all connectors, use the Select All or Unselect All checkboxes. 

Note: 

- If you select the Select All checkbox, the Next button is disabled if some connectors are already provisioned. To enable the Next button, unselect the already provisioned connectors. 

- If a connector version is already provisioned, it appears grayed out in the dropdown and unavailable for selection. 

- Click Next . 

Result After the Flogo version and the connectors are provisioned successfully, you can see them on the Flogo capabilities page. 

What to do next After successful provisioning of Flogo and the connectors, you can start deploying your apps. 

Subtopics
