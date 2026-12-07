# Control Tower: Control Tower Data Plane: Products (Part 17)

## Control Tower CI/CD APIs

# Control Tower CI/CD APIs 


The Control Tower CI/CD APIs provide programmatic control over TIBCO
BusinessWorks™ 6 environments that run on-premise and are connected to TIBCO Control
Plane. The BW6 API set publishes 63 operations that cover administration domains, host
machines, BW agents, app spaces, app nodes, deployed applications, and application
archives. 

The APIs are intended for unattended use from CI/CD pipelines and from scripts, and can
also be exercised interactively through the Swagger UI Try it out control. Swagger UI
is served alongside the APIs and remains the reference for request and response bodies. 

Edition Swagger UI OpenAPI Specification 

TIBCO BusinessWorks™ 6 (BW6) https://<control-plane-host>/cp/bw6/v1/api-docs https://<control-plane-host>/cp/bw6/v1/api-docs/openapi.json 

The specification is published beside the Swagger UI page at the address shown above, and
that address is also rendered as a link under the API title on the page itself. Download it
to generate a client or to drive a pipeline from the contract. Both addresses require the
same authentication as the APIs. 

Note: The BW6 API set is available as a preview, as
indicated by the "(preview)" label in its specification title. The API surface may change in
a future release. 

## Base URLs and Versioning 

The BW6 APIs are reached through the TIBCO Control Plane host on a dedicated base URL.
The base URL carries no version. The version segment belongs to the operation path, so every
operation begins with /v1/ct/ and is appended to the base
URL. 

Edition Base URL Operation Path Prefix 

TIBCO BusinessWorks™ 6 (BW6) https://<control-plane-host>/cp/bw6 /v1/ct/ 

For example, the operation that lists domains is called as GET https://<control-plane-host>/cp/bw6/v1/ct/{dataPlaneId}/domains .
A domain-scoped operation addresses the domain below that collection, as in GET https://<control-plane-host>/cp/bw6/v1/ct/{dataPlaneId}/domains/{domain}/machines . 

## Authentication 

All operations are protected. Authenticate with an OAuth bearer token issued by TIBCO
Control Plane, and send the token on every request in the Authorization header, in the form Authorization: Bearer <token> . The BW6 specification
declares exactly one security scheme, of type http with the bearer scheme and the JWT bearer
format, and applies it to every operation; no operation declares a different scheme or opts
out of it. 

To call the operations from Swagger UI, click Authorize , paste the token, and
then use Try it out . Swagger UI sends the token as Authorization: Bearer <token> on each request. Data plane
credentials are never supplied on the request: they are resolved on the server from the
bearer token and the {dataPlaneId} value in the path. 

## Common Path Parameters 

The following parameters recur throughout the BW6 API set. They are explained once here
and are not repeated for each operation in the chapters that follow. 

- {dataPlaneId} — The data plane identifier. It appears in the path of every
BW6 operation, immediately after /v1/ct/ , and routes the
request to the correct on-premise data plane. The data-plane credential is resolved on
the server from this identifier and your bearer token. 
- {domain} — The administration domain that the operation acts on. Most
operations are scoped to a single domain: 54 of the 63 BW6 operations. A domain-scoped
path always addresses the domain as a member of the domains collection, in the form /v1/ct/{dataPlaneId}/domains/{domain}/... , so the literal domains segment is present even when the operation acts on
something below the domain. Retrieve the domain names with GET /v1/ct/{dataPlaneId}/domains . 
- Data-plane-wide operations — The operations that omit {domain} act on the data plane as a whole. For BW6 these are
the domain collection ( GET and POST /v1/ct/{dataPlaneId}/domains ), the machine operations GET /v1/ct/{dataPlaneId}/machines and GET /v1/ct/{dataPlaneId}/machines/{machine}/ports , and the
BW agent operations under /v1/ct/{dataPlaneId}/bwagents . 
- networkName (BW6 only) — An optional query parameter accepted by every BW6
operation. It selects the BW6 agent network — for example BW6Network — and is derived automatically when the data plane
has exactly one registered agent network. Supply it to target a specific agent network,
and supply it whenever the data plane has more than one registered agent network;
omitting it in that case returns 400 with the available choices. 

## API Sections 

Swagger UI groups the BW6 operations into 6 sections across 63 operations. The chapters
that follow document the operations section by section. 

Section Operations Description 

Domains & Machines 11 Domain lifecycle — create, delete, and back up a domain — and domain-scoped
topology, covering the agents, app nodes, archives, installations, and machines
of a domain, plus the data-plane-wide machine list and the ports in use on a
machine. 

BW Agents 5 BW agents across the data plane: list the agents, read an agent's
configuration, list the app nodes it serves, refresh an agent, and remove
one. 

App Spaces 7 App space lifecycle — create, update, delete, start, and stop — together with
listing the app spaces in a domain and reading or updating app space
configuration. 

App Nodes 14 App node lifecycle — create, update, delete, start, and stop — together with
app node configuration, the applications running on a node, runtime information,
logback configuration upload, and the collection, listing, download, and deletion
of diagnostic data. 

Applications 14 Application lifecycle — start, stop, pause, stop process starters, and
undeploy — together with application and component configuration, component
actions and auto-start, application instances on app nodes, and deployment
profiles. 

