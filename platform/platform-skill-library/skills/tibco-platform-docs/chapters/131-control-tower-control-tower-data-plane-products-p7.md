# Control Tower: Control Tower Data Plane: Products (Part 7)

## Role-Based Access Control (RBAC) for Domains in Control Tower

## Overview 

Control Tower supports Role-Based Access Control (RBAC) at the domain level within the Dataplane.
A Dataplane can contain multiple domains , and user permissions can be assigned per domain to control access and actions. 

RBAC ensures that users can either view or manage domain resources based on the roles assigned to them. 

## Domain-Level Roles 

For each domain, a user can be assigned one of the following roles: 

Role Description 

READ Grants view-only access to the domain 

WRITE Grants full management access to the domain 

## Permission Assignment Model 

Per-Domain Permissions 

- Permissions are assigned per domain under the User Management section. 

- A user may have different roles across different domains. 

Wildcard Permission (Current and Future Domains) 

In addition to per-domain assignments, Control Tower provides a wildcard permission : 

“ Current and Future Domains ” (check box) 

When selected: 

- The chosen role ( READ or WRITE ) applies to all existing domains 

- The same role is automatically applied to any domains created in the future 

This eliminates the need to manually update permissions whenever a new domain is added. 

## Effective Permission Evaluation 

When permissions are evaluated: 

- Explicit per-domain permissions take precedence 

- If no explicit permission exists for a domain, the wildcard permission (if configured) is applied 

- If neither exists, the user has no access to that domain 

## Domain Capabilities by Role 

READ Permission 

Users with READ access can: 

- View domain details 

- View applications and configurations 

- View deployment and configuration status 

Users with READ access cannot : 

- Create domains 

- Deploy applications 

- Configure or update applications 

- Perform any write or mutating operations 

All write-related actions are disabled in the UI . 

WRITE Permission 

Users with WRITE access can: 

- Create and manage domains 

- Deploy applications 

- Configure and update applications 

- Perform all domain-related operations 

WRITE includes all READ capabilities. 

## UI Behavior 

Action READ WRITE 

View domain details 

Create an application 

Deploy application 

Configure application 

Modify service instance settings 

- Disabled actions are visibly unavailable in the UI for READ users 

- Attempted API calls for unauthorized actions are rejected by backend authorization checks


## Role-Based Access Control (RBAC) for Agents in Control Tower

## Overview 

Control Tower supports Role-Based Access Control (RBAC) at the agent level within the Dataplane.
A Dataplane can contain multiple agents , and user permissions can be assigned per agent to control access and actions. 

RBAC ensures that users can either view or manage agent resources based on the roles assigned to them. 

## Agent-Level Roles 

For each agent, a user can be assigned one of the following roles: 

Role Description 

READ Grants view-only access to the agent 

WRITE Grants full management access to the agent 

## Permission Assignment Model 

Per-agent Permissions 

- Permissions are assigned per agent under the User Management section. 

- A user may have different roles across different agents. 

Wildcard Permission (Current and Future agents) 

In addition to per-agent assignments, Control Tower provides a wildcard permission : 

“ Current and Future agents ” (check box) 

When selected: 

- The chosen role ( READ or WRITE ) applies to all existing agents 

- The same role is automatically applied to any agents created in the future 

This eliminates the need to manually update permissions whenever a new agent is added. 

## Effective Permission Evaluation 

When permissions are evaluated: 

- Explicit per-agent permissions take precedence 

- If no explicit permission exists for a agent, the wildcard permission (if configured) is applied 

- If neither exists, the user has no access to that agent 

## Agent Capabilities by Role 

READ Permission 

Users with READ access can: 

- View agent details 

- View applications and configurations 

- View deployment and configuration status 

Users with READ access cannot : 

- Create agents, Appspaces, appnodes 

- Deploy applications 

- Configure or update applications 

- Perform any write or mutating operations 

All write-related actions are disabled in the UI . 

WRITE Permission 

Users with WRITE access can: 

- Create and manage agents, Appspaces, appnodes 

- Deploy applications 

- Configure and update applications 

- Perform all domain-related operations 

WRITE includes all READ capabilities. 

## UI Behavior 

Action READ WRITE 

View agent details 

Create an application 

Deploy application 

Configure application 

Delete Machines/Agents 

- Disabled actions are visibly unavailable in the UI for READ users 

- Attempted API calls for unauthorized actions are rejected by backend authorization checks


## Control Tower CI/CD APIs

## Overview 

The Control Tower CI/CD APIs provide programmatic control over TIBCO
BusinessWorks™ 5 environments that run on-premise and are connected
to TIBCO Control Plane. The API set publishes 61 operations that cover
administration domains, host machines, agents, deployed applications and
application archives, plus runtime configuration and monitoring. 

The APIs are intended for unattended use from CI/CD pipelines and from
scripts, and can also be exercised interactively through the Swagger UI Try it out control. Swagger UI is served alongside the APIs and
remains the reference for request and response bodies. 

Edition Swagger UI OpenAPI Specification 

TIBCO BusinessWorks™ 5 (BW5) https://<control-plane-host>/cp/bw5/v1/api-docs https://<control-plane-host>/cp/bw5/v1/api-docs/openapi.json 

The specification is published beside the Swagger UI page at the address
shown above, and that address is also rendered as a link under the API title
on the page itself. Download it to generate a client or to drive a pipeline
from the contract. Both addresses require the same authentication as the
APIs. 

