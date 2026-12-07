# Control Tower: Control Tower Data Plane: Products (Part 8)

## Accessing the API Documentation with Swagger UI

## Overview 

TIBCO BusinessWorks™ 5 (BW5) publishes its Control Tower on-premises REST APIs
as an interactive Swagger UI page. The page is served by the BusinessWorks web server
and is reached through the Control Plane API gateway. Use it to browse the available
operations, read the parameter reference for each one, and run requests against your
environment. Every operation is published under the /v1/ct path and is scoped to a data plane, so each one takes a dataPlaneId value. 

## Prerequisite 

Generate a user-level OAuth access token in Control Plane and copy its value. For
the steps, see the Control Plane documentation on generating OAuth tokens. 

Note: The token value is shown only at the
time of generation and cannot be retrieved afterwards. Copy it immediately. If the
value is lost, generate a new token. 

## Procedure 

- Open a browser and go to https://<control-plane-host>/cp/bw5/v1/api-docs .
Replace <control-plane-host> with the host name of
your Control Plane. The BW5 capability page does not include an API Docs button,
so enter the address directly. 
- Sign in to Control Plane if you are prompted to do so. The page is protected
by the Control Plane gateway, which rejects an unauthenticated request. 
- Click Authorize . 
- Paste the OAuth access token into the Value field, click Authorize , and then close the dialog. Swagger UI sends the token as an Authorization: Bearer header with every request that
you run from the page. All operations use this single bearer scheme. 
- (Optional) To view the OpenAPI specification that backs the page, click the
specification link displayed under the API title, or append /openapi.json to the page address — for example, https://<control-plane-host>/cp/bw5/v1/api-docs/openapi.json .
The specification is protected by the same authentication as the page. 

## Result 

Swagger UI opens with the API title at the top of the page, followed by the
operations grouped by tag. The BW5 page lists 61 operations in 7 groups. Expand an
operation to see its description, its path, query, and body parameters, and the
responses that it returns. The authorization that you entered is retained when you
reload the page in the same browser. 

### BW5 Operation Groups 

Tag Operations Description 

Applications 36 Deployed BW5 applications: list and inspect, deploy and undeploy,
configure, upgrade, move between folders, manage revisions (truncate and
revert), upload EAR files, and view deployment history. 

Monitoring 6 Runtime monitoring of BW5 service instances: list the process starters
of a service instance and enable or disable them. Also includes
configure-monitoring of TIBCO Hawk events, scoped to a domain agent or a
process archive with the scope query parameter:
list, inspect, add or update, and delete. 

Domains 2 BW5 administration domains: list domains and inspect domain-level
details and security. 

Installed Software 4 TIBCO software products installed on a BW5 domain or agent: list them,
and add, remove, enable, or disable software component registrations. 

Machines 7 BW5 host machines: list machines, query installed software, inspect
machine general, agent, and active-alert details, push or clear the
monitoring configuration, remove machines, and stop the agent service. 

Plugins 3 BW5 agent plugins: list installed plugins, install a plugin, and delete
a plugin. 

Rulebases 3 TIBCO Hawk rulebases: add and remove monitoring rulebases at the
machine (agent) level and on individual deployed process archives. Use the scope path parameter to select the level. 

## What to Do Next 

Use Try it out to run an operation against your environment. Expand the
operation, click Try it out , supply values for its parameters — such as dataPlaneId and domain — and
click Execute . Swagger UI displays the response code and the response body,
together with the equivalent curl command for the request that it sent. 

Operations run from Swagger UI
are sent to the live data plane. Requests that create, change, or delete domains,
applications, and other resources take effect immediately. 

## Calling the APIs Outside Swagger UI 

The same operations can be called from a pipeline or from a command line. Send the
OAuth access token in the Authorization header and address
the operation through the Control Plane API gateway, using the path shown in Swagger
UI appended to the /cp/bw5 base path. For example, to list
the domains in a data plane: 

curl -H "Authorization: Bearer <token>"
https://<control-plane-host>/cp/bw5/v1/ct/<dataPlaneId>/domains 

Note: The published document is an OpenAPI
3.0.3 specification, and its server entry is the capability base path
( /cp/bw5 ). If you generate a client from the
specification, prefix that base path with the host name of your Control
Plane.


## Status Codes and Error Handling

All operations return standard HTTP status codes. A failure response
carries an error object whose message field
describes the cause; where the underlying BusinessWorks administration
layer supplies its own text, that text is passed through unchanged. 

Status Meaning 

200 OK The request succeeded. Read operations return the requested
payload; write operations return a confirmation object. 

207 Multi-Status Partial success. Some of the requested items were applied and
others failed; the response message carries the tally. Returned by
BW5 operations that act on more than one item at a time. 

400 Bad Request A parameter is missing, malformed, or does not resolve in the
target domain. 

401 Unauthorized The OAuth bearer token is missing, expired, or not accepted by
the Control Plane gateway. 

404 Not Found The addressed domain, application, or machine does not
exist. 

