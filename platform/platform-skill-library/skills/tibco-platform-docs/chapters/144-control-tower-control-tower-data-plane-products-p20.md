# Control Tower: Control Tower Data Plane: Products (Part 20)

## Managing BW Agents

# BW6: Managing BW Agents 

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 6 (BW6) On-premise let
you inspect and maintain the BW agents that are registered in a data plane. Use the following
APIs to list the agents, view the app nodes and configuration of an agent, refresh an agent,
and remove an agent. 

Note: In every operation in this chapter, the BW6
capability instance is resolved automatically from the data plane, so no instance identifier
is required. The networkName query parameter is also optional and
is derived automatically when the data plane has exactly one registered agent network. If the
data plane has more than one registered agent network, supply networkName , because omitting it returns 400 with the available
choices. 

## API for Viewing BW Agents 

Use the GET /v1/ct/{dataPlaneId}/bwagents API to list
all the BW agents in a data plane. 

The call lists all the agents in the specified data plane. When the data plane has more
than one registered agent network, use networkName to select the
agent network whose agents are listed. 

Use showStatus to include runtime status in the result, and use sortBy and sortOrder to control the
order of the listed agents. 

Use the agent names returned by this API as the {agent} value in the other operations in this chapter. 

To list the BW agents in a data plane, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

networkName String query No The BW6 agent network name, for example BW6Network ; omit it when the data plane has exactly
one registered agent network, and supply it to select a specific agent
network. 

showStatus Boolean query No Set to true to include runtime status in the
result. Defaults to true . 

sortBy String query No The column to sort the result by. Defaults to name . 

sortOrder String query No The order in which the result is sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing the App Nodes of a BW Agent 

Use the GET /v1/ct/{dataPlaneId}/bwagents/{agent}/appnodes API to list the
app nodes that belong to a BW agent. 

The agent name can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

Use showStatus to include runtime status in the result, and use sortBy and sortOrder to control the
order of the listed app nodes. 

To list the app nodes of a BW agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

agent String path Yes The name of the BW agent whose app nodes are listed. This can be retrieved
using GET /v1/ct/{dataPlaneId}/bwagents . 

networkName String query No The BW6 agent network name, for example BW6Network ; omit it when the data plane has exactly
one registered agent network, and supply it to select a specific agent
network. 

showStatus Boolean query No Set to true to include runtime status in the
result. 

sortBy String query No The column to sort the result by. Defaults to name . 

sortOrder String query No The order in which the result is sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing the Configuration of a BW Agent 

Use the GET /v1/ct/{dataPlaneId}/bwagents/{agent}/configs API to retrieve the
configuration of a BW agent. 

The call reads the configuration of the specified agent and changes nothing. 

The agent name can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

To retrieve the configuration of a BW agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

agent String path Yes The name of the BW agent whose configuration is retrieved. This can be
retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

networkName String query No The BW6 agent network name, for example BW6Network ; omit it when the data plane has exactly
one registered agent network, and supply it to select a specific agent
network. 

## API for Refreshing a BW Agent 

Use the POST /v1/ct/{dataPlaneId}/bwagents/{agent}/refresh API to refresh a BW
agent. 

The operation takes no request body. 

The agent name can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

To refresh a BW agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

agent String path Yes The name of the BW agent to refresh. This can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

networkName String query No The BW6 agent network name, for example BW6Network ; omit it when the data plane has exactly
one registered agent network, and supply it to select a specific agent
network. 

## API for Removing a BW Agent 

Use the DELETE /v1/ct/{dataPlaneId}/bwagents/{agent} API to remove a BW agent
from the data plane. 

The agent name can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

The operation takes no request body. 

This operation is destructive. After the
agent is removed, it is no longer returned by GET /v1/ct/{dataPlaneId}/bwagents and can no longer be used as
the {agent} value in the other operations in this chapter. 

To remove a BW agent, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

agent String path Yes The name of the BW agent to remove. This can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

networkName String query No The BW6 agent network name, for example BW6Network ; omit it when the data plane has exactly
one registered agent network, and supply it to select a specific agent
network.


## Managing App Spaces

# BW6: Managing App Spaces 

In TIBCO BusinessWorks™ 6 (BW6), an app space is the logical grouping of app nodes
that runs your applications inside a domain. Use the following APIs to list, create, update,
and delete app spaces, to start and stop them, and to read and change their
configuration. 

Note: The networkName query
parameter is optional in every App Space API. When the data plane has exactly one registered
BW6 agent network, the network is derived automatically. When the data plane has more than
one registered agent network, omitting networkName returns 400
together with the available choices, so supply the value explicitly in that case. 

## API for Viewing App Spaces 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces API to list the
app spaces that are defined in a BW6 domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Set showStatus to false to return the
app spaces without their runtime status. 

To list the app spaces in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain whose app spaces are listed, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

showStatus Boolean query No Includes the runtime status of each app space in the response. Defaults to true . 

## API for Creating an App Space 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces API to create an
app space in a BW6 domain. 

Supply the app space name in the request body; description , minNodes , and agent are optional. 

Omit agent , or set it to Default , to create the app space on the default agent. The
available agents can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents . 

To create an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain in which the app space is created, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

name String body Yes The name of the app space to create. 

description String body No A description of the app space. 

minNodes Number body No The minimum number of app nodes for the app space. 

agent String body No The agent on which the app space is created, which can be retrieved using GET /v1/ct/{dataPlaneId}/bwagents ; omit the property
or set it to Default to use the default agent. 

## API for Deleting an App Space 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace} API to
delete an app space from a BW6 domain. 

The app space name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

Deleting an app space cannot be undone
through this API. Confirm that the app space is no longer required before you call this
API. 

To delete an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space to delete, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Updating an App Space 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace} API to
update the description and the minimum number of app nodes of an app space. 

The app space is identified by the {appspace} path parameter,
and both request body properties are optional. 

To change the configuration entries of the app space, use PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/config instead. 

To update an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space to update, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

description String body No The description of the app space. 

minNodes Number body No The minimum number of app nodes for the app space. 

## API for Starting or Stopping an App Space 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/actions/{action} API to run a lifecycle action on an app space. 

Set the {action} path parameter to start or to stop to select the lifecycle
action that is run. 

The app space name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

To start or stop an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space on which the action is run, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

action String path Yes Selects the lifecycle action that is run on the app space. One of: start , stop . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Updating App Space Configuration 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/config API to update the configuration of an app space. 

Supply the configuration entries in configList as name=value strings, and the HTTP port in httpPort . 

The current configuration entries can be read using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/config/{section} . 

Note: In configList , include
the general entries whose value differs from the default together with all user-defined
entries. The org.osgi.service.http.port entry is the value that httpPort carries. 

To change the configuration of an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space whose configuration is updated, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

configList Array body No The configuration entries as name=value strings,
for example org.osgi.service.http.port=8090 , covering the general
entries whose value differs from the default plus all user-defined entries. 

httpPort Number body No The HTTP port, which is the value of the org.osgi.service.http.port entry. 

## API for Viewing App Space Configuration 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/config/{section} API to retrieve the configuration of an app space. 

Set the {section} path parameter to general or to user to select which set
of configuration entries is returned. 

The app space name can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

To retrieve the configuration of an app space, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
running. 

domain String path Yes The name of the domain that contains the app space, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space whose configuration is retrieved, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

section String path Yes Selects the set of configuration entries that is returned. One of: general , user . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network.
