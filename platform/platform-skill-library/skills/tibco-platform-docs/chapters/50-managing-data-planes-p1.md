# Managing Data Planes (Part 1)

## Managing Data Planes

After you have registered data planes, you can view data plane details, add or remove resources, provision capabilities, delete data plane, manage namespaces and so on. 

Subtopics


## Viewing Data Plane Details

The Data Planes page lists the data planes registered in TIBCO Control Plane . You can use filter to view Kubernetes or Control Tower data planes. You can also change view from Grid view to stacked view from right side as highlighted in the following screenshot. 

Kubernetes data plane details page provides information about capabilities and applications deployed on a data plane. Also, you can view Data Plane configuration details such as Resources, Infrastructure Components, and service accounts. 

Control Tower data plane details page provides centralized view of bare-metal TIBCO products monitored by TIBCO Control Tower. 

To view the Data Plane details, on the Data Planes page, click a data plane card. You must have Manage Data Planes permission to view data planes details. 

The Capabilities pane lists all the capabilities provisioned on the data plane. To view capability details, click the capability card. To provision a capability, click Provision a capability . To provision a capability, you must have Manage Capabilities permission. 

The Applications pane displays the list of applications deployed on the data plane. The application list contains apps deployed using TIBCO Control Plane and auto discovered BW6 (Containers) apps. Click the application name to view application details. To deploy an application, click Deploy an App . To deploy an application, you must have Manage Applications permission. Auto discovered BW6 (Containers) apps will not be allowed any action (Example: Start, Stop, or Delete) from the UI. 

Note: The Applications pane in the data plane details page lists applications deployed in namespaces you have access. 

## Data Plane Configuration 

To view the Data Plane configuration, click Data plane Configuration in the top-right corner. Refer the following topics to know more about configuration details: 

- Viewing Infrastructure Components Status 

- Managing Resources 

- Configuring Proxy Server 

- Configuring a Custom Helm Chart Repository


## Deleting Data Planes

Deleting a data plane in TIBCO Control Plane does not delete the cluster in your cloud environment. It just deletes the data plane from the TIBCO Control Plane environment. You cannot delete a data plane if there are capabilities or apps deployed on the data plane. 

Before you begin 

- You must have Data plane Manager permission to delete a data plane. For more information, see Permissions . 

## Deleting Kubernetes Data Planes 

Procedure 
- In TIBCO Control Plane , click the Data Planes menu from the sidebar. 

- Click the vertical ellipsis icon on the Data Plane card. 

- To delete a data plane, click Delete Data Plane . The confirmation dialog opens. 

- Copy or download the commands displayed on the dialog. 

- Select the confirmation checkbox. 

- Click Delete . The data plane gets deleted from UI. 

- Run the commands which you have copied or downloaded in step 4. This is required to manually delete remaining artifacts of the data plane from your cluster. 

Example: 
helm uninstall dp-core-infrastructure -n <dataplane-namespace> 
helm uninstall dp-configure-namespace -n <dataplane-namespace>
kubectl delete ns <dataplane-namespace> 

## Deleting bare-metal Data Planes 

Deleting an bare-metal data plane does not delete TIBCO Control Tower from your environment. For more information on deleting or force deleting bare-metal data planes, see Deleting Control Tower Data Plane . 

## Force Deleting Data Planes 

There are some scenarios where you might misconfigure data planes, resulting into inconsistencies between TIBCO Control Plane and data plane and you cannot delete the data plane by using the Delete Data Plane option. In such scenarios, you can use Force Delete Data Plane option. For example, if you are unable to delete a data plane because of lost tunnel connectivity, you can use force delete. Force delete can be used irrespective of data plane status. 

Force Delete Data Plane cleans everything related to a data plane. After force delete on the Kubernetes data plane, apps, capabilities, infrastructure components, and resource instances from the data plane are deleted. You must run some cleanup commands in your cluster after force deleting the data plane from the UI. 

Before you begin 

- You must have Owner or Team Admin permission to force delete a data plane. For more information, see Permissions . 

Procedure 
- In TIBCO Control Plane , click the Data Planes menu from the sidebar. 

- Click the vertical ellipsis icon on the Data Plane card. 

