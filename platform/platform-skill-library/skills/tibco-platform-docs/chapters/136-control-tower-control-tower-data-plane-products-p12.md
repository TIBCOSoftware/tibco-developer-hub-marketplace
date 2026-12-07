# Control Tower: Control Tower Data Plane: Products (Part 12)

## Upgrading Applications

The Control Tower CI/CD APIs for TIBCO BusinessWorks™ 5 (BW5) let you replace
the EAR of an application that is already deployed in a domain, and upgrade the TIBCO
software that an application runs on. Use the operations in this section to preview an
update before you commit it, to check which software upgrades are available, and to run
those upgrades from a pipeline. 

## API for Applying an Application Update 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/applications/{appName}/updates/apply API to apply an EAR update to an application that is already deployed in a domain. 

Send the request as multipart/form-data: the new EAR is the binary file part, and the
target descriptor is a payload part with Content-Type application/json. 

The application that is updated is taken from {appName} in the
path, and the data plane and domain are injected from the path as well, so they are not
supplied in the payload. 

Preview the effect of the same EAR first with POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/{appName}/updates/preview . 

Applying an update replaces the EAR of the
application that is already deployed. Run the preview operation with the same EAR first and
confirm the reported changes before you apply them. 

To apply an update to a deployed application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String path Yes The application (deployment) name, which can be retrieved using GET /v1/ct/{dataPlaneId}/applications . 

file File formData Yes The updated EAR file. 

payload Object formData Yes The target descriptor for the update, which may carry machineName (the machine or Hawk agent name); machineName is resolved server-side when it is omitted,
and the target machine DNS is always resolved server-side and is never a caller
field. 

## API for Previewing an Application Update 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/{appName}/updates/preview API to preview the changes that an EAR update would make to an application that is already
deployed in a domain. 

The preview does not commit anything; the application remains on its current EAR until you
call PUT /v1/ct/{dataPlaneId}/domains/{domain}/applications/{appName}/updates/apply with the same EAR. 

Send the request as multipart/form-data: the new EAR is the binary file part, and the
target descriptor is a payload part with Content-Type application/json. 

The application that is previewed is taken from {appName} in the
path, and the data plane and domain are injected from the path as well. 

To preview an update before you commit it, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String path Yes The application (deployment) name, which can be retrieved using GET /v1/ct/{dataPlaneId}/applications . 

file File formData Yes The updated EAR file. 

payload Object formData Yes The target descriptor for the update, which may carry machineName (the machine or Hawk agent name); machineName is resolved server-side when it is omitted,
and the target machine DNS is always resolved server-side and is never a caller
field. 

## API for Viewing Application Upgrade Details 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades API to retrieve the software upgrades that are available for one or more deployed
applications. 

Applications that are already running the latest available software are reported as a
successful, empty result rather than as an error. 

Use the software names that this operation reports when you build the upgrade request for POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades . 

Note: BW5 reports an application name that it does not
recognise in the same way as an application that is already on the latest software, so a
mistyped appName also returns an empty result instead of an error.
List the applications with GET /v1/ct/{dataPlaneId}/applications first, narrowing the scan with its domainNames query parameter, if
your pipeline must tell the two cases apart. 

To retrieve the available upgrades for an application, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name, which must exist in the domain and can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

appName Array query Yes The application name, given either as the bare name or as the fully qualified <domain>-<app> deployment name returned by GET /v1/ct/{dataPlaneId}/applications (the domain prefix
is added when it is absent); repeat the parameter to request several applications
at once. 

## API for Upgrading Application Software 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades API to upgrade the BW software that backs one or more deployed applications. 

Send the request as application/json, and take the per-service-instance selections
( serviceInstanceName , upgradeFrom , and upgradeTo ) from GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades before you build it. 

Each entry in appDetails requires appName and a non-empty upgradeDetails array; an application that is listed without a service instance is not upgraded. 

The request is validated against the live upgrade catalog before anything is upgraded, so
an application, service instance, or software that is not on offer is rejected with the valid
values listed and nothing is upgraded. 

This operation changes the software that
deployed applications run on, and deploymentOptions governs what
happens to those applications after the upgrade. Confirm your selections with GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades first: the request is validated against the live upgrade catalog before anything is upgraded,
and an application, service instance, or software that is not on offer causes the whole
request to be rejected with nothing upgraded. 

Note: upgradeTo is a software
name and not a version number, for example TIBCO ActiveMatrix BusinessWorks 5.16.1 , exactly as GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades reports it. A bare version such as 5.16.1 is accepted only when it
is an unambiguous suffix of exactly one offered software name. 

To upgrade the software that an application runs on, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/machines . 

appDetails Array body Yes The applications to upgrade with their per-service-instance software
selections, where each appName is accepted either as the
bare name or as the fully qualified <domain>-<app> deployment name that GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/upgrades reports. 

deploymentOptions Object body Yes The post-upgrade deployment behaviour; supply every field
( deployAfterUpgrade , description , killServicesTimeout , startDeployedServices , and stopBeforeDeployment ), because each one is read
unconditionally and any field that is absent is received as the literal string undefined .


## Managing Domains

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 5 (On-premise) let you
list the administration domains that are visible on a data plane and inspect domain-level
details such as license status. Use these APIs to discover the domain names that the
remaining BW5 operations are scoped to. 

## API for Viewing Administration Domains 

Use the GET /v1/ct/{dataPlaneId}/domains API to list the
BW5 administration domains that are visible on the selected data plane. 

This is the canonical domain endpoint for BW5, and each domain is listed together with
its agents and its symmetric-key encryption state. 

Use the domain names that it returns as the {domain} path
parameter in the other BW5 operations. 

To list the administration domains on a data plane, you need the following parameter: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier, which routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

## API for Viewing the License Status of a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/license/status API to retrieve the BW5 license status reported by the domain agent on a given machine. 

The license status is always read from the TIBCORuntimeAgent micro-agent. 

The domain name, and the names of the agents in each domain, can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

Note: The machineName parameter selects the agent that the license status is read from, so the result covers that
machine only. Call the API again with a different machineName to
read the status from another machine in the same domain. 

To retrieve the license status of a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier, which routes the request to the correct on-premise
data plane; the data-plane credential is resolved server-side from this identifier
and your bearer token. 

domain String path Yes The BW5 administration domain name that this operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain; the agents of each domain are
listed by GET /v1/ct/{dataPlaneId}/domains .
