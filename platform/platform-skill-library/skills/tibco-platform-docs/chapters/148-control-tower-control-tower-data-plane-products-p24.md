# Control Tower: Control Tower Data Plane: Products (Part 24)

## Registering an EMS Server in a Control Tower Data Plane

Before you begin 

- Ask your Team admin to assign you the data plane Manager permission. 

- HawkConsole must be installed on the data plane. 

Procedure 
- On the TIBCO Control Plane home page, in the left navigation pane, click Data Planes . 

- On the data planes page, navigate to the desired data plane card and click Go to Data Plane . 

- Perform one of the following steps: 

- For an unconfigured data plane, click Configure and then click Messaging in the left navigation pane. 

- For a configured data plane, click the Messaging card. 

- Click Register New Instances . 

## Registering EMS Servers 

This is also known as YAML-based registration, where you can register multiple servers at a time. 

- Click Upload YAML to upload a pre-prepared YAML file or edit the YAML directly in the text box using the displayed sample as a guide. 

Note: It is not recommended to register more than 50 servers. If you try to register more than 50 servers, registration might take a bit of time to complete, during which time, existing data plane servers might show as unavailable. 

- Entries for an EMS server in the severGroups list have the following fields: 

Field Name 
Description 

groupName 

Normally, for reliability purposes, EMS servers are deployed as multiple processes on multiple host machines, so that if one is down, another can take over. This collection is referred to as a "server group" and is generally identified in the EMS configuration with the property "server name". In the context of a Platform data plane server group registration, these names are used to identify a specific server group and must be unique. They are not required to match the EMS configuration "server name" property, although assuming they pass the uniqueness test, that would be recommended to simplify things like route administration. 

description 

Information to help EMS Dashboard users identify this specific server group. 

clientUrl 

A comma-separated list of host-port URLs like those used for an EMS client "FT URL" property (for example, tcp://abc.xyz:1234 , tcp://abc.xyz:1235 ). 

Note: In the case of an FTL-store based EMS server group, all three listen host-ports should be included so that administration and monitoring can report on the health of all three instances. 

monitorUrl 

Monitoring and metrics functionality of the EMS Dashboard requires that your EMS server configuration be updated to support monitor listen ports if they are not already present. This allows the Control Plane to monitor health and collect metrics for display in the dashboard. Like the Client URLs, it should include a host-port specification for members of the group, including the standby-only member if using FTL stores (for example, http://host1.xyz:1234 , http://host2.xyz:1235 , http://host3.xyz:1234 ). 

registrationUser 

Administrator username to be used during the registration process. This user/password information is not stored and is just used during the EMS registration configuration updates. During Dashboard configuration updates, a new data plane gems viewer user and password is generated if the associated Kubernetes secret does not exist. The EMS server is then updated to add a new view group, and the data plane viewer username is added to that group for dashboard access. This also applies to an administrator user and group if the Kubernetes secret includes it as well. 

You may choose not to provide a registrationUser. When omitted, the registration process validates that the users and groups defined in the Kubernetes secret already exist on the EMS server and have the required permissions. This prevents registration from making any changes to the EMS server configuration. 

Note: Changing permissions or removing the users and groups created or validated during registration significantly impairs dashboard functionality. 

registrationPass 

Password for the registration user. 

clientMtls 
certificate 
The client certificate supplied by your EMS administrator. This information should be the same as your EMS client applications use when connecting to this EMS server group. 

privateKey 
The associated client private key supplied by your EMS administrator. 

pkPassword 
The password if your client private key is encrypted. 

trusted 
The comma-separated list of trusted certificates if your server is using self-signed certificates. 

monitorMtls 
certificate 
The client certificate supplied by your EMS administrator. This information should be the same as your EMS client applications use when connecting to this EMS server group. 

privateKey 
The associated client private key supplied by your EMS administrator. 

pkPassword 
The password if your client private key is encrypted. 

trusted 
The comma-separated list of trusted certificates if your server is using self-signed certificates. 

Note: Certificate information requires that the actual certificate files have been copied to the data plane Control Tower machine prior to registration. These are only required if the EMS server configuration has the specific ssl_require_client_cert property set to true. If it is not set to true, the message gateway does not require client certificate files to be uploaded. 

Note: It is common for the monitoring listen to not require mTLS even if the client URL does. 

- After uploading, assuming the YAML syntax is valid, click Validate to perform validation for an individual server or click Validate All to perform a bulk validation for all the servers. 

- After successful validation, click Register <N> validated servers . 

- After all the in-progress registrations are complete, click Done to complete the registration. 

After registration, you can see each server group has one of the following health indicators: 

- A green check ( ) means that all service instances are available and performing normally. 

- A yellow warning ( ) means that all messaging services are fully available, but some server instances or functionality is degraded. 

- A red cross ( ) means that messaging services are not available. 

## Advanced Considerations 

A credentials file secret named tp-msggw-ems-credentials is created for a control-tower data plane during installation of Messaging. This secret can be updated with EMS user name/password information to use for control plane access. 

## Unregistering a Server 

To delete the Control Plane server registration, use the three-dots menu and click Delete . 

Note: Deleting the server just stops the message gateway from monitoring and administering the EMS server group. The active server configuration is not changed, so this action has no impact on the running EMS server group.