Note: The BW5 API set is available
as a preview, as indicated by the "(preview)" label in its specification
title. The API surface may change in a future release. 

## Base URLs and Versioning 

The BW5 APIs are reached through the TIBCO Control Plane host on a
dedicated base URL. The base URL carries no version. The version segment
belongs to the operation path, so every operation begins with /v1/ct/ and is appended to the base URL. 

Edition Base URL Operation Path Prefix 

TIBCO BusinessWorks™ 5 (BW5) https://<control-plane-host>/cp/bw5 /v1/ct/ 

For example, the operation that lists domains is called as GET https://<control-plane-host>/cp/bw5/v1/ct/{dataPlaneId}/domains .
A domain-scoped operation addresses the domain below that collection, as in GET https://<control-plane-host>/cp/bw5/v1/ct/{dataPlaneId}/domains/{domain}/machines . 

## Authentication 

All operations are protected. Authenticate with an OAuth bearer token
issued by TIBCO Control Plane, and send the token on every request in the Authorization header, in the form Authorization: Bearer <token> . The BW5
specification declares exactly one security scheme, of type http with the
bearer scheme and the JWT bearer format, and applies it to every operation;
no operation declares a different scheme or opts out of it. 

To call the operations from Swagger UI, click Authorize , paste
the token, and then use Try it out . Swagger UI sends the token as Authorization: Bearer <token> on each
request. Data plane credentials are never supplied on the request: they are
resolved on the server from the bearer token and the {dataPlaneId} value in the path. 

## Common Path Parameters 

The following parameters recur throughout the BW5 API set. They are
explained once here and are not repeated for each operation in the chapters
that follow. 

- {dataPlaneId} — The data plane identifier. It appears in
the path of every BW5 operation, immediately after /v1/ct/ , and routes the request to the correct
on-premise data plane. The data-plane credential is resolved on the server
from this identifier and your bearer token. 
- {domain} — The administration domain that the operation acts
on. Most operations are scoped to a single domain: 58 of the 61 BW5
operations. A domain-scoped path always addresses the domain as a member
of the domains collection, in the form /v1/ct/{dataPlaneId}/domains/{domain}/... ,
so the literal domains segment is present even
when the operation acts on something below the domain. Retrieve the domain
names with GET /v1/ct/{dataPlaneId}/domains . 
- Data-plane-wide operations — The operations that omit {domain} act on the data plane as a whole.
For BW5 these are GET /v1/ct/{dataPlaneId}/domains , GET /v1/ct/{dataPlaneId}/applications , and GET /v1/ct/{dataPlaneId}/service-instances . 

## API Sections 

Swagger UI groups the BW5 operations into 7 sections across 61 operations.
The chapters that follow document the operations section by section. 

Section Operations Description 

Applications 36 Deployed BW5 applications and the runtime around them: list
and inspect applications, deploy and undeploy them, configure and
upgrade them, preview and apply updates, move them between folders,
manage revisions (truncate and revert), upload EAR files, and view
deployment history. The section also covers folder management,
application variables, global variable and repository instance
configuration, process archive configuration, and service instances
— listing them, reading their details, starting, stopping or killing
them, and reading or saving their configuration — together with engine
control settings and engine statistics collection. 

Monitoring 6 Runtime monitoring of BW5 service instances: list the process
starters of a service instance and enable or disable them. This
section also covers configure-monitoring of Hawk events, scoped to
the domain agent or to a process archive through the scope query parameter: list, inspect, add
or update, and delete. 

Domains 2 BW5 administration domains: list the domains on the data plane,
each with its topology and its symmetric-key encryption status, and
retrieve the license status of a domain agent. 

Installed Software 4 List the TIBCO software products installed on a BW5 domain or
agent, and add, remove, enable or disable software component
registrations through the Hawk micro-agent. 

Machines 7 BW5 host machines: list the machines in a domain, list the
software installed on an individual machine, inspect the agents and
micro-agents running on a machine, send or clear the machine's Hawk
configuration, remove machines, stop the agent service, and retrieve
TIBCO Runtime Agent version metadata for the agents in a domain. 

Plugins 3 BW5 agent plugins: list installed plugins, install a new plugin,
and delete a plugin. 

Rulebases 3 BW5 Hawk rulebases: list, add and remove monitoring rulebases at
the machine (agent) level and on individual deployed process archives.
Use the {scope} path parameter to select
the level. 

## Error Responses 

When a call fails, the operation returns the standard error object in place
of its success payload. Every BW5 operation declares this as its default
response, and Swagger UI documents the object for each operation. 

Individual operations document the status codes they can return, and those
codes are specific to the operation. Several BW5 operations declare 400 when
a required identifier is missing or cannot be resolved, 404 when the named
resource does not exist, 409 when there is nothing left to do, 501 when the
target TIBCO Runtime Agent does not implement the requested method, and 502
when the upstream Hawk request failed rather than being rejected. Check the
status codes listed for the operation you are calling rather than assuming the
codes used elsewhere in the same section. 

Note: Two BW5 operations can return
207 Multi-Status, which reports a partial success: some of the requested
changes were applied and others were not. They are the process archive
configuration save and the process starter enable or disable operation. A
pipeline that treats every 2xx status as success does not detect this, so
test for 207 explicitly and read the returned message to determine what was
not applied. 

Subtopics
