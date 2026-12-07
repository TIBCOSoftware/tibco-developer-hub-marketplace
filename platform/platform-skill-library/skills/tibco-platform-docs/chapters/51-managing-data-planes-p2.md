# Managing Data Planes (Part 2)

## Configuring a Custom Helm Chart Repository

TIBCO Control Plane uses the TIBCO GitHub repository to store and access Helm charts for all components. To use your own repository to store Helm charts and enable access to helm charts from your custom repository, you can configure a custom helm repository. TIBCO Control Plane supports both OCI and non-OCI repositories as custom Helm repositories. 

You can configure a custom helm repository at the global level or at the data plane level. 

Before you begin 

- You must have the following permissions: 

- To configure the custom helm repository at the global level, you must have Owner or Team Admin permission. 
- To configure the custom helm repository at the data plane level, you must have Data plane Manager permission. For more information, see Permissions . 

- Ensure that the latest Helm charts from TIBCO GitHub repository are available in your custom repository. You can use script available in the GitHub repository to synchronize charts in custom helm chart repository. 

Note: Whenever there are any chart specific changes in TIBCO repository or whenever there is new version or hotfix available, you must synchronize custom repository with TIBCO repository. 

## Configuring a Custom Helm Repository at the Global Level 

Procedure 
- In the TIBCO Control Plane UI, click Data Planes . 
- Click Global configuration in the upper-right corner. 

- Click the Helm Chart Repository tab. The Helm Chart Repository page displays the default repository and custom Helm repositories configured. 

- To add a new repository, click Add Helm Chart Repository . Specify details for the custom helm repository. 

Field Description 

Repository alias Alias to be used for the repository. 

Registry URL Helm chart repository URL. 

Repository Name of the repository. 

Username Username to access the Helm chart repository. 

Password 
Password to access the Helm chart repository. 

Custom Certificate Secret Name 
Specify secret name containing custom certificate for your custom Helm chart repository. 

This is optional. It is required if custom Helm repository is using self-signed certificate. 

For more information, see Custom Helm Repository with Custom Certificates . 

For more information on creating Kubernetes secret with custom certificate, see Using Custom Certificate . 

Set as default registry for data plane registration Set this registry as the default registry when registering a data plane. 

Apply the latest service pack or patch versions of the charts 
If selected, the latest service pack or patch versions are applied to the data plane and capabilities on refresh operation. 

For more information about Refresh, see 

- Refreshing Infrastructure Components 

- Refreshing Capability 

## Configuring a Custom Helm Repository at the Data Plane Level 

You can configure a custom helm repository at the data plane level when registering a data plane or from the Data plane Configuration page. 

Procedure 
- In TIBCO Control Plane UI, click Data Planes . 
- Click the data plane card for which you want to configure a Custom Helm Repository. 
- Click Data Plane Configuration and then navigate to the Helm Chart Repository page. 

- The default Helm chart repository configured at the global level or repository added during data plane registration is by default used for the data plane. 

- To change the default repository for the data plane, select the repository from the list. 
- To configure a new Helm chart repository at the data plane level, select Add Helm Chart Repository to this data plane . Specify the details for the repository. For more information of the fields, see the table in the preceding procedure. 

## Updating Helm Chart Repository Configuration 

You can edit or delete the Helm chart configuration. 

To edit the Helm chart repository configuration, click edit next to the repository name. After updating the data plane configuration, you must perform the Refresh operation to apply changes. For more information about Refresh, see Refreshing Infrastructure Components . 

To delete the Helm chart repository configuration, click delete next to the repository name. 

## Custom Helm Repository with Custom Certificates 

When working with a custom Helm repository that utilizes custom certificates, you have two approaches to ensure secure communication. 

Option 1: Configure your Machine to Trust Custom Certificates 

Before executing any Helm commands, the user can configure their local machine to trust the custom certificates. This typically involves adding the certificate authority (CA) to the system's trust store. The exact steps for this configuration vary depending on the operating system (macOS, Windows, Linux distributions). 

Option 2: Pass Custom Certificates with Helm Commands 