- To force delete a data plane, click Force Delete Data Plane . The confirmation dialog opens. 

- Copy or download the cleanup commands displayed on the confirmation dialog. 

- Click Delete Data plane . 

- Run the commands which you have copied or downloaded in step 4. This is required to manually delete remaining artifacts of the data plane from your cluster.


## Using Tags

In TIBCO Control Plane, you can apply tags to data planes, capabilities, and apps deployed in data plane. By using tags, you can label and organize your data planes, capabilities, and apps. For example, use tags to group your apps by department or by connections to the same systems. One or more tags can be added to the same app. 

Before you begin 

- You must have Application Manager permission. For more information, refer Permissions . 

## Adding Tags 

To add or change tags use the following steps: 

Procedure 
- Navigate to the Data Plane, Capability, or App details page depending on where you want to apply tags. 

- If no tags are already applied, click +Tags , in the upper left of the page. If tags are already applied, click the tags displayed in the upper left of the page. 

- To add a new tag, enter a name in the search control, then click Create New . Tags are case-sensitive. 
- If you enter text in the search box, all matching tags are shown. This search is case-insensitive. Click a tag to add it. 
- Click the X next to a tag to remove it. 

- Click outside the dialog to save the tags. 

The same set of tags is used across your subscription. A tag is deleted when it is removed from the last app using it. 

## Applying Tags from Data Plane Details Page 

You can also apply tags from the data plane details page. 

Procedure 
- In TIBCO Control Plane, click the Data Planes menu. 

- Click Go to Data Plane to view the data plane details page. In the list of applications, the Tags column displays the tags applied to applications. 

- If no tags are already applied in the Tags column, click +Tags . If tags are already applied, click the tags displayed in the Tags column. 

- The application must be restarted before tags can be applied. Click Save tag and restart app or Apply tags next time the app is restarted . 

Note: If you click Apply tags next time the application is restarted . Apps that need restart to apply tags do not have any flag on the UI. You must be aware which apps need to be restarted.


## Configuring Proxy Server

You can use a proxy server to route your outbound requests through the proxy server. Using a proxy server helps you to increase security and privacy for your data. By default the proxy configuration is disabled. You can add, edit, or delete Proxy server configuration used by a data plane from the Proxy & Custom Certificate Secret tab on the Data plane Configuration page. 

Before you begin 

- You must have Data plane manager permission to add, edit, or delete Proxy server configuration. 

- The tunnel must be in a connected state. 

## Adding Proxy Server 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- Click Configure Proxy . 
- Specify HTTP_PROXY, HTTPS_PROXY, and optionally NO_PROXY fields. 
- Click Configure . 

You can view the Proxy configuration added. 

## Editing Proxy Server 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To edit the proxy, click the Edit icon in the right corner. 
- Update the fields and click Save . 
- Copy or download the commands displayed on the screen. You must run these commands in your Kubernetes cluster to update the Proxy. 

## Deleting Proxy Server 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To delete the proxy, click the Delete icon in the right corner. 
- Copy or download the commands displayed on the screen. You must run these commands in your Kubernetes cluster to delete the proxy.


## Updating Custom Certificate Secret

You can add, edit, or delete Custom Certificate Secret configuration used by a data plane from the Proxy & Custom Certificate Secret tab on the Data plane Configuration page. 

Before you begin 

- You must have Data plane manager permission. 

- The tunnel must be in a connected state. 

- You must have generated a Custom Certificate. For more information, see Using Custom Certificate . 

## Configuring Custom Certificate Secret 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- In the TLS Configuration section, click Configure Custom Certificate Secret . 
- Specify custom certificate name. 
- Click Save . 
- Refresh infrastructure components to apply new custom certificate secret. For more information, see Refreshing Infrastructure Components . 
- Refresh capability to apply new custom certificate secret. For more information, see Refreshing Capability . 

## Editing Custom Certificate Secret 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To edit the secret name, click the Edit icon next to TLS Configuration. 
- Update the secret name and click Update . 
- Refresh infrastructure components to apply new custom certificate secret. For more information, see Refreshing Infrastructure Components . 
- Refresh capability to apply new custom certificate secret. For more information, see Refreshing Capability . 

