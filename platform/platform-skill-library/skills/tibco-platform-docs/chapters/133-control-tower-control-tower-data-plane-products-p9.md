# Control Tower: Control Tower Data Plane: Products (Part 9)

## Managing Applications and Service Instances

The Control Tower REST APIs for TIBCO BusinessWorks™ 5 (BW5)
on-premise let you list, upload, deploy, undeploy, and delete BW5
applications, and control the lifecycle of their service instances. Every
operation in this section is scoped to an on-premise data plane, and most
are also scoped to a single BW5 administration domain. 

Note: The paths in this section are
relative to the /cp/bw5 server base
path. 

## API for Viewing Applications 

Use the GET /v1/ct/{dataPlaneId}/applications API to list
the applications deployed across the domains of a data plane. 

The list is paged, filtered, and sorted through the individual query
parameters, and each application is returned together with its deployment
details. 

Use domainNames to scan specific domains, or
omit it to scan all the domains on the data plane. 

To list the deployed applications, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

pageNo Integer query No The page of results to return, counted from 1. 

applicationListLength Integer query No The number of applications to return on a page. 

appNameFilter String query No A substring to match against the application name. 

pathNameFilter String query No The deployment path to filter the list by. 

deployabilityFilter String query No The deployability state, that is the synchronization state
between the deployment and its EAR file, to filter the list by,
for example Synchronized or Deployable (Archive Update). 

selectedDeploymentState String query No The deployment state to filter the list by, for example All,
Running, or Stopped. 

sortKey String query No The column to sort the list by. 

sortOrder String query No The direction to sort the list in. One of: asc , desc . 

folderPath String query No An exact source folder path to restrict the list to. 

domainNames Array query No The list of domain names to scan, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains ;
omit this parameter to scan all the domains on the data
plane. 

## API for Deleting Applications 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/applications API to undeploy and remove one or more applications from a domain. 

The target applications are supplied in the apps query parameter rather than in a request
body, because API gateways drop the body of a DELETE request. 

Each entry identifies an application by appName , and the domain-prefixed deployment name <domain>-<appName> is derived from
the domain in the path; supply an explicit deploymentName in an entry only for a
custom-named deployment. 

This operation undeploys
the listed applications and removes them from the domain. Verify the
contents of apps before you send the
request. 

To delete applications from a domain, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
applications. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

apps String query Yes A JSON-encoded array of the applications to delete, in which
each entry is an object of the form { machineName, appName } . 

## API for Creating an Application from an EAR File 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications API to upload an EAR archive and create the corresponding application in a
domain. 

Send the request as multipart/form-data with
a binary file part that carries the EAR and a payload part of content type application/json that carries the application
parameters; only appName is required, because
the data plane and domain are taken from the path, machineName is resolved from the domain when it
is omitted, and the deployment name is derived as <domainName>-<appName> . 

The config map in the payload is read only
when quickConfigure is true; it is keyed by the
service or archive name as it appears inside the EAR, for example "Process Archive.par" , and each entry gives the
target machine in machine and the engine's full
product name and four-part build number in software and version ,
which you can look up with GET /v1/ct/{dataPlaneId}/domains/{domain}/installed-software .
Set an entry to { "machine": "Disable Service" } to leave that service unconfigured. 

quickConfigure and deployOnSave both default to false, and deployOnSave takes effect only together with quickConfigure and a valid config, because an
application whose services are unconfigured cannot be deployed. 

Note: Set machineName in the payload only when the domain
has more than one Hawk agent. The request is rejected when machineName does not exist in the domain, or
when it is omitted while the domain has several machines. 

Note: Leave folderPath empty to create the application in
the root folder of Application Management. Sending "/" nests the application under an empty folder
name. 

To create an application from an EAR file, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain in which the
application is created. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

file File formData Yes The EAR file to upload. 

payload Object formData Yes The application creation parameters, of which only appName is required; the optional
fields are appDescription , contact , maxDeploymentRevision (send -1 to keep the default number of
retained deployment revisions), quickConfigure , deployOnSave , folderPath , machineName , and config . 

## API for Viewing Application Archive Files 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/archive-files API to list the archive (EAR) files that are available for a
deployment. 

The appName and machineName values of a deployment can be
retrieved using GET /v1/ct/{dataPlaneId}/applications . 

To view the archive files of a deployment, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
deployment. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String query Yes The name of the application whose archive files are
listed. 

machineName String query Yes The name of the machine, that is the Hawk agent, that hosts
the deployment. 

## API for Deploying and Undeploying Applications 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/applications/deploy-undeploy API to deploy or undeploy one or more applications on a Hawk agent. 

appNames lists the deployment names to act on
and operation selects the action; all the listed
applications must belong to the same agent, and machineName is resolved from the domain when it
is omitted. 

An application must have its service instances configured before it can
be deployed: a freshly uploaded application is reported as requiring service
configuration, and both deploy actions do nothing until its services are
configured, either by quick-configuring the application when it is created
or by configuring its service instances first. 

