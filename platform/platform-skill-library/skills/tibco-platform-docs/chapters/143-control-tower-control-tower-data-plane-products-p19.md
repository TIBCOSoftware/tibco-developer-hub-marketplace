# Control Tower: Control Tower Data Plane: Products (Part 19)

## Managing Domains and Machines

# BW6: Managing Domains and Machines 

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 6 (On-premise), referred
to as BW6, let you manage the domains and machines of a data plane that hosts the BW6
capability. Use the APIs in this section to list, create, delete, and back up domains, to
inspect the topology of a domain such as its agents, app nodes, application archives,
installations, and machines, and to view the machines in the data plane together with the
ports that are already in use on them. 

Note: For every operation in this section, the BW6
capability instance is resolved automatically from the data plane, and the networkName query parameter is optional. It is auto-derived when
the data plane has exactly one registered agent network. If the data plane has more than one
registered agent network and networkName is omitted, the request
returns 400 with the available choices. 

## API for Viewing Domains 

Use the GET /v1/ct/{dataPlaneId}/domains API to list the
domains in a data plane. 

Use the domain names returned by this operation as the {domain} path parameter of the domain-scoped operations in this
section. 

Use pageNumber and pageSize to page
through large result sets, and domain or nameFilter to narrow the result. 

To list the domains in a data plane, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

networkName String query No The BW6 agent network name, for example BW6Network ; it is auto-derived when the data plane has
exactly one registered agent network, and must be provided to select a specific
agent network or when the data plane has multiple registered agent
networks. 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. Defaults to asc . 

pageNumber Number query No The page number of results to return. 

pageSize Number query No The number of results to return in a page. 

domain String query No Filters the results by exact domain name. 

nameFilter String query No Filters the results by name. 

## API for Creating a Domain 

Use the POST /v1/ct/{dataPlaneId}/domains API to create
a domain in a data plane. 

Send the domain properties as an application/json request
body. 

The domain is created in the agent network identified by networkName , which is auto-derived when the data plane has exactly
one registered agent network. 

Use the name of the new domain as the {domain} path parameter
of the domain-scoped operations in this section. 

To create a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

networkName String query No The BW6 agent network name, for example BW6Network ; it is auto-derived when the data plane has
exactly one registered agent network, and must be provided to select a specific
agent network or when the data plane has multiple registered agent
networks. 

name String body Yes The name of the new domain. 

description String body No The description of the domain. 

agent String body No The agent to associate with the domain; omit this property or set it to Default to use the default agent. 

## API for Deleting a Domain 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain} API to delete a domain from a data plane. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Deleting a domain cannot be undone. Take a
backup with POST /v1/ct/{dataPlaneId}/domains/{domain}/backup before you
delete the domain. 

To delete a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain to delete. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; it is auto-derived when the data plane has
exactly one registered agent network, and must be provided to select a specific
agent network or when the data plane has multiple registered agent
networks. 

## API for Viewing Agents in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/agents API to list the
agents in a domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Combine appspace and machine to
narrow the result to the agents of a single app space on a single machine. 

Set showStatus to false to omit the
runtime status from the result. 

To list the agents in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

appspace String query No Scopes the results to an app space. 

machine String query No Scopes the results to a machine. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

showStatus Boolean query No Includes the runtime status in the result. Defaults to true . 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing App Nodes in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appnodes API to list the
app nodes in a domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Use appspace , machine , and agent together or separately to narrow the result to the app nodes
of a specific app space, machine, or agent. 

To list the app nodes in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

appspace String query No Scopes the results to an app space. 

machine String query No Scopes the results to a machine. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

agent String query No Scopes the results to an agent. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/agents . 

showStatus Boolean query No Includes the runtime status in the result. 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing Application Archives in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/archives API to list the
application archives in a domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Use path to browse the archives held in a specific folder of
the domain. 

Note: The path parameter of
this operation is a query parameter that selects the folder to browse. It is not part of the
URL path. 

To list the application archives in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

path String query No The folder path to browse. 

showStatus Boolean query No Includes the runtime status in the result. 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Backing Up a Domain 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/backup API to back up a
domain and download the backup as a zip file. 

The response streams the backup as a file, and the file name is provided in the response
headers. 

The request body is optional; when it is omitted, both noarchives and copytra take their
default value of false . 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

To back up a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain to back up. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

noarchives Boolean body No Excludes the archives from the backup. Defaults to false . 

copytra Boolean body No Includes the TRA files in the backup. Defaults to false . 

## API for Viewing Installations in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/installations API to list
the installations in a domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Use installation and machine to
narrow the result to a specific installation or to the installations on a specific
machine. 

To list the installations in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

installation String query No Scopes the results to an installation. 

machine String query No Scopes the results to a machine. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

showStatus Boolean query No Includes the runtime status in the result. Defaults to true . 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing Machines in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/machines API to list the
machines in a domain. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

This operation returns only the machines that belong to the specified domain; to list
every machine in the data plane, use GET /v1/ct/{dataPlaneId}/machines . 

To list the machines in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

domain String path Yes The name of the domain. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

nameFilter String query No Filters the results by name. 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

showStatus Boolean query No Includes the runtime status in the result. Defaults to true . 

appspace String query No Filters the results to the machines hosting a specific app space. 

## API for Viewing All Machines in a Data Plane 

Use the GET /v1/ct/{dataPlaneId}/machines API to list
all the machines in a data plane. 

The result covers the whole data plane rather than a single domain. 

Use the machine names returned by this operation as the {machine} path parameter of GET /v1/ct/{dataPlaneId}/machines/{machine}/ports . 

To list all the machines in a data plane, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network. 

showStatus Boolean query No Includes the runtime status in the result. Defaults to true . 

sortBy String query No The column to sort the results by. Defaults to name . 

sortOrder String query No The order in which the results are sorted. One of: ascending , descending .
Defaults to ascending . 

## API for Viewing Used Ports on a Machine 

Use the GET /v1/ct/{dataPlaneId}/machines/{machine}/ports API to list the
ports that are in use on a machine. 

The machine name can be retrieved using GET /v1/ct/{dataPlaneId}/machines or GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

This operation is scoped to the data plane, so you do not need to know which domain the
machine belongs to. 

To list the used ports on a machine, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane that hosts the BW6 capability. 

machine String path Yes The name of the machine. This can be retrieved using GET /v1/ct/{dataPlaneId}/machines . 

networkName String query No The BW6 agent network name, for example BW6Network ; auto-derived when the data plane has
exactly one registered agent network.