Helm provides options to directly pass custom certificates during command execution. This allows users to bypass system-wide trust configurations and specify certificates on a per-command basis. Helm supports the following flags for this purpose: 

--ca-file string : This flag is used to verify certificates of HTTPS-enabled servers using the provided CA bundle file. 

--cert-file string : This flag identifies the HTTPS client using the specified SSL certificate file. 

These flags can be used with various Helm commands to authenticate and authorize access to the custom Helm repository with custom certificates.


## Refreshing Infrastructure Components

If there are any changes in the custom Helm repository or charts, you must perform the Refresh operation to apply the latest changes to the data plane. Refresh operation re-provisions infrastructure components. 

- You change the charts in the custom repository configured. To deploy the latest chart changes on Refresh, you must select the Apply latest service pack or patch versions of the charts checkbox when configuring a custom Helm repository. 

- You change the custom helm repository configured for the data plane. 

- You link a global Helm repository to the data plane. 

- You edit the custom repository configurations such as path, username, and password. 

Before you begin You must have Data plane manager permission. 

Procedure 
- On the data plane details page, click the refresh icon next to the Helm Chart repository name. 

- On the Infrastructure components refresh page, commands to refresh are displayed. Copy and run the commands in your Kubernetes cluster in the order displayed on the page. 

- After running the commands, click Refresh . 

## Refreshing Infrastructure Components in Secondary Namespace 

Primary namespace is the namespace used when registering a data plane. You can deploy apps in other secondary namespace but this namespace must be existing and accessible by the same service account used during the data plane registration. Use the following steps to refresh infrastructure components in the secondary namespace also. 

Procedure 
- On the data plane details page, click the refresh icon next to the Helm Chart repository name. 

- On the Infrastructure components refresh page, click the Secondary Namespace tab. Commands to refresh are displayed. 

- (Optional) Click Download Secondary Namespaces button to view all secondary namespaces configured in the data plane. 

- Copy and run the commands in your Kubernetes cluster in the order displayed on the page. Alternatively, you can also download script which will run these commands. 

Note: If you have multiple secondary namespaces, only a single namespace can be refreshed by using commands displayed on UI. 
By using script, all the secondary namespaces available can be refreshed.


## Activation

Activation configuration can be used by capabilities for activation using license. A license can be generated in the TIBCO Software Downloads site at https://www.tibco.com/downloads . For more information, see the TIBCO Activation Service documentation . 

Before you begin 

- You must have the following permissions: 

- To configure the activation at the global level, you must have Owner or Team Admin permission. 
- To configure the activation at the data plane level, you must have Data plane Manager permission. For more information, see Permissions . 

There are two options for activation configuration. Only one of the two ways can be selected at a time. 

- In-Product Activation (local activation) : Upload your license file to the system. For generating a License file, see TIBCO Activation Service documentation . 

- TIBCO Activation Service (remote activation): The URL for your TIBCO Activation Service instance can be found in the TIBCO Activation Service documentation . 

## Configuring Activation at the Global Level 

Procedure 
- In the TIBCO Control Plane UI, click Data Planes . 
- Click Global configuration in the upper-right corner. 

- Click the Activation tab. You can do the Activation configuration in one of the following ways: 

- In-Product Activation (local activation) : Upload your license file to the system. 

- TIBCO Activation Service (remote activation): You can add activation URL, edit or delete the existing URL. 

After a license file is uploaded, the UI displays the file details, including the file name, customer name, expiration date, and product list. For licenses expiring within 90, 30, or 7 days, a notification appears on the global level and in the side navigation bar. These notifications clearly indicate how many days remain until expiration and redirect the user to the file details page upon clicking View details . 

Note: Refresh or upgrade the capabilities on the data plane to apply any updates to the TIBCO activation server license configuration. 

Note: You must redeploy BW6, BW5, and Flogo container applications whenever you switch the activation configuration between In-Product Activation and the TIBCO Activation Service. 

## Configuring Activation At the Data Plane Level 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Activation tab. 
- You can do the Activation configuration in one of the following ways: 

