# Control Tower: Control Tower Data Plane: Products (Part 10)

## Configuring Applications

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 5 (BW5) on-premise let
you read and change the configuration of deployed applications, process archives, service
instances, engines, and repository instances, and let you manage global variables. Use the
operations in this section from a pipeline to capture the current configuration of a
deployment, write the required values back, and control engine statistic collection. 

Note: Every operation in this section is scoped to a
data plane. The {dataPlaneId} path parameter routes the request
to the correct on-premise data plane, and the data plane credential is resolved on the
server from that identifier and your Bearer token. 

## API for Updating an Application Configuration 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/applications/{appName}/configuration API to update the general configuration of a deployed TIBCO BusinessWorks™ 5 (BW5)
application, including its description, contact, maximum deployment revision, and display
name. 

The application is identified entirely by the path parameters, so machineName is resolved on the server from the domain when it is
omitted from the body. 

The request body carries only the configuration values that you want to change. 

Note: If name is omitted
from data , the display name defaults to the appName supplied in the path. Set a different value only when
you intend to rename the application. 

To update an application configuration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String path Yes The application (deployment) name. 

machineName String body No The machine (Hawk agent) that owns the application, which is resolved on
the server from the domain when omitted. 

data Object body No The configuration values to set, which can include name (the application display name), description , contact , and maxDeploymentRevision (the number of deployment
revisions to retain). 

## API for Viewing Application Variables 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/variables/{type} API to retrieve the variables of a BW5 deployment for the scope named by the type path parameter. 

When type is engine , use archiveFile to scope the result to a single process archive. 

Use the key values that this operation returns for type=global as the map keys when you save global variables with POST /v1/ct/{dataPlaneId}/domains/{domain}/global-variables/save . 

To view the variables of a deployment, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

type String path Yes The variable scope to read, where global returns
global variables (GV), engine returns engine (module
and service) variables (EV), and repository returns
repository variables (RV). One of: global , engine , repository . 

machineName String query Yes The machine (Hawk agent) name for the domain. 

appName String query Yes The application name. 

archiveFile String query No The BW process archive name that scopes the engine variables, used only
when type is engine . 

## API for Viewing the Engine Control Configuration 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/engine-control API to
retrieve the engine control configuration and the statistics collector destination of a
deployed BW5 service instance (engine). 

The engine is identified by appName together with processArchiveName and serviceInstanceName , both of which can be obtained from the serviceInstances list returned by GET /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/details . 

Engine control is a per-service-instance setting, so an application with no deployed
service instances has no engine control configuration to return. 

Note: Although processArchiveName and serviceInstanceName are optional, supply serviceInstanceName to target a specific engine. An application
with no deployed service instances has no engine to address. 

To view the engine control configuration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain. 

appName String query Yes The application name. 

processArchiveName String query No The process archive (.par) name of the deployed engine, taken from the
service instance details. 

serviceInstanceName String query No The deployed service instance (engine) name, taken from the service
instance details and supplied either in the full display form "<agent> - <Process Archive>" or as the
trailing label alone. 

## API for Updating the Engine Control Configuration 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/engine-control API to
update the engine control configuration of a deployed BW5 service instance (engine). 

Read the current values with GET /v1/ct/{dataPlaneId}/domains/{domain}/engine-control , then
send the modified engineControlData object back. 

The engine is identified by the same combination of appName , processArchiveName , and serviceInstanceName that the read operation uses. 

Note: All three fields of engineControlData are required. Read the current configuration
first and send the complete object back with only the values that you want to change
modified. 

To update the engine control configuration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name for the domain. 

appName String body Yes The application (deployment) name. 

processArchiveName String body Yes The process archive (.par) name of the deployed engine. 

serviceInstanceName String body Yes The deployed service instance (engine) name, supplied either in the full
display form "<agent> - <Process Archive>" or as the
trailing label alone. 

engineControlData Object body Yes The engine control settings to write, comprising timeout (the graceful shutdown kill-job timeout in
milliseconds, for example "0" ), checkpoint (whether to wait for a checkpoint before
shutdown, "true" or "false" ), and statistics (whether statistic collection is enabled, "true" or "false" ), all
three of which are required and are sent as strings. 

## API for Starting or Stopping Engine Statistic Collection 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/engine-control/statistics API to start or stop the statistic collector of a deployed BW5 service instance
(engine). 

This operation is the on and off control behind the statistics setting of the engine control configuration. 

The engine is identified by the same combination of appName , processArchiveName , and serviceInstanceName that the engine control operations use. 

To start or stop engine statistic collection, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String body Yes The machine (Hawk agent) name for the domain. 

appName String body Yes The application (deployment) name. 

processArchiveName String body Yes The process archive (.par) name of the deployed engine. 

serviceInstanceName String body Yes The deployed service instance (engine) name, supplied either in the full
display form "<agent> - <Process Archive>" or as the
trailing label alone. 

enableStatisticCollection Boolean body Yes Set to true to start the statistics collector or false to stop it. 