## Deleting Custom Certificate Secret 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To delete the custom certificate secret, click the Delete icon next to TLS Configuration. 
- Refresh infrastructure components to apply custom certificate secret changes. For more information, see Refreshing Infrastructure Components . 
- Refresh capability to apply new custom certificate secret. For more information, see Refreshing Capability .


## Updating Data Plane Connectivity Configuration

After registering a data plane, you can update its connectivity configuration without re-registering. You can toggle hybrid connectivity and switch the route resource between the built-in ingress controller and a custom ingress controller or Gateway API controller. This feature is applicable for both Kubernetes and Control Tower data planes. 

Before you begin 

- You must have Data Plane Manager permission. For more information, see Permissions . 
- If you are updating connectivity configuration after upgrading TIBCO Control Plane (for example, from 1.20 to 1.21), you must first upgrade the data plane and all capabilities provisioned on it to the latest version. Until the upgrade is complete, the hybrid connectivity toggle and the Route Resource section are disabled. 

Procedure 
- In TIBCO Control Plane , click Data Planes from the sidebar. 
- Click the data plane whose connectivity configuration you want to update. 
- In the left navigation menu, click Data Plane Connectivity . 

The Data Plane Connectivity page shows the current configuration, including the hybrid connectivity status and the route resource details with which the data plane was registered. 

Note: The route resource instance used during data plane registration is the system route resource. It is not listed under the Resources tab, which lists only resources provisioned for capability use. 

- Edit the fields you want to update. For more information about the fields, see Registering a Kubernetes Cluster . 

- Click Save . The dialog displays the Helm commands required to apply the updated configuration to your Kubernetes cluster. 
- Copy and run the generated commands in your Kubernetes cluster in the sequence shown. 

Note: Copy or download the commands before closing the dialog. You cannot retrieve them again without repeating these steps. 

- Click Done . 
- After the data plane reaches Running state, click Refresh All Capabilities on the data plane page to update all capabilities with the new connectivity configuration. 

Note: The Refresh All Capabilities button is disabled until the data plane is in Running state. Wait for the data plane to stabilize before clicking it. 

Result 
The data plane connectivity configuration is updated.


## Configuring TLS for Tunnel Destination Connections

For a data plane that uses hybrid connectivity, the tunnel ( tibtunnel ) connects to the destination endpoint on-premises. By default, tibtunnel connects to the destination over HTTP on port 80. You can configure tibtunnel to connect over TLS (HTTPS) and optionally specify a different destination port. 

You configure these options by using the tp-tibtunnel values of the dp-core-infrastructure chart. 

Before you begin 

- You must have Data Plane Manager permission. For more information, see Permissions . 
- Hybrid connectivity must be enabled for the data plane. For more information, see Registering a Kubernetes Cluster . 

## Parameters 

Specify the following parameters under tp-tibtunnel.connect in the dp-core-infrastructure chart values. 

Parameter Default Description 

connect.tls false When set to true , tibtunnel connects to the on-premises destination over TLS (HTTPS). 

connect.onPremPort Empty 
The port of the on-premises destination. If you do not specify a value, the port is derived from connect.tls : 

- 80 when connect.tls is false 
- 443 when connect.tls is true 

A value that you specify always overrides the derived port. 

## Enabling TLS 

Procedure 
- Add the following to the values of the dp-core-infrastructure chart. 
tp-tibtunnel:
connect:
tls: true # Enables TLS. The port resolves to 443.
onPremPort: "8443" # Optional. Overrides the port derived from tls. 
Remove onPremPort to use the default port for the selected protocol. 

- Upgrade the dp-core-infrastructure chart with the updated values. Alternatively, pass the value with the --set option: 
helm upgrade --install dp-core-infrastructure <chart-reference> -n <dataplane-namespace> \
--reuse-values \
--set tp-tibtunnel.connect.tls=true 
To also set the port, add --set tp-tibtunnel.connect.onPremPort=8443 . 

Note: If you use the helm command displayed on the Infrastructure Components tab, add the values to that command. For more information, see Upgrading Infrastructure Components . 

Result 
tibtunnel connects to the on-premises destination over TLS on the configured port. 

Ensure that the network allows outbound traffic from the data plane to the destination on the configured port. For more information, see List of Ports.
