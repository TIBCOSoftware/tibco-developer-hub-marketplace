# Control Tower: Control Tower Data Plane: Products (Part 22)

## Managing Applications

# BW6: Managing Applications 

TIBCO BusinessWorks™ 6 (BW6) applications are deployed into the app spaces of a
domain and run on the app nodes of those app spaces. Use the following APIs to list and
inspect BW6 applications, run lifecycle actions on applications, their components and their
instances, manage application configuration and deployment profiles, and undeploy
applications. 

Note: The networkName query
parameter is optional in every Application API. When the data plane has exactly one
registered BW6 agent network, the network is derived automatically. When the data plane has
more than one registered agent network, omitting networkName returns 400 together with the available choices, so supply the value explicitly in that
case. 

## API for Viewing Applications in a Domain 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications API to list
the applications deployed in a domain. 

The results cover every app space in the domain unless you narrow them with the appspace query parameter. 

Set showStatus to false to return
the application inventory without runtime status. 

To list the applications in a domain, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

showStatus Boolean query No Includes runtime status in the results. Defaults to true . 

appspace String query No Filters the results to the applications in a specific app space, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

## API for Undeploying an Application 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion} API to undeploy an application from an app space. 

The application name and version can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

Set removeStats to true to also
remove the statistics collected for the application. 

Undeploying removes the application from
the app space. When removeStats is set to true , the statistics collected for the application are removed as
well. 

To undeploy an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

removeStats Boolean query No Also removes the statistics collected for the application. Defaults to false . 

## API for Viewing an Application 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion} API to retrieve the details of a single application deployed in an app space. 

The application name and version can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

To retrieve the details of an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Running a Lifecycle Action on an Application 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/actions/{action} API to start, stop, or pause a deployed application, or stop its process starters. 

The {action} path parameter selects the lifecycle action that
is run on the application. 

Use the stop-process-starters action to stop the process
starters of the application without stopping the application itself. 

To run the same action on selected app nodes instead, use POST .../instances/actions/{action} . 

To run a lifecycle action on an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

action String path Yes Selects the lifecycle action to run on the application. One of: start , stop , pause , stop-process-starters . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Viewing Application Components 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/components API to list the components of a deployed application. 

Use the component names returned by this operation as the {component} path parameter when you run a component lifecycle
action or set component auto-start. 

To list the components of an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Running a Lifecycle Action on an Application Component 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/components/{component}/actions/{action} API to start or stop a single component of a deployed application. 

The {action} path parameter selects the lifecycle action that
is run on the component. 

Set the appnode query parameter to scope the action to one
app node. 

The component name can be retrieved using GET .../applications/{appname}/{appversion}/components . 

To run a lifecycle action on a component, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

component String path Yes The name of the component, which can be retrieved using GET .../applications/{appname}/{appversion}/components . 

action String path Yes Selects the lifecycle action to run on the component. One of: start , stop . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

appnode String query No Scopes the action to a specific app node, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes . 

## API for Setting Component Auto-Start 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/components/{component}/auto-start API to set the auto-start state of a component of a deployed application. 

Send the desired state in the autoStart property of the
request body. 

The component name can be retrieved using GET .../applications/{appname}/{appversion}/components . 

To set the auto-start state of a component, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

component String path Yes The name of the component, which can be retrieved using GET .../applications/{appname}/{appversion}/components . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

autoStart Boolean body Yes The desired auto-start state of the component. 

## API for Updating Application Configuration 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/config API to update the configuration of a deployed application for a deployment profile. 

Send the configuration entries in the configList property, and
identify the deployment profile they apply to in the profile property. 

Set the appnode property to scope the update to a single app
node. 

The profile name can be retrieved using GET .../applications/{appname}/{appversion}/profiles . 

Note: The format of each configList entry depends on the kind of configuration you send.
Job-tuning rows take the form name=flowlimit=pageThreshold and are flagged by setting isJobTuning to true ; all other
configuration entries take the form path=value=type . 