## API for Saving Global Variables 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/global-variables/save API
to persist edited global variables for a BW5 deployment, or reset them to their default
values. 

Set type to "1" to apply the
values supplied in var , or to "-1" to
revert every global variable to its default value; both values are sent as strings. 

The var property is a map of global variable name to value,
for example { "MachinePort": "8999" } , and is not an array. Use
the key values returned by GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/variables/global as the map keys. 

When type is "-1" , every global variable of the deployment is reverted to its
default value and the var body is ignored. Read the current
values with GET /v1/ct/{dataPlaneId}/domains/{domain}/applications/variables/global before you reset them. 

To save global variables, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String body Yes The application name. 

machineName String body Yes The machine (Hawk agent) name for the domain. 

type String body Yes The action to perform, sent as a string, where "1" saves the values supplied in var and "-1" resets all
global variables to their default values. One of: "1" , "-1" . 

var Object body No A map of global variable name to the value to set, required when type is "1" and ignored
when type is "-1" . 

## API for Viewing a Process Archive Configuration Section 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/{section} API to retrieve one configuration section of a process archive (.par) within a BW5
deployment. 

The section path parameter selects the section that is
returned: general returns the general settings, target machine
configuration, and fault tolerance group settings; advanced returns the engine variables, runtime variables,
checkpoint data repository resource list, and per-process configuration; and failure-count returns the process failure handling settings. 

The process archive is identified by the query parameters, and what you get back
depends on the section that you request. 

To view a process archive configuration section, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

section String path Yes The configuration section to read, where general covers the general settings, target machines,
and fault tolerance group, advanced covers the engine
and runtime variables, checkpoint data repository, and per-process
configuration, and failure-count covers process
failure handling. One of: general , advanced , failure-count . 

machineName String query Yes The machine (Hawk agent) name hosting the service instance. 

appName String query Yes The name of the deployed application (EAR) that contains the process
archive. 

processArchiveName String query Yes The name of the process archive (.par) within the deployment. 

## API for Saving a Process Archive Configuration Section 

Use the PUT /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/{section} API to save one configuration section of a process archive (.par) within a BW5
deployment. 

The data plane, domain, and section come from the path, and the body carries the
remaining identity fields together with the updated settings of the selected section. 

Send generalConfig , targetMachinesConfig , and ftGroupSettingsConfig for the general section; engineVariables , runtimeVariables , checkpointDataRepository , and processConfig for the advanced section; and maxProcessFailures and enableProcessFailureThreshold for the failure-count section. 

Read the current values with GET /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/{section} before you write them back. 

Note: A save of the advanced section can complete partially. HTTP 207 (Multi-Status)
indicates that some settings were applied and others failed, so inspect the response before
treating the save as complete. 

To save a process archive configuration section, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

section String path Yes The configuration section to update, where general covers the general settings, target machines,
and fault tolerance group, advanced covers the engine
and runtime variables, checkpoint data repository, and per-process
configuration, and failure-count covers process
failure handling. One of: general , advanced , failure-count . 

machineName String body Yes The machine (Hawk agent) name hosting the service instance. 

appName String body Yes The name of the deployed application (EAR) that contains the process
archive. 

processArchiveName String body Yes The name of the process archive (.par) within the deployment. 

generalConfig Object body No The general section settings to write, comprising name , additionalRequiredComponents , description , and enableService . 

targetMachinesConfig Array body No The target machine entries of the general section, each comprising container , deploymentStatus , software , machine , ftWeight , serviceInstance , and type . 

ftGroupSettingsConfig Object body No The fault tolerance group settings of the general section, comprising activationIntervalMs , runFaultTolerant , heartBeatIntervalMs , and activationDelayMs . 

engineVariables Array body No The engine (.tra) variables of the advanced section. 

runtimeVariables Array body No The runtime global variables of the advanced section. 

checkpointDataRepository Object body No The checkpoint data repository of the advanced section. 

processConfig Array body No The per-process configuration of the advanced section. 

maxProcessFailures String body No The maximum number of allowed process failures, belonging to the
failure-count section and sent as a string, for example "5" . 

enableProcessFailureThreshold String body No Whether the process failure threshold is enabled, belonging to the
failure-count section and sent as the string "true" or "false" . 

## API for Listing Target Machines for a Process Archive 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/target-machines API to list the target machines, that is the containers and service instances, on which a
process archive can be deployed. 

The process archive is identified by the query parameters. 

Use this list to choose the targetMachinesConfig entries that
you send to the general section of PUT /v1/ct/{dataPlaneId}/domains/{domain}/process-archives/config/{section} . 

To list the target machines of a process archive, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name hosting the service instance. 

appName String query Yes The name of the deployed application (EAR) that contains the process
archive. 

processArchiveName String query Yes The name of the process archive (.par) within the deployment. 

## API for Viewing the Repository Instance Configuration 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/repo-instance-config API
to fetch the repository instance configuration of a BW5 deployment for a specific
repository transport. 

The configuration is stored per transport, so the transport that you request must be
one that is actually configured for the domain and deployment. 

