# Control Tower: Data Plane Configuration (Part 1)

## Data Plane Configuration

To view the Data Plane configuration, click Data Plane Configuration in the upper right corner of the product landing page. 

Subtopics


## Managing Domains

## Adding domains 

Perform the following steps to add domains to the Control Tower Data Plane . 

Procedure 
- To add domains to the data plane, click Add Domain , a dialog appears to specify the following information about the domains. 

Fields Description 

Domain Name 
The name of the domain. 

Transport 
The network transport used by the TIBCO Hawk domain. 

Select EMS or RV transport from the dropdown list. 

EMS Server URL (for EMS transport) The location of the EMS server. 
For example: <tcp/ssl>://<host>:<port#> 

EMS Username (for EMS transport) The username to log in to the EMS server. 

EMS Password (optional) (for EMS transport) The password for the EMS username. 

Hawk RV Service (for RV transport) The RV service instructs the Rendezvous daemon to use this RV service when it conveys the messages on this RV transport. Enter the port number of the service to be used. 

Hawk RV Network (optional) (for RV transport) The RV network instructs the Rendezvous daemon to use a specific network for all communications involving this transport. The network parameter consists of three parts separated by semicolons: network, multicast groups, and send address. 

Hawk RV Daemon (for RV transport) 

The RV daemon instructs the transport creation function about how and where to find the Rendezvous daemon and establish communication. For remote daemons, specify two parts, Remote host name (optional) : Port number. 

You must register at least one Hawk domain. For more information about these fields, see TIBCO® Operational Intelligence Hawk® RedTail documentation. 

Note: You cannot register a TLS Domain if you select RV as transport while registering the domain. 

- To register TLS Domain , click the TLS Domain toggle icon. If the TIBCO EMS server is SSL -enabled, specify the SSL connection fields for TIBCO Enterprise Message Service Transport. If you want to connect to TIBCO EMS server , you have to add the required certificates to a folder that is mounted in the Hawk Console pod. 

For more information on TIBCO Enterprise Message Service certificate requirements, see TLS Protocol . 

Note: The certificate files must be in PKCS#12 file format, as no other file formats are supported due to Java JSSE limitations. 

To find the location of the mounted folder, run the following commands on the machine where the BMDP microk8s cluster is running 

- Set your BMDP namespace name as an environment variable. This will be used in the next command: 
BMDP_NAMESPACE=<bmdp-namespace> 
- If you are using local storage, then run the below command to capture the base path of the mount: 
BMDP_STORAGE_PATH=$(kubectl get pv/$(kubectl get pvc/hawk-console-data-tp-dp-hawk-console-0 -n $BMDP_NAMESPACE -o jsonpath={.spec.volumeName}) -o jsonpath={.spec.hostPath.path}) 
If you are using NFS storage, then run the below command to capture the base path of the mount: 
BMDP_STORAGE_PATH=$(kubectl get pv/$(kubectl get pvc/hawk-console-data-tp-dp-hawk-console-0 -n $BMDP_NAMESPACE -o jsonpath={.spec.volumeName}) -o jsonpath="{.spec.csi.volumeAttributes.server}:{.spec.csi.volumeAttributes.share}/{.metadata.name}") 
- To print the location of the mounted volume: 
echo "Place EMS related certificate at $BMDP_STORAGE_PATH/hawk/emscerts/" 
Sample Output: 
~$> echo "Place EMS related certificate at $BMDP_STORAGE_PATH/hawk/emscerts/"Place an EMS-related certificate at/var/snap/microk8s/common/default-storage/hkqatest1-my-ns-hawk-consoledata-tp-dp-hawk-console-0-pvc-785e674f-2378-4435-a54e-3c4e43dcdd70/hawk/emscerts/ 

For specifying the TLS Domain information on the domain registration screen, see the following details. 

Fields Description 

EMS SSL Trusted 
The file name of the server certificate. This field is disabled if you select the Do not verify Host checkbox. 

EMS SSL Private Key (optional) The private key of the TIBCO Hawk component. 