409 Conflict The request cannot be applied in the resource's current state
— for example, an upgrade was requested for applications that are
already running the latest software. 

501 Not Implemented The target runtime agent does not implement the requested
operation. 

502 Bad Gateway The BusinessWorks administration layer accepted the request but
reported a failure, for example because an agent is down. The
upstream reason is returned verbatim. 

Note: Status codes beyond 200 are
documented per operation in Swagger UI. Treat any non-2xx response as a
failed step in a pipeline, and read the message field for the cause rather than matching
on text patterns.


## Using the APIs from a CI/CD Pipeline

The chapters that follow document each operation in isolation. This
chapter covers the conventions that apply across the BW5 API set and that
a pipeline author needs before writing the first request. 

## Obtaining and Using a Token 

The BW5 API set declares a single security scheme — HTTP bearer
authentication with a JWT bearer format — and applies it to every
operation. Generate a user-level OAuth token in TIBCO Control Plane under Settings > OAuth Token , set its validity period, and copy the
value at the moment it is generated. Send it on every request in the Authorization header. 

Note: A token's validity period is
fixed when it is generated and the value cannot be retrieved afterwards.
A pipeline whose run outlasts the token fails part-way through, so either
set the validity to cover the longest expected run or generate a token per
run. 

## Resolving Identifiers Before the First Call 

Three identifiers recur across the BW5 API set. Resolve them in this
order. 

Identifier Applies to How to resolve it 

dataPlaneId All 61 BW5 operations Take it from TIBCO Control Plane. The BW5 API set does not
expose an operation that lists data planes. 

domain 58 of the 61 BW5 operations Call GET /v1/ct/{dataPlaneId}/domains .
The remaining three operations act on the data plane as a
whole. 

machineName 49 of the 61 BW5 operations; required in 43 of them Call GET /v1/ct/{dataPlaneId}/domains/{domain}/machines .
The six operations that treat it as optional resolve it from the
domain when it is omitted; supply it whenever the domain has more
than one agent. An unknown name is rejected with 400, and the
message names the machines that are available. 

## Confirming That an Operation Took Effect 

A 2xx status confirms that the request was accepted and processed. It
does not by itself confirm that every item in the request changed state.
Three cases need an explicit check. 

- Partial success is reported as 207. PUT /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/{section} and POST /v1/ct/{dataPlaneId}/domains/{domain}/monitoring/process-starters/state return 207 Multi-Status when some items were applied and others were not.
The response message carries the tally. 
- A successful deploy can deploy nothing. POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/deploy-undeploy returns 200 when the applications were already synchronized or still
require service configuration. Inspect the per-application results in
the response rather than relying on the status. 
- "Nothing to do" is reported differently by the read and the
write. GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades reports that no upgrade is available as a 200 with an upgradeAvailable flag, while POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades reports the same state as 409 Conflict. 

A pipeline step that gates
only on "status is less than 300" passes a silent no-op. Assert on the
result fields described for each operation, or re-read the resource with
the matching GET operation. 

## Error Responses and Retries 

Nine BW5 operations enumerate the specific failure codes they can return,
in addition to the generic error response. Treat the codes listed in Status Codes and Error Handling as the set to handle rather than
assuming the enumerated list is exhaustive. 

The BW5 API set does not declare an asynchronous or polling model: every
operation completes within its own request, including the long-running ones
such as uploading an EAR. Set a client timeout that accommodates those
calls. 

No operation is declared
idempotent. Do not blindly retry a POST, PUT or DELETE after a client-side
timeout — the request may already have been applied. Re-read the resource
first with the matching GET operation and retry only if the change is
absent. 

## Encoding Collection Parameters 

Parameters that carry more than one value do not share a single encoding.
Use the form documented for the individual parameter; the table below shows
the forms in use. 

Encoding How to send it Parameters that use it 

Repeated query key events=evt-001&events=evt-002 events , rulebases , rulebaseIds , domainNames , appName 

Comma-separated string machineIds=machine-1,machine-2 machineIds , machineNames , folder name 

JSON-encoded array inside a query string apps=[{"machineName":"m1","appName":"a1"}] apps on DELETE /v1/ct/{dataPlaneId}/domains/{domain}/applications 

JSON array in the request body A normal JSON array of objects appDetails , serviceInstances , softwareConfig , targetMachinesConfig 

## Sending a Multipart Request 

Uploading an EAR uses multipart/form-data. The BW5 create-application
operation sends two parts: the binary file part holding the EAR, and a
payload part that is a JSON object with content type application/json . Only appName is required inside payload ; dataPlaneId and the domain come from the path, and the deployment name is derived on
the server. 

curl -X POST \ 

-H "Authorization: Bearer <token>" \ 

-F "file=@MyApp.ear" \ 

-F 'payload={"appName":"MyApp","folderPath":"","quickConfigure":false};type=application/json' \ 

"https://<control-plane-host>/cp/bw5/v1/ct/<dataPlaneId>/domains/<domain>/applications"
