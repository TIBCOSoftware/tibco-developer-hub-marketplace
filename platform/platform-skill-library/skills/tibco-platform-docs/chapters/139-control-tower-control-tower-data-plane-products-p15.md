# Control Tower: Control Tower Data Plane: Products (Part 15)

## Managing Hawk Rulebases

The Control Tower CI/CD REST APIs for TIBCO BusinessWorks™ 5 (On-premise) let you
manage the TIBCO Hawk rulebases that monitor a BW5 administration domain. Use these APIs to
list, add, and remove rulebases at the machine (agent) level or on an individual deployed
process archive, selecting the level with the {scope} path
parameter. 

## API for Deleting Hawk Rulebases 

Use the DELETE /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} API to remove one or more Hawk rulebases at the given scope within a BW5 domain. 

Identify the rulebases to remove with either or both of the repeatable rulebases and rulebaseIds parameters;
at least one of the two is required, and supplying both removes the de-duplicated union of
the two sets. 

Pass the target descriptor as query parameters: machineName for
scope machine , plus appName and processArchiveName for scope process-archive . 

Prefer rulebaseIds when file names are not unique, because the
same file can be installed more than once at a scope and each occurrence carries its own
id. 

Ids supplied in rulebaseIds are forwarded without a name lookup and are not
applied as all-or-nothing. A batch that mixes installed and unknown ids removes the installed
ones and does not report the ones it ignored; only a batch in which no id at all is installed
fails. 

Note: Names supplied in rulebases are resolved to ids before anything is deleted, so a
name that is not installed at the scope causes the whole call to be rejected with nothing
removed. If that lookup cannot be completed at all, nothing is removed either; retry, or
delete by rulebaseIds to skip the lookup. 

To delete rulebases, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

scope String path Yes The rulebase scope, where machine targets the agent
(machine) level and process-archive targets an
individual deployed process archive (.par). One of: machine , process-archive . 

machineName String query Yes The machine (Hawk agent) name within the domain, which can be retrieved from
the domain topology returned by GET /v1/ct/{dataPlaneId}/domains . 

appName String query No The application name, required for scope process-archive , which can be retrieved using GET /v1/ct/{dataPlaneId}/applications . 

processArchiveName String query No The process archive (.par) name, required for scope process-archive . 

rulebases Array query No The rulebase file names to remove, as returned by GET /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} ,
repeated once per file; optional if rulebaseIds is supplied. 

rulebaseIds Array query No The rulebase ids to remove, taken from the id field of GET /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} ,
repeated once per id; optional if rulebases is supplied. 

## API for Viewing Hawk Rulebases 

Use the GET /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} API to list the Hawk rulebases installed at the given scope within a BW5 domain. 

For scope machine , supply machineName ; for scope process-archive , additionally supply appName and processArchiveName . 

Listing a scope that has no rulebases installed is not an error. 

Use this operation to obtain the rulebase names and ids accepted by DELETE /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} . 

To list the installed rulebases, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

scope String path Yes The rulebase scope, where machine targets the agent
(machine) level and process-archive targets an
individual deployed process archive (.par). One of: machine , process-archive . 

machineName String query Yes The machine (Hawk agent) name within the domain, which can be retrieved from
the domain topology returned by GET /v1/ct/{dataPlaneId}/domains . 

appName String query No The application name, required for scope process-archive , which can be retrieved using GET /v1/ct/{dataPlaneId}/applications . 

processArchiveName String query No The process archive (.par) name, required for scope process-archive . 

## API for Adding a Hawk Rulebase 

Use the POST /v1/ct/{dataPlaneId}/domains/{domain}/rulebases/{scope} API to upload and install a Hawk rulebase (.hrb) file at the given scope within a BW5
domain. 

Send the request as multipart/form-data with a file part that carries the rulebase and a payload part that carries the JSON target descriptor. 

The payload carries machineName , which is resolved server-side
when it is omitted, and for scope process-archive it additionally
carries appName and processArchiveName . 

The data plane and domain are taken from the path, and the DNS name of the target machine
is always resolved server-side. 

Note: The rulebase is always installed under the name
of the uploaded file part, and the payload has no field for overriding that name. The same
file can be installed more than once at a scope, with each occurrence carrying its own
id. 

To add a rulebase, you need the following parameters: 

Parameter Type In Required Description 

dataPlaneId String path Yes The data plane identifier that routes the request to the correct on-premise
data plane. 

domain String path Yes The BW5 administration domain name, which can be retrieved using GET /v1/ct/{dataPlaneId}/domains . 

scope String path Yes The rulebase scope, where machine targets the agent
(machine) level and process-archive targets an
individual deployed process archive (.par). One of: machine , process-archive . 

file File formData Yes The Hawk rulebase (.hrb) file to upload. 

payload Object formData Yes The target descriptor, supplied as a JSON string that can carry machineName , which is resolved server-side when it is
omitted, and that additionally carries appName and processArchiveName for scope process-archive .


## TIBCO ActiveMatrix BusinessWorks™ 6

## View Networks 

By clicking the BW6 running applications on the BW6 card, you can go to the Network Management page. All the available network cards are displayed on this page. Click any network card to navigate to the respective Domain page. Each network card displays the following details: 

