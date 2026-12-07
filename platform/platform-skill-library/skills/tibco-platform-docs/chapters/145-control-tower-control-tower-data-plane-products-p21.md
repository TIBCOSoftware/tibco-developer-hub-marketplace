# Control Tower: Control Tower Data Plane: Products (Part 21)

## Managing App Nodes

# BW6: Managing App Nodes 

In TIBCO BusinessWorks™ 6 (BW6), an app node is a single runtime instance within an
app space. Use the following APIs to list, create, update, and delete app nodes, to start and
stop them, to read and change their configuration, and to manage diagnostic data and runtime
information. 

Note: The networkName query
parameter is optional in every App Node API. When the data plane has exactly one registered
BW6 agent network, the network is derived automatically. When the data plane has more than
one registered agent network, omitting networkName returns 400
together with the available choices, so supply the value explicitly in that case. 

## API for Viewing App Nodes in an App Space 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes API to list the app nodes that belong to an app space. 

Set showStatus to false to return the
app nodes without their runtime status. 

The app space name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

To list the app nodes in an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space whose app nodes are listed, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

showStatus Boolean query No Includes the runtime status of each app node in the response. Defaults to true . 

## API for Creating an App Node 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes API to create an app node inside an app space. 

Supply the app node name and HTTP port in the request body; description , httpInterface , osgiPort , and agent are optional. 

The available agents can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . Omit agent , or set it to Default , to create
the app node on the default agent. 

To create an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space in which the app node is created, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

name String body Yes The name of the app node to create. 

description String body No A description of the app node. 

httpPort Number body Yes The HTTP port on which the app node listens. 

httpInterface String body No The network interface that the app node HTTP port binds to. 

osgiPort Number body No The OSGi console port for the app node. 

agent String body No The agent on which the app node is created, which can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents ; omit the property
or set it to Default to use the default agent. 

## API for Deleting an App Node 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode} API to delete an app node from an app space. 

The app node name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes . 

Deleting an app node cannot be undone
through this API. Confirm that the app node is no longer required before you call this
API. 

To delete an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node to delete, which can be retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Updating an App Node 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode} API to update the description, HTTP port, OSGi interface, and OSGi port of an app node. 

All request body properties are optional; supply only the properties that require
change. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To update an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node to update, which can be retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

description String body No The description of the app node. 

httpPort Number body No The HTTP port on which the app node listens. 

osgiInterface String body No The network interface that the OSGi console port binds to. 

osgiPort Number body No The OSGi console port for the app node. 

## API for Starting or Stopping an App Node 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/actions/{action} API to run a lifecycle action on an app node. 

Set the {action} path parameter to start or to stop to select the lifecycle
action that is run. For stop , the optional timeToForceStop body parameter specifies the number of seconds to
wait before a forced stop is initiated; it defaults to 0 , which
forces a stop immediately. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To start or stop an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node on which the action is run, which can be retrieved
using GET .../appspaces/{appspace}/appnodes . 

action String path Yes Selects the lifecycle action that is run on the app node. One of: start , stop . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

timeToForceStop Number body No The number of seconds to wait before a forced stop is initiated. Applies only
when action is stop . Defaults
to 0 , which forces a stop immediately. 

## API for Viewing Applications on an App Node 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/applications API to list the applications that are deployed on an app node. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To list the applications on an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose applications are listed, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Updating App Node Configuration 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/config API to update the configuration of an app node. 

Supply the configuration entries in configList as name=value strings, and the HTTP port in httpPort . 

The current configuration entries can be read using GET .../appnodes/{appnode}/config/{section} . 

Note: In configList , include
the general entries whose value differs from the default together with all user-defined
entries. The org.osgi.service.http.port entry is the value that httpPort carries. 

To change the configuration of an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose configuration is updated, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

configList Array body No The configuration entries as name=value strings,
for example org.osgi.service.http.port=8090 , covering the general
entries whose value differs from the default plus all user-defined entries. 

httpPort Number body No The HTTP port, which is the value of the org.osgi.service.http.port entry. 

## API for Viewing App Node Configuration 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/config/{section} API to retrieve the configuration of an app node. 

Set the {section} path parameter to general or to user to select which set
of configuration entries is returned. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To retrieve the configuration of an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose configuration is retrieved, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

section String path Yes Selects the set of configuration entries that is returned. One of: general , user . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Deleting Collected App Node Data 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/data API to delete diagnostic data that has been collected for an app node. 

Specify the data items to delete using the paths query parameter.
Set isSelectAll to true to delete all
collected data for the app node. 

Setting isSelectAll to true deletes all collected diagnostic data for the app node and
cannot be undone through this API. 

To delete collected data for an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose collected data is deleted, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

paths String query No Comma-separated list of data item paths to delete. Use isSelectAll to delete all items. 

isSelectAll Boolean query No Set to true to delete all collected data for the
app node. Use with caution — this operation cannot be undone. 

## API for Viewing Collected App Node Data 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/data API to list the diagnostic data that has been collected for an app node. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To view collected data for an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose collected data is listed, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Collecting Diagnostic Data 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/data/collect API to collect diagnostic data for an app node. 

Specify the diagnostic categories to collect using the input body parameter as NAME:category strings, for example MyApp:thread-dump . 

The override parameter controls whether collecting new data
replaces any existing data for the same category. It defaults to true . 

Note: override defaults to true , which means that a collect call replaces any existing
diagnostic data for the same categories. Set override to false to retain existing data and collect new data
alongside it. 

To collect diagnostic data for an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node for which diagnostic data is collected, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

input Array body Yes The diagnostic categories to collect, expressed as NAME:category strings, for example MyApp:thread-dump . 

override Boolean body No When true , replaces any existing diagnostic data
for the same categories. Defaults to true . 

## API for Downloading Collected App Node Data 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/data/download API to download diagnostic data that has been collected for an app node. 

Specify the data items to download using the paths body
parameter. Set isSelectAll to true to
download all collected data for the app node. 

Collect data first using POST .../appnodes/{appnode}/data/collect before downloading. 

To download collected data for an app node, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose collected data is downloaded, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

paths Array body No Paths of the collected data items to download. Use isSelectAll to download all items. 

isSelectAll Boolean body No Set to true to download all collected data for the
app node. 

## API for Uploading a Logback Configuration File 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/logback API to upload a Logback XML configuration file to an app node. 

Send the request as multipart/form-data. The file part carries the binary content of the
Logback XML file. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To upload a Logback configuration file to an app node, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node to which the Logback configuration is uploaded,
which can be retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

file Binary formData No The Logback XML configuration file to upload, sent as multipart binary
content. 

## API for Viewing App Node Runtime Information 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes/{appnode}/runtime-info API to retrieve the runtime information of an app node. 

The response includes the runtime properties of the app node, such as its startup time,
memory usage, and thread statistics. 

The app node name can be retrieved using GET .../appspaces/{appspace}/appnodes . 

To retrieve the runtime information of an app node, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the app node, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appnode String path Yes The name of the app node whose runtime information is retrieved, which can be
retrieved using GET .../appspaces/{appspace}/appnodes . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network.