EMS SSL Identity The digital certificate of the TIBCO Hawk components. 

EMS SSL Password 
The password to decrypt the identity file of the Hawk component. 

Note: This field is mandatory only if the EMS SSL Private Key and EMS SSL Identity are provided. 

EMS SSL Expected Host Name The name that is expected in the CN field of the server certificates. This field is disabled if you select the Do not verify Hostname checkbox. 

- Click Add Domain . 

The domains that are not successfully registered at the Hawk console can be edited if their status is disconnected. As a domain can be in a disconnected state due to some other reasons. In addition, if that domain was previously registered successfully at the Hawk console , the edit icon is not enabled for it. 

Result Once the domain is registered/added to the data plane, the domain name and domain detail are listed under the Domains tab. You can view the TIBCO ActiveMatrix BusinessWorks 5, TIBCO ActiveMatrix Adapters, and TIBCO BusinessEvents® card on the product landing page. 

## Edit domains 

Click the edit icon to edit the existing domain details and then click Update configuration . 

Note: The edit and delete/unregister are enabled only if the domains are not connected. 

## Delete domains 

Click the delete icon to delete the domain.


## Managing Agents

## Adding Agents 

Perform the following steps to add the agents to the Control Tower Data Plane . 

Procedure 
- To register the agent, click Add Agent and enter the details about the agent in the dialog. 

Fields Description 

Agent Name 
The name of the agent. 

URL 
URL should be in the http://<ip:port>/bwta format. The default port is 9091. 

Agent Description Description of the BWAgent. 

- To test the agent connection, click Test Connection . 

When the connection is successful the following message displays Connection Successful . If the connection fails, the user can see the following message Failed to establish connection . 

- Once the connection is successful, the back-end call is made to BWAdapter to fetch the network name tagged to that agent. 

- Click Register . 

Result The agent details such as the agent name, product, product version, description, and status are displayed. 

## View Agents 

Once the agent is registered, the agent list is populated with the following details under the Agents tab. 

Fields Description 

Agent Name 
The agent name along with the network name. 

Product 
BusinessWorks 6 

Product Version The same version as of TIBCO ActiveMatrix BusinessWorks™ 6 . 

Description The description added by the user. 

Status The status of the agent, it can be either Running or Disconnected. 

## If you register an agent corresponding to the same network 

If you register another agent for the existing network that is already registered, a validation check should be performed. If the network is already registered, the back end displays the error message that the network is already registered with the URL. 

## Edit Agents 

Click the edit icon, a dialog appears with the previously entered agent details. You can edit these details and click Reconnect . 

## Delete Agents 

Click the delete icon to unregister the agent.


## Installing Infrastructure Components

When a data plane connects to TIBCO Control Tower , only the baseline infrastructure components required for core functionality are provisioned automatically. Additional components such as the Hawk Console and BW Adapter are not installed unless your active capabilities require them. This approach optimizes resource utilization for a data plane. You can install any remaining components when required from the data plane configuration page. 

Before you begin 

- You must have a registered data plane. For more information, see Registering a Control Tower Data Plane . 
- You must have Data Plane Manager permission. 

Procedure 
- In TIBCO Control Tower , navigate to Data Plane configuration. 

- To install Hawk Console, click the Domains tab and the click Install Hawk Console . You can also install Hawk Console from the Messaging tab. 

- To install BW Adapter, click the Agents tab and click Install BW Adapter . 

Result 
The infrastructure component is provisioned on your data plane. 

## Uninstalling Infrastructure Components 

Each component can be uninstalled from its corresponding tab.


## Upgrading Infrastructure Components

When a new version of infrastructure components is available, you can see the Upgrade available message on the data plane card. You must do the upgrade to use the latest features. It is a best practice to have infrastructure components on the latest version to ensure that all capabilities and services are running without any issues. 

Most of the infrastructure components can be upgraded by using the TIBCO Control Plane UI, but some infrastructure components must be upgraded by running helm commands in the registered cluster. You do not lose any data in the upgrade. 

Before you begin 

