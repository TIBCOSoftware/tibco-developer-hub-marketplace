# Control Tower: Control Tower Data Plane: Products (Part 13)

## Managing Installed Software

Use the Control Tower CI/CD REST APIs to manage the TIBCO software registered on a
TIBCO BusinessWorks™ 5 (BW5) administration domain. These APIs list the TIBCO software
products installed on the machines of a domain and add, remove, enable, or disable software
component registrations through the TIBCO Hawk micro-agent. 

Note: These APIs manage the software registrations that
TIBCO Administrator holds for a domain. They do not install, upload, or uninstall any binary
on the machines of the domain. 

## API for Removing Installed Software 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/installed-software API to remove the registration of one or more TIBCO software components from a domain. 

All identifiers are passed as query parameters, including softwareConfig as a URL-encoded JSON array, because the API gateway
drops DELETE request bodies. 

softwareConfig is required for both apiVersion values, because neither version can derive the product
list from the routing context. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains , and the software rows to pass in softwareConfig can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software . 

Note: Removing a registration does not delete anything
from the target machine. The software stays installed on the Hawk agent host and only its
TIBCO Administrator record is dropped. 

Every component listed in softwareConfig is deregistered by a single call, and the API
provides no undo: a deregistered component can be listed by the domain again only by
registering it afresh with POST /v1/ct/{dataPlaneId}/domains/{domain}/installed-software .
Verify the entries you copied before you call. A request that the TIBCO Hawk micro-agent
cannot act on fails with a 400 carrying the micro-agent's own wording. 

To remove a software registration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved server-side together
with your bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

apiVersion String query No Selects the micro-agent path used for the request, where v2 is the right choice on a domain whose
TIBCORuntimeAgent instance is not 0. One of: v1 , v2 . Defaults to v1 . 

machineName String query Yes The machine (Hawk agent) name that holds the software registrations. 

softwareConfig Array query Yes The existing software registrations to remove, passed as a URL-encoded JSON
array of the rows reported by GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software ,
where each entry supplies machineName plus displayName , or softwareName from which the display name is derived. 

## API for Listing Installed Software 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software API to list the TIBCO software products installed on the machines of a domain, as reported
by the TIBCO Hawk micro-agent. 

Use searchKey with searchValue to
filter the list and sortBy with sortOrder to order it, where field matching is case-insensitive and searchValue is a substring match. 

A filter that matches nothing is still a successful call, not an error; an unknown machineName is rejected with a 400 that lists the machines of the
domain, and an unknown searchKey or sortBy is rejected with a 400 that lists the valid field
names. 

The domain name can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

To list the software installed on a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved server-side together
with your bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query No The machine (Hawk agent) name to query the installed software of, which must
be a machine of the domain and can be omitted to auto-resolve a single-machine
domain. 

searchKey String query No The field name to filter the installed software by, matched
case-insensitively. One of: osVersion , installDate , softwareType , displayName , componentPath , ipAddress , osName , productName , softwareVersion , machineName , enabled , softwareName . 

searchValue String query No The substring to match case-insensitively against the field named by searchKey , which must be supplied with it. 

sortBy String query No The field name used to sort the result set. One of: osVersion , installDate , softwareType , displayName , componentPath , ipAddress , osName , productName , softwareVersion , machineName , enabled , softwareName . 

sortOrder String query No The sort direction, which is applied only together with sortBy . One of: asc , desc . 

## API for Adding Installed Software 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/installed-software API to register a TIBCO software component against a machine of a domain. 

This operation records an already-installed program with TIBCO Administrator so that the
domain can list it and enable or disable it; it does not upload or install any binary, and
there is no multipart/form-data variant. 

Within softwareConfig , softwareType , softwareDisplayName , version , and executable are required, and machine defaults to the top-level machineName . 

Install or copy the software onto the target machine before calling this operation, and
supply the domain name retrieved from GET /v1/ct/{dataPlaneId}/domains . 

Note: Every path in softwareConfig , including executable , applicationLibrary , and javaClasspath , is resolved by the TIBCO Hawk agent on the target
machine and never on the caller's machine or on the Control Plane web server. Use the target
host's native path syntax, drive letter, or mount point — for example C:/apps/mycustom/run.exe on Windows and /opt/apps/mycustom/run.sh on Linux. Relative paths, and paths that
exist only on the caller's machine, fail, and the Hawk agent's own message is surfaced in
the error response. 

To register a software component, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved server-side together
with your bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name that the software is registered against. 

softwareConfig Object body Yes The descriptor of the single software component to register, carrying its
type, display name, version, executable path, and optional adapter or Java
settings. 

## API for Enabling or Disabling Installed Software 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/installed-software/toggle API to enable or disable one or more TIBCO software component registrations on a domain. 

Set enable to true to enable the
components listed in softwareConfig and to false to disable them. 

Copy the entries of softwareConfig from GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software ,
because machineName together with displayName , or softwareName from which
the display name is derived, forms the key that the Hawk micro-agent matches products on. 

A request that names no matching product, or that the micro-agent reports errors for or
changes no products for, fails with a 400 carrying the micro-agent's own wording instead of
reporting success. 

Note: softwareConfig is
required whichever apiVersion you use, because neither version can
derive the product list from the routing context. 

To enable or disable a software component, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premises
data plane, from which the data-plane credential is resolved server-side together
with your bearer token. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which can
be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

apiVersion String body No Selects the micro-agent path used for the request, where v2 uses the micro-agent instance resolved server-side
instead of TIBCORuntimeAgent:0. One of: v1 , v2 . Defaults to v1 . 

machineName String body Yes The machine (Hawk agent) name that holds the software registrations. 

enable Boolean body Yes Set to true to enable the listed components and to false to disable them. 

softwareConfig Array body Yes The software components to enable or disable, copied from the rows reported by GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software ,
where each entry supplies machineName plus displayName , or softwareName from which the display name is
derived.