App Archives 12 Application archive (EAR) handling: upload, download, and delete archives,
deploy an archive to an app space, inspect archive details, app spaces and
deployed applications, work with archive profiles, and read or update encryption
and keystore configuration. 

## Error Responses 

When a call fails, the operation returns the standard error object in place of its
success payload. Every BW6 operation declares this as its default response, and Swagger UI
documents the object for each operation. 

BW6 operations return 200 for successful reads and writes, except for the four create
operations — create a domain, create an app space, create an app node, and upload an archive
— which return 201 Created. Check the status code listed for the operation you are calling
rather than assuming the code used elsewhere in the same section. 

Subtopics


## Accessing the API Documentation with Swagger UI

TIBCO BusinessWorks™ 6 (BW6) publishes its Control Tower on-premises REST APIs as
an interactive Swagger UI page. The page is served by the BusinessWorks web server and is
reached through the Control Plane API gateway. Use it to browse the available operations,
read the parameter reference for each one, and run requests against your environment. Every
operation is published under the /v1/ct path and is scoped to a
data plane, so each one takes a dataPlaneId value. 

## Prerequisite 

Generate a user-level OAuth access token in Control Plane and copy its value. For the
steps, see the Control Plane documentation on generating OAuth tokens. 

Note: The token value is shown only at the time of
generation and cannot be retrieved afterwards. Copy it immediately. If the value is lost,
generate a new token. 

## Procedure 

- Open a browser and go to https://<control-plane-host>/cp/bw6/v1/api-docs .
Replace <control-plane-host> with the host name of your
Control Plane. The BW6 capability page does not include an API Docs button, so enter
the address directly. 
- Sign in to Control Plane if you are prompted to do so. The page is protected by the
Control Plane gateway, which rejects an unauthenticated request. 
- Click Authorize . 
- Paste the OAuth access token into the Value field, click Authorize ,
and then close the dialog. Swagger UI sends the token as an Authorization: Bearer header with every request that you run
from the page. All operations use this single bearer scheme. 
- (Optional) To view the OpenAPI specification that backs the page, click the
specification link displayed under the API title, or append /openapi.json to the page address — for example, https://<control-plane-host>/cp/bw6/v1/api-docs/openapi.json .
The specification is protected by the same authentication as the page. 

## Result 

Swagger UI opens with the API title at the top of the page, followed by the operations
grouped by tag. The BW6 page lists 63 operations in 6 groups. Expand an operation to see
its description, its path, query, and body parameters, and the responses that it returns.
The authorization that you entered is retained when you reload the page in the same
browser. 

### BW6 Operation Groups 

Tag Operations Description 

Domains & Machines 11 Domain lifecycle and domain-scoped topology, plus machines: the
data-plane-wide machine list and machine ports. 

BW Agents 5 BW agent lifecycle, configuration, and logs. 

App Spaces 7 App space lifecycle, configuration, and topology. 

App Nodes 14 App node lifecycle, configuration, logs, debugging, and diagnostics. 

Applications 14 Application lifecycle, configuration, components, and monitoring. 

App Archives 12 Application archive (EAR) upload, deployment, profiles, and keystores. 

## What to Do Next 

Use Try it out to run an operation against your environment. Expand the operation,
click Try it out , supply values for its parameters — such as dataPlaneId and domain — and click Execute . Swagger UI displays the response code and the response body, together with
the equivalent curl command for the request that it sent. 

Operations run from Swagger UI are sent to
the live data plane. Requests that create, change, or delete domains, app spaces, app nodes,
applications, and other resources take effect immediately. 

## Calling the APIs Outside Swagger UI 

The same operations can be called from a pipeline or from a command line. Send the OAuth
access token in the Authorization header and address the operation
through the Control Plane API gateway, using the path shown in Swagger UI appended to the /cp/bw6 base path. For example, to list the domains in a data
plane: 

curl -H "Authorization: Bearer <token>" https://<control-plane-host>/cp/bw6/v1/ct/<dataPlaneId>/domains 

Note: The published document is an OpenAPI 3.0.3
specification, and its server entry is the capability base path
( /cp/bw6 ). If you generate a client from the specification,
prefix that base path with the host name of your Control Plane.


## Status Codes and Error Handling

All operations return standard HTTP status codes. A failure response carries an error
object whose message field describes the cause; where the
underlying BusinessWorks administration layer supplies its own text, that text is passed
through unchanged. 

Status Meaning 

200 OK The request succeeded. Read operations return the requested payload; write
operations return a confirmation object. 

201 Created The resource was created. Returned by the four BW6 creation operations:
create a domain, create an app space, create an app node, and upload an
archive. 

400 Bad Request A parameter is missing, malformed, or does not resolve in the target domain.
Also returned when networkName is omitted and the data
plane has more than one registered agent network; the response lists the available
network names. 

401 Unauthorized The OAuth bearer token is missing, expired, or not accepted by the Control
Plane gateway. 

404 Not Found The addressed domain, app space, app node, application, or archive does not
exist. 

409 Conflict The request cannot be applied in the resource's current state. 

502 Bad Gateway The BusinessWorks administration layer accepted the request but reported a
failure. The upstream reason is returned verbatim. 

Note: The BW6 API set does not return 207 Multi-Status.
Every BW6 operation is either fully successful or returns a non-2xx error. Status codes
beyond 200 are documented per operation in Swagger UI. Treat any non-2xx response as a
failed step in a pipeline, and read the message field for the
cause rather than matching on text patterns.
