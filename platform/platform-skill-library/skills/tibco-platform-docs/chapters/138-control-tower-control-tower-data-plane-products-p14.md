# Control Tower: Control Tower Data Plane: Products (Part 14)

## Managing Machines

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 5 (On-premise) let you
inspect and manage the host machines in a BW5 administration domain and the agents that run
on them. Use these APIs to list machines, view the agents and the installed software on a
machine, send or clear the TIBCO Hawk configuration, remove machines, stop the agent service,
and retrieve TIBCO Runtime Agent (TRA) version metadata. 

## API for Removing Machines 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/machines API to remove one or more machines from a BW5 administration domain. 

The machines whose identifiers are listed in the machineIds query parameter are removed from the domain. 

The machineName query parameter names the Hawk agent that
performs the removal, while machineIds lists the machines that are
removed. 

The machines in a domain can be reviewed using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines before you
remove any of them. 

Removing a machine removes it from the
administration domain, and this chapter provides no operation that adds a machine back.
Confirm the contents of machineIds before you make the call. 

To remove machines from a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query No The name of the machine, which is its Hawk agent name, used to perform the
removal. 

machineIds String query Yes A comma-separated list of the identifiers of the machines to remove. 

## API for Viewing Machines 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/machines API to list the machines — that is, the hosts — that are known to a BW5 administration
domain, with their status, uptime, operating system version, and removability. 

The machineName query parameter is required and names the Hawk
agent that the machines are queried through. 

The machine data is retrieved by a TIBCO Hawk micro-agent query. 

To list the machines in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The name of the machine, which is its Hawk agent name, used to query the
machines in the domain. 

## API for Viewing the Agents on a Machine 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/machines/{machineName}/agents API to view the agents and micro-agents that run on a single machine in a BW5 administration
domain. 

The machine is identified by its Hawk agent name in the {machineName} path parameter. 

No request body is required. 

To view the agents on a machine, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String path Yes The name of the machine, which is its Hawk agent name. This can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

## API for Sending or Clearing the Machine Configuration 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/machines/{machineName}/config API to send or clear the TIBCO Hawk configuration for a machine in a BW5 administration
domain. 

Set action to send to push the
configuration to the machine and deploy or redeploy the agent service, or to clear to remove the configuration and undeploy the agent
service. 

The data plane and the domain travel in the path, the machine is identified by the {machineName} path parameter, and no request body is required. 

Calling this API with action set to clear removes the Hawk
configuration from the machine and undeploys its agent service. Use clear only when you intend to take the machine's agent service
down, and send the configuration again to redeploy it. 

To send or clear the configuration for a machine, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String path Yes The name of the machine, which is its Hawk agent name, to send or clear the
configuration for. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

action String query Yes The configuration action to perform, where send pushes the configuration and deploys the agent, and clear removes the configuration and undeploys the
agent. One of: send , clear . 

## API for Viewing the Software Installed on a Machine 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/machines/{machineName}/softwares API to list the TIBCO software that is installed on a single machine in a BW5 administration
domain. 

The machine is identified by its Hawk agent name in the {machineName} path parameter. 

To view the software installed on a machine, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String path Yes The name of the machine, which is its Hawk agent name. This can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

## API for Stopping the Agent Service 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/machines/agent/stop API to stop the BW5 agent service on a machine in the selected data plane and domain. 

The data plane and the domain travel in the path, and the JSON request body carries only machineName . 

The machine name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

This API stops the agent service on the
named machine. This chapter provides no operation that starts the agent service again, so
plan how the agent will be brought back before you make the call. 

To stop the agent service, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The name of the machine, which is its Hawk agent name, whose agent service is
stopped. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

## API for Viewing TRA Versions 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/metadata/tra-versions API to retrieve TIBCO Runtime Agent (TRA) version metadata for one or more agents in a BW5
administration domain. 

Supply several names in machineNames as a comma-separated list
to query more than one agent in a single call. 

To retrieve TRA version metadata, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved together with your
bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineNames String query Yes A comma-separated list of the names of the machines — that is, their Hawk
agent names — to query. These can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines .


## Managing Plug-ins

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 5 (On-premise) let you
manage the plug-in inventory of a BW5 Hawk agent. Use these APIs to list the plug-ins
installed on an agent, install a new plug-in from an archive, and remove a plug-in that is
no longer required. 

Note: Every operation in this chapter is scoped to a
single Hawk agent within an administration domain on one data plane. Supply the data plane
with {dataPlaneId} and the administration domain with {domain} in the path. The list and delete operations require the
agent's machineName as a query parameter, while the install
operation resolves machineName server-side unless you override it
in the payload. 

## API for Viewing Installed Plug-ins 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/plugins API to list the plug-ins installed on a BW5 Hawk agent. 

The agent is identified by the {domain} path parameter together
with the machineName query parameter, on the data plane identified
by {dataPlaneId} . 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Use this operation to obtain the plug-in title required by the delete operation. 

To list the plug-ins installed on an agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name whose plug-ins are being managed. 

## API for Installing a Plug-in 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/plugins API to install a plug-in on a BW5 agent by uploading a plug-in archive. 

The request is sent as multipart/form-data with two parts: payload , a JSON string carrying the optional agent selectors, and file , the plug-in archive to upload. 

The data plane and the administration domain are taken from the path, and both machineName and the target machine DNS are resolved server-side
from the domain topology, so payload needs to carry machineName only when you want to override the resolved value; DNS
is never a caller field. 

Note: There is no fileName field. The plug-in is installed under the name of the uploaded file part, so give the archive
the exact name under which the plug-in should be installed. 

To install a plug-in on an agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

payload Object formData Yes The agent selectors for the installation, sent as a JSON part that is required
even when it carries no override; it may contain machineName , the machine (Hawk agent) name, which is
resolved server-side when omitted. 

file File formData Yes The plug-in archive — for example a .zip or .car file — to upload. 

## API for Deleting a Plug-in 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/plugins/{pluginTitle} API to delete a plug-in from a BW5 agent. 

The plug-in to remove is identified by its title in the {pluginTitle} path parameter, and the agent is identified by the {domain} path parameter together with the machineName query parameter. 

The plug-in title can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/plugins . 

Deleting a plug-in removes it from the
selected agent, and this API provides no undo operation. Verify the plug-in title and the machineName before you run this operation; to restore the plug-in,
upload its archive again with POST /v1/ct/{dataPlaneId}/domains/{domain}/plugins . 

To delete a plug-in from an agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to. This can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

pluginTitle String path Yes The title of the plug-in to delete, as returned by GET /v1/ct/{dataPlaneId}/domains/{domain}/plugins . 

machineName String query Yes The machine (Hawk agent) name whose plug-ins are being managed.