To update the configuration of an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

profile String body Yes The name of the deployment profile to update, which can be retrieved using GET .../applications/{appname}/{appversion}/profiles . 

configList Array body No The configuration entries to apply, each in the form path=value=type , or in the job-tuning form name=flowlimit=pageThreshold . 

isJobTuning Boolean body No Indicates whether configList carries job-tuning
rows. 

isPropertyAltered Boolean body No Indicates whether properties were altered. 

appnode String body No Scopes the update to a specific app node, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes . 

## API for Viewing Application Configuration 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/config/{section} API to retrieve the general, instance, or job-tuning configuration of a deployed
application. 

The {section} path parameter selects which configuration is
returned. 

Use this operation to read the current values before you change them with PUT .../applications/{appname}/{appversion}/config . 

Note: The appnode query
parameter is required when section is set to instance , because the instance configuration is read for one app
node at a time. 

To view an application configuration section, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

section String path Yes Selects the configuration section to return. One of: general , instance , job-tuning . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

appnode String query No The app node to read the instance configuration for, which can be retrieved
using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes ;
required when section is instance . 

## API for Updating Application Configuration from a Profile File 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/config/file API to update the configuration of a deployed application from an uploaded deployment
profile file. 

Send the request as multipart/form-data and place the deployment profile file in the file field. No separate file-store call is required. 

Set the appnode query parameter to scope the update to a
single app node. 

To apply a deployment profile file to an application, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

appnode String query No Scopes the update to a specific app node, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes . 

file File formData No The deployment profile file to upload, sent as multipart/form-data. 

## API for Viewing Application Instances 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/instances API to list the instances of a deployed application. 

Use nameFilter to narrow the results, and sortColumn with orderBy to control the
order in which they are returned. 

Set showStatus to false to return
the instances without runtime status. 

To list the instances of an application, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

showStatus Boolean query No Includes runtime status in the results. Defaults to true . 

sortColumn String query No The column to sort the results by. Defaults to name . 

orderBy String query No The direction in which the results are sorted. One of: ascending , descending . 

nameFilter String query No Filters the results by name. 

## API for Running a Lifecycle Action on Application Instances 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/instances/actions/{action} API to start, stop, or pause an application on selected app nodes, or stop its process
starters on those app nodes. 

The {action} path parameter selects the lifecycle action, and
the appnodes property of the request body identifies the app nodes
it is run on. 

To run the same action on the application across all app nodes without naming individual
nodes, use POST .../applications/{appname}/{appversion}/actions/{action} instead. 

To control an application on specific app nodes, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

action String path Yes Selects the lifecycle action to run on the application instances. One of: start , stop , pause , stop-process-starters . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

appnodes String body Yes The target app node or app nodes on which the action is run, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes . 

## API for Viewing Deployment Profiles 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/profiles API to list the deployment profiles of a deployed application. 

Use a profile name returned by this operation as the profile property of PUT .../applications/{appname}/{appversion}/config . 

To list the deployment profiles of an application, you need the following
parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

## API for Downloading a Deployment Profile 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/applications/{appname}/{appversion}/profiles/download API to download the deployment profile of a deployed application. 

The operation streams the profile as a file, and the filename is provided in the response
headers. 

Set the appnode query parameter to download the profile for a
specific app node. 

The downloaded file can be applied again using PUT .../applications/{appname}/{appversion}/config/file . 

To download a deployment profile, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The identifier of the data plane on which the BW6 capability is
provisioned. 

domain String path Yes The name of the BW6 domain, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appspace String path Yes The name of the app space that contains the application, which can be
retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces . 

appname String path Yes The name of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

appversion String path Yes The version of the application, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/applications . 

networkName String query No The name of the BW6 agent network, for example BW6Network , which is derived automatically when the
data plane has exactly one registered agent network. 

appnode String query No Scopes the download to a specific app node, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains/{domain}/appspaces/{appspace}/appnodes .