- In-Product Activation (local activation) : Upload your license file to the system. You can also use license file configured at the Global level by clicking Use Global License File button. 

- TIBCO Activation Service (remote activation): You can add activation URL, edit or delete the existing URL. If you do not want to configure Activation URL at the data plane level, you can use Activation URL configured in the global configuration and can unlink when required. You can also use activation URL configured at the Global level by clicking Switch to Global link. 

When configuring Activation URL, you must consider the following points: 

- You can add only one activation URL, both at global and data plane level. 

- You cannot delete the activation URL from global level if any data plane is linked to that activation URL. 

- To ensure the latest changes are reflected, you must refresh the capability if there are any updates to activation URL details, or if an activation URL is linked, unlinked, or switched.


## Customizing Recipe Configuration for Kubernetes Data Planes

You can customize key resources such as CPU, memory, and storage for infrastructure
components on your Kubernetes and Control Tower data planes. A YAML editor appears on the data
plane configuration page, allowing you to override the default resource values. 

Some infrastructure components are available for customization only when the related capability is present in the data plane, for example, Integration Core and Messaging core. 

Before you begin 

- You must have a registered data plane. For more information, see Registering a Kubernetes Cluster . 
- You must have Data Plane Manager permission. For more information, see Permissions . 

Procedure 
- In TIBCO Control Plane , navigate to
your data plane configuration. 

- Click Recipe Customization tab and select the
infrastructure component you want to customize. 

- A YAML editor displays
the default values. Review the values and edit as needed. 

- Click Save . 

Result 
The infrastructure component is provisioned with your custom resource values.
The values you entered override the component's built-in defaults in the concrete
recipe. 

Your custom values persist and are retained when you upgrade the Control Plane or the data plane. 

## Resetting to Default Values 

To discard your customizations and return to the default values of an infrastructure component, select the component on the Recipe Customization tab, click Reset to Default , and then click Save . 

## Limitations for Integration Core (Artifact Manager) 

The following constraints come from how Kubernetes handles persistent storage, not from the customization feature itself. You can set all of these values in the YAML editor, but whether they take effect depends on the storage class configured for the Artifact Manager volume. 

Scaling replicas requires EFS-backed storage 

You can increase replicaCount and autoscaling above 1 only when the Artifact Manager volume is backed by Amazon EFS ( efs-sc ). 

With an EBS-backed storage class such as gp2 or ebs-gp3 , the volume is attached to a single node at a time. A second replica scheduled onto a different node stays in the Pending state with the following error: 
Multi-Attach error for volume "pvc-<id>"
Volume is already used by pod(s) artifactmanager-<hash> 
Pod scheduling is not deterministic. A scale-up can occasionally succeed when both pods happen to land on the same node, so this is not a reliable configuration even when it appears to work. Enabling autoscaling against an EBS-backed volume has no useful effect, because any scale-up beyond one replica is subject to the same failure. 

Note: On EBS-backed storage, leave replicaCount at 1 and do not enable autoscaling. 

Increasing PVC size requires volume expansion on the storage class 

You can increase the size of the Artifact Manager PVC only if its storage class has allowVolumeExpansion: true . Otherwise, the update is rejected with an error similar to the following: 
persistentvolumeclaims "artifactmanager-integration" is forbidden:
only dynamically provisioned pvc can be resized and the storageclass
that provisions the pvc must support resize 
Before you resize, run the following command: 
kubectl get sc <storage-class> -o jsonpath='{.allowVolumeExpansion}{"\n"}' 
If the command returns false or nothing, enable volume expansion on the storage class before you apply the customization. 

Storage capacity can be increased but not reduced 

Kubernetes does not support shrinking a PersistentVolumeClaim. After you increase the Artifact Manager storage, you cannot lower it again. For example, changing the size from 20Gi to 30Gi and then back to 20Gi fails with an error similar to the following: 
Failed to apply customization to the capability in
"artifactmanager-integration" with kind PersistentVolumeClaim:
PersistentVolumeClaim "artifactmanager-integration" is invalid:
spec.resources.requests.storage: Forbidden: field can not be less than previous value