- Product name 

- Product version 

- Network name (available BW6 network) 

Subtopics


## View Domains

A domain is a logical group that provides an isolated environment for applications and their resources. Runtime entities such as AppSpaces and AppNodes are contained within a domain. For more information, see Domains . 

The Domain Management tab displays all the domain cards for a particular network. Every domain card displays the count of the following entities available in the domain: 

- Applications 

- AppSpaces 

- AppNodes 

- Machines 

A global Machines button is provided at the top-right corner of the Domain Management page to display all the machines available in the selected network. For more information, see Machines (Global) . 

Subtopics


## Applications

An application is a collection of one or more modules and can be run in the run time. 

On the Domain card, click Applications to access the applications. On the Applications tab, the applications deployed in the selected domain are listed along with the following data: 

Field Description 

Application Name Application Name is the default name of the enterprise archive file. To view all the associated instances, services in that particular application along with its details, click the Application Name . To search for any application, click the Application Name tab. 

Version The version of the deployed application. 

AppSpaces The AppSpace to which the application is deployed. To search for the AppSpace, click the AppSpace tab. 

Status The deployment status provides the information about the success or failure of each deployed instance in the application. 
The information icon displays the detailed app instances' counts and statuses. (For example, 8 app instances are in the running state, 3 app instances need attention, and 2 app instances are stopped.) 

The search filter is applicable only for Application Name , Version , and AppSpace . 

Note: The data is not auto-refreshed. If you are on the same screen for a long time, click the Refresh icon. 

## Additional Details of the Selected Application 

The header displays the application name along with the application status next to it. Click Details next to the application status to view additional details of the selected application. 

- App Instances 

- Version 

- Profile 

- AppSpace 

- Job 

- Description 

- Process Monitor and Process Instrumentation status 

The Application page displays the following application-specific details: 

Field Description 

Processes The Processes tab lists all the ActiveMatrix BusinessWorks application process instances along with the process diagrams. 

App Details The App Details tab lists the details of the ActiveMatrix BusinessWorks application with the following information: 

- App Instances: It shows Name , Status , AppNodes , Config State , and Profile of the app instance. 

- AppNodes: It shows Name , Status , Config State , Up Time and Agents . For more information, see AppNodes . 

- Components: It shows Name , Process , AppNodes , Status , and Auto Start . 

Properties The Properties tab displays the ActiveMatrix BusinessWorks application properties with the following information: 

- General Properties: It shows the Property location, Type , and Actual Value of the general properties. 

- App Instance Properties: It shows the Property location, Type , and Actual Value of the app instance properties. On the App Instance Properties tab, you can also select the AppNode from the dropdown available in the top-left corner. 

- Job Tuning: It shows the Property name, Flow Limit , and Page Threshold . 

Tip: To redirect to the app instance properties, you can click the individual app instance. 

Endpoints The Endpoints tab displays the ActiveMatrix BusinessWorks application endpoints with the following information: 

- Endpoint URL: It shows the endpoint URL associated with the application. 

- HTTP Method: It shows the HTTP methods used for the REST APIs. For example, GET and POST. 

- Client Format: It shows the client format used for the REST APIs. For example, JSON. 

- Components: It shows the components available in the application. 

- Services: It shows the name of the specific service used. 

Tip: To redirect to the respective endpoints, you can click the individual Endpoint URL . 

Monitoring The Monitoring tab displays the ActiveMatrix BusinessWorks application monitoring statuses with the following information: 

- Process Instrumentation: It shows the Process Instance (Count) , Process Execution Time (Ms) , and Process Elapsed Time (Ms) . On the Process Instrumentation tab, you can also select the Process from the dropdown available in the top-left corner. 

- Activity Instrumentation: It shows the Activity Instance (Count) , Activity Execution Time (Ms) , and Activity Elapsed Time (Ms) . On the Activity Instrumentation tab, you can also select the Process from the dropdown available in the top-left corner. 

- Command History: It shows the Command Name , Command Parameters , Execution Status , Timestamp , and User . 

Execution History The Execution History tab displays the execution history of the deployed applications with the following information: 

- Instance ID: It shows the list of instance IDs of the deployed applications. 

- All Status: It shows the statuses of the application instances. 

- AppNode: It shows the AppNode associated with the application instance. 

- Start Time: It shows the start time for deploying the application. It is displayed in the following format: 

DD MMM YYYY HR:MIN 

- Duration: It shows the time taken (in milliseconds) for the application instance to deploy. 

- Evaluation Time: It shows the total evaluation time (in milliseconds) for all activities run in the process instance. 

- End Time: It shows the end time of the process instance. It is displayed in the following format: 

DD MMM YYYY HR:MIN 

Tip: 

- To view the activity details of a specific instance, click the Kebab menu next to the End Time field. 

- In the Execution History view, to select the specific instances for the required time range, click Filters . Then, apply the required filters. 

Audit History 
The Audit History tab records all user audit actions performed on the application after the Observability stack is configured. 

Note: O11y Observability full stack must be provisioned to view audit history. 

The following examples illustrate the Audit History tab and an individual audit record view: 

To view more detailed information, click an individual audit record.
