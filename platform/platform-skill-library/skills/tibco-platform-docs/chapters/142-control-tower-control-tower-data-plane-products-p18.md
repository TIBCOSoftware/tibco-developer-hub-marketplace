# Control Tower: Control Tower Data Plane: Products (Part 18)

## Using the APIs from a CI/CD Pipeline

The chapters that follow document each operation in isolation. This chapter covers the
conventions that apply across the BW6 API set and that a pipeline author needs before
writing the first request. 

## Obtaining and Using a Token 

The BW6 API set declares a single security scheme — HTTP bearer authentication with a
JWT bearer format — and applies it to every operation. Generate a user-level OAuth token in
TIBCO Control Plane under Settings > OAuth Token , set its validity period, and
copy the value at the moment it is generated. Send it on every request in the Authorization header. 

Note: A token's validity period is fixed when it is
generated and the value cannot be retrieved afterwards. A pipeline whose run outlasts the
token fails part-way through, so either set the validity to cover the longest expected run
or generate a token per run. 

## Resolving Identifiers Before the First Call 

Three identifiers recur across the BW6 API set. Resolve them in this order. 

Identifier Applies to How to resolve it 

dataPlaneId All 63 BW6 operations Take it from TIBCO Control Plane. The BW6 API set does not expose an
operation that lists data planes. 

domain 54 of the 63 BW6 operations Call GET /v1/ct/{dataPlaneId}/domains . The
remaining nine operations — the data-plane-wide machine and BW agent operations
— act on the data plane as a whole. 

networkName All 63 BW6 operations (optional query parameter) Derived automatically when the data plane has exactly one registered agent
network. Supply it when there is more than one registered agent network;
omitting it in that case returns 400 listing the available network names. BW5
has no equivalent parameter. 

## Confirming That an Operation Took Effect 

A 2xx status confirms that the request was accepted and processed. The BW6 API set does
not return 207 Multi-Status: every operation either fully succeeds or returns a non-2xx
error. Creation operations return 201; all other successful operations return 200. 

A pipeline step that gates only on "status
is less than 300" passes a silent no-op for operations that return 200 even when the
resource was already in the requested state. Assert on the result fields described for each
operation, or re-read the resource with the matching GET operation. 

## Error Responses and Retries 

The BW6 operations declare only their success code and a generic error response, so treat
the codes listed in Status Codes and Error Handling as the full set to handle rather
than assuming the enumerated list is exhaustive. 

The BW6 API set does not declare an asynchronous or polling model: every operation
completes within its own request, including the long-running ones such as uploading an EAR,
deploying an archive, backing up a domain, and collecting diagnostic data. Set a client
timeout that accommodates those calls. 

No operation is declared idempotent. Do not
blindly retry a POST, PUT, or DELETE after a client-side timeout — the request may already
have been applied. Re-read the resource first with the matching GET operation and retry only
if the change is absent. 

## Encoding Collection Parameters 

Parameters that carry more than one value do not share a single encoding. Use the form
documented for the individual parameter; the table below shows the forms used in the BW6
API set. 

Encoding How to send it Parameters that use it 

Comma-separated string paths=folder1,folder2 paths 

Comma-separated tokens with an inner separator archiveList=app:EAR,folder:FOLDER archiveList , input , configList entries as name=value 

## Sending a Multipart Request 

Uploading an EAR and deploying an archive use multipart/form-data. For the BW6 archive
operations, always send a file part when uploading an archive, and
always send asName when deploying one. Both are enforced by the
server and a request that omits them is rejected with 400, even though the published
specification currently shows the individual multipart fields as optional. 

curl -X POST \ 

-H "Authorization: Bearer <token>" \ 

-F "file=@MyApp.ear" \ 

-F "asName=MyApp" \ 

"https://<control-plane-host>/cp/bw6/v1/ct/<dataPlaneId>/domains/<domain>/appspaces/<appspace>/archives"