Note: A deploy can report success while
deploying nothing, for example when the applications are already synchronized
or still require configuration. Check the per-application results that the
call returns, and re-check the state of the applications with GET /v1/ct/{dataPlaneId}/applications , before you
treat the deployment as complete. 

Setting operation to 2 undeploys every application that
is listed in appNames . Verify the list before you
send the request. 

To deploy or undeploy applications, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
applications. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appNames Array body Yes The deployment names of the applications to deploy or
undeploy, all of which must belong to the same agent, as returned
by GET /v1/ct/{dataPlaneId}/applications . 

operation Integer body Yes The action to perform, where 0 deploys the services that have
pending changes and does nothing for an already synchronized
application, 1 deploys and force-redeploys all services even when
they are synchronized, and 2 undeploys. One of: 0 , 1 , 2 . 

machineName String body No The name of the machine, that is the Hawk agent, that owns
the applications; it is resolved from the domain when
omitted. 

description String body No A description to record with the deployment. 

startServicesAfter Boolean body No Whether to start the services after a deploy. Defaults to
false. 

stopServicesBeforeDeploy Boolean body No Whether to stop the services before a deploy or a redeploy.
Defaults to true. 

forceRedeployAllServices Boolean body No Whether to force-redeploy all the services, which applies to
a deploy only. Defaults to false. 

killServicesTimeout Integer body No The time in seconds to wait when stopping the services.
Defaults to 10. 

mSymmetricKey String body No The symmetric-key flag, given as the string true or false . Defaults to false. 

## API for Fetching Application Deployment History 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/fetch-history API to retrieve the deployment and revision history of a single application
deployment. 

appName accepts either the bare application
name or the fully qualified deployment name returned by GET /v1/ct/{dataPlaneId}/applications , because
the domain prefix is removed when it is present. 

The request is rejected when appName is
omitted or when machineName does not exist in the
domain, and it reports a not-found result when the machine hosts no such
deployment in the domain, which is usually caused by a misspelt appName . 

Note: Not every TIBCO Runtime Agent
implements or permits the deployment-history method. When the agent on the
selected machine does not support it, the call reports that the method is
not implemented rather than returning a history. 

To fetch the deployment history of an application, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
deployment. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The name of the machine, that is the Hawk agent, that hosts
the deployment. 

appName String query Yes The name of the application, given either as the bare name
or as the fully qualified deployment name returned by GET /v1/ct/{dataPlaneId}/applications . 

## API for Starting, Stopping, or Killing Service Instances 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/actions/{action} API to apply a lifecycle action to one or more service instances in a
domain. 

The action path parameter selects the action
to apply, the request body lists the service instances to act on, and the
data plane and domain are taken from the path. 

Each item in serviceInstances is a locator
made up of machineName , deploymentName , and archiveInstance , together with processArchiveName , which is required for stop
and kill and ignored by start. 

The aliases applicationName , for deploymentName , and serviceInstance , in the form <agent> - <archive> for archiveInstance , are also accepted. 

To start, stop, or kill service instances, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
service instances. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

action String path Yes The lifecycle action to apply to the listed service instances.
One of: start , stop , kill . 

serviceInstances Array body Yes The service instances to act on, listed without duplicates,
where each item gives machineName , deploymentName , and archiveInstance , and additionally processArchiveName for the stop and
kill actions. 

## API for Viewing the Service Instances of an Application 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/details API to retrieve the service instance tree, that is the process archives and
their instances, of a single deployed application. 

The appName and machineName values of a deployment can be
retrieved using GET /v1/ct/{dataPlaneId}/applications . 

To view the service instance details of an application, you need the
following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domain String path Yes The name of the BW5 administration domain that contains the
application. This can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String query Yes The name of the application whose service instances are
returned. 

machineName String query Yes The name of the machine, that is the Hawk agent, that hosts
the deployment. 

## API for Viewing Service Instances 

Use the GET /v1/ct/{dataPlaneId}/service-instances API to
list the service instances across the domains of a data plane. 

The list is paginated, and the filters, the sort order, and the paging
are supplied as individual query parameters. 

Use domainNames to scan specific domains, or
omit it to scan all the domains on the data plane. 

To list the service instances, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the on-premise data plane; the request is
routed to this data plane and its credential is resolved on the
server from the identifier and your bearer token. 

domainNames Array query No The list of domain names to scan, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains ;
omit this parameter to scan all the domains. 

applicationNameFilter String query No A substring to match against the application name. 

serviceInstanceNameFilter String query No A substring to match against the service instance
name. 

domainFilter String query No The domain names to restrict the result to, supplied as a
JSON-encoded array. 

selectedState String query No The engine state to filter the list by, for example All,
Running, or Stopped. 

sortBy String query No The sort descriptor, supplied as a JSON object that gives the
column to sort by and the direction, for example {"column": "ftgroup", "order": "asc"} . 

page Integer query No The page of results to return, counted from 1. 

limit Integer query No The number of service instances to return on a page.