Most on-premise domains use local , which is the default; http and rv apply only to domains
whose Hawk transport is TIBCO Rendezvous. 

Note: Requesting a transport that is not configured
for the deployment fails with an error while fetching the repository instance
configuration. 

To view the repository instance configuration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

machineName String query Yes The machine (Hawk agent) name for the domain. 

appName String query Yes The application name. 

transport String query No The repository transport to read, which must be configured for the
deployment. One of: local , http , rv . Defaults to local . 

## API for Saving the Repository Instance Configuration 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/repo-instance-config/save API to persist the repository instance configuration of a BW5 deployment. 

The body carries the configuration values to write. 

Read the current values with GET /v1/ct/{dataPlaneId}/domains/{domain}/repo-instance-config first, and write back to a transport that is configured for the deployment. 

To save the repository instance configuration, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

appName String body Yes The application name. 

machineName String body Yes The machine (Hawk agent) name for the domain. 

transport String body No The repository transport to write, which must be configured for the
deployment and is typically local on-premise; http and rv apply only to
TIBCO Rendezvous domains. One of: local , http , rv . 

## API for Viewing a Service Instance Configuration Section 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/config/{section} API to retrieve one configuration tab of a BW5 service (archive) instance. 

The section path parameter selects the tab that is returned: general covers the host machine, software, operating system, and
the contact and description metadata; server-settings covers the thread count, flow limit, activation
and peer limits, and related engine tuning; graceful-shutdown covers whether graceful shutdown is enabled and
the maximum wait time for in-flight jobs to drain; and advanced covers the runtime and global variables. 

Identify the instance with the data plane, domain, machine, application, process
archive, and archive instance. 

Note: Although processArchiveName is declared optional, supply it for every
section. It is the archive locator that each of the four sections reads. 

To view a service instance configuration section, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

section String path Yes The configuration tab to read, where general covers the host machine, software, operating
system, and contact and description metadata, server-settings covers the thread count, flow limit,
activation and peer limits, and related engine tuning, graceful-shutdown covers whether graceful shutdown is
enabled and the maximum wait time for in-flight jobs, and advanced covers the runtime and global variables.
One of: general , server-settings , graceful-shutdown , advanced . 

machineName String query Yes The machine (Hawk agent) name hosting the service instance. 

appName String query Yes The application name. 

processArchiveName String query No The name of the process archive (.par) within the deployment, which is
needed for all of the general, server-settings, graceful-shutdown, and advanced
sections. 

archiveInstanceName String query Yes The name of the service (archive) instance within the process
archive. 

## API for Saving a Service Instance Configuration Section 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/config/{section} API to persist one configuration tab of a BW5 service instance. 

The section path parameter selects the tab that is written,
and the instance locator and the updated fields are supplied in the body. 

The body fields are section-specific: general carries contact and description ; server-settings carries generalSettings , javaSettings , and NTSettings ; graceful-shutdown carries killJobTimeout and waitForCheckPoint ; and advanced carries config . Every section
identifies the archive with processArchiveName . 

Read the current values with GET /v1/ct/{dataPlaneId}/domains/{domain}/service-instances/config/{section} before you write them back. 

In the advanced section, setting isReset to true within config resets the runtime variables of the instance to their
defaults and the variables array is ignored. 

To save a service instance configuration section, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name that the operation is scoped to, which
can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

section String path Yes The configuration tab to save, where general covers the host machine, software, operating
system, and contact and description metadata, server-settings covers the thread count, flow limit,
activation and peer limits, and related engine tuning, graceful-shutdown covers whether graceful shutdown is
enabled and the maximum wait time for in-flight jobs, and advanced covers the runtime and global variables.
One of: general , server-settings , graceful-shutdown , advanced . 

machineName String body Yes The machine (Hawk agent) name for the domain. 

appName String body Yes The application name. 

processArchiveName String body Yes The process archive (.par) locator, which is used for every section. 

archiveInstanceName String body No The service instance (archive instance) name, for example Process Archive . 

contact String body No The contact recorded for the instance, belonging to the general
section. 

description String body No The description recorded for the instance, belonging to the general
section. 

generalSettings Object body No The engine general settings of the server-settings section, comprising startOnBoot , threadCount , maxLogFileCount , maxLogFileSize , and enableVerboseTracing . 

javaSettings Object body No The JVM settings of the server-settings section, comprising initHeapSize , maxHeapSize , threadStackSize , prependToClasspath , and appendToclasspath . 

NTSettings Object body No The Windows service settings of the server-settings section, comprising startupType , runsAsNT , login , and password . 

killJobTimeout String body No The kill-job timeout in milliseconds, belonging to the graceful-shutdown
section. 

waitForCheckPoint String body No Whether to wait for a checkpoint before shutdown, belonging to the
graceful-shutdown section and sent as the string "true" or "false" . 

config Object body No The runtime variables to write for the advanced section, comprising isReset (reset the runtime variables to their
defaults) and variables (the runtime variables to
set).