- You must do a Control Plane upgrade first before upgrading data plane infrastructure components. After TIBCO Control Plane upgrade, you will see an upgrade available for data planes and capabilities. 
- You must have Data plane Manager permission. For more information, see Permissions . 
- If cluster scoped permissions are disabled for data plane, ask the cluster admin to
run cluster level commands. For more information, see Creating ClusterRole and ClusterRoleBinding . 
- You must have Helm version 3.17.0 or later installed. 

- If you have configured custom Helm repository, ensure that the latest charts from TIBCO Helm repository are available in your custom repository. 

Procedure 
- On the data plane card, click Upgrade available . Alternatively, on the data plane details page, you can see Upgrade available pop-up and button in the top pane. 

- On the Infrastructure Components tab, helm command to upgrade either of dp-configure-namespace or dp-core-infrastructure charts is displayed. Copy and run the command in your Kubernetes cluster. 

If only dp-configure-namespace is available for upgrade then helm command for dp-configure-namespace is only displayed, if dp-core-infrastructure is available for upgrade then helm upgrade command for it is displayed and if both are available for upgrade then both the commands are displayed. You must have dp-core-infrastructure chart version 1.1.8 or later to view both commands. 

- Click Upgrade now . It takes some time to upgrade the infrastructure components. 

Result 
When upgrade is successful and all components are up to date, you can see the message that 'Infrastructure components are up to date’. 

If any infrastructure component fails to upgrade, the upgrade failure message is displayed. If upgrade fails, the failed component’s helm chart is in the failed state, but no existing functionality of data plane or capability is affected. The infrastructure components are available for upgrade again.


## Configuring Proxy

You can use a proxy server to route your outbound requests. Using a proxy server helps you to increase security and privacy for your data. By default, the proxy configuration is disabled. You can add, edit, or delete the Proxy server configuration used by a data plane from the Proxy tab. 

- You must have data plane manager permission to add, edit, or delete the Proxy server configuration. 

## Adding Proxy Server 

- On the data plane page, click Data Plane configuration . 

- Click the Proxy tab. 

- Click Configure Proxy . 

- Specify HTTP_PROXY, HTTPS_PROXY, and optionally NO_PROXY fields. 

- Click Configure . You can view the Proxy configuration added. 

## Editing Proxy Server 

- On the data plane page, click Data Plane configuration . 

- Click the Proxy tab. 

- To edit the proxy, click the Edit icon in the right corner. 

- Update the fields and click Save . 

- Copy or download the commands displayed on the screen. You must run these commands in your Kubernetes cluster to update the Proxy. 

## Deleting Proxy Server 

- On the data plane page, click Data Plane configuration . 

- Click the Proxy tab. 

- To delete the proxy, click the delete icon in the right corner. 

- Copy or download the commands displayed on the screen. You must run these commands in your Kubernetes cluster to delete the proxy.


## Configuring Custom Certificate Secret

You can add, edit, or delete Custom Certificate Secret configuration used by a data plane from the Proxy & Custom Certificate Secret tab on the Data plane Configuration page. 

Before you begin 

- You must have Data plane manager permission. 

- The tunnel must be in a connected state. 

- You must have generated a Custom Certificate. For more information, see Using Custom Certificate . 


Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- In the TLS Configuration section, click Configure Custom Certificate Secret . 
- Specify custom certificate name. 
- Click Save . 
- Refresh infrastructure components to apply new custom certificate secret. For more information, see Refreshing Infrastructure Components . 

## Editing Custom Certificate Secret 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To edit the secret name, click the Edit icon next to secret name. 
- Update the secret name and click Save . 
- Refresh infrastructure components to apply new custom certificate secret. For more information, see Refreshing Infrastructure Components . 

## Deleting Custom Certificate Secret 

Procedure 
- On the data plane details page, click Data Plane configuration . 

- Click the Proxy & Custom Certificate Secret tab. 
- To delete the custom certificate secret, click the Delete icon next to secret name. 
- Refresh infrastructure components to apply custom certificate secret changes. For more information, see Refreshing Infrastructure Components .
