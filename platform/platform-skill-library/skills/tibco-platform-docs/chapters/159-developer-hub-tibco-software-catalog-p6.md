# Developer Hub: TIBCO Software Catalog (Part 6)

## Viewing and Managing APIs

APIs helps large software ecosystems to scale. Therefore, APIs are a first-class citizen in the TIBCO Developer Hub model and the primary way to discover existing functionality in the ecosystem. It supports searching, documenting, and indexing all APIs so you can use them easily. Refer to Backstage Documentation to learn more about APIs. 

## Navigating an API 

In TIBCO Developer Hub , you can navigate APIs in two ways. 

- From side panel APIs menu. 

- From the side panel Catalog menu, click the Kind dropdown and select API . 

By using both ways, you can view a list of all the available APIs in your software ecosystem. 

## Creating or Registering an API 

You can register an API using the similarly like Registering a Component . Navigate to APIs , then click Register Existing API to open the registration form. To view the list of registered APIs, see Catalog . 

## Viewing and Managing APIs in the Catalog 

If you select the API from Kind dropdown, a catalog list opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the API you want to manage. 

You can search the key information of an API by using the following columns. 

API Name 

This column shows the list of resources present in the catalog. Click any API name from the column to view the following details. 

- Service Overview - The overview tab is segmented into the following details. 

- About - You can see the source repository of the resource in the View Source and technical documentation in the View TechDocs . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the resource, where you can make the changes. To view the changed metadata of a resource, click the Schedule Entity Refresh icon. To view owner information in detail, click the owner name. To view system information in detail, click the system name. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of API relations with other entities. To view the elaborated relations of the API, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Links - You can view development resources like service URL, demos, code editor links, and more, that can help you learn more about the API. 
- Providers - You can view a list of entities where you provided the API. 
- Consumers - You can view a list of entities where you consumed the API. 

- Definition - Definition lets you invoke the service. You can view the API definition in the Swagger UI. To view the JSON file of the API, click the Raw tab. To copy the file, click the Copy icon. 

System 

In the catalog table, if you click the system name of the API, you can see the system overview details like about, relations, has resources, has subcomponents and APIs. To view complete relations of the API in the system, click the Diagram tab. Learn more about the system from Viewing and Managing Systems in the Catalog . 

Owner 

In the catalog table, if you click the owner name of the API, you can see the owner overview details like organization information, members, and ownership of other entities. Learn more about the owner from Viewing and Managing Groups in the Catalog .


## Viewing and Managing Templates in the Catalog

If you select the Template from the Kind dropdown, a catalog list of templates opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the template you want to manage. 

You can search the key information of a template by using the following columns. 

## Template Name 

This column shows the list of templates present in the catalog. Click any template name from the column to view the following details. 

Service Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of the template in the View Source and technical documentation in the View TechDocs . To start creating a component using the selected template, click Launch Template . This takes you to the template form. See Developing a New Component Using a Template . 

To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the template, where you can make the changes. To view the changed metadata of a template, click the Schedule Entity Refresh icon. To view owner information in detail, click the owner name. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of template relations with other entities. To view the elaborated relations of the template, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Links - You can view development resources, such as service URL, demos, code editor links, and more, that can help you learn more about the template. 
- Has Subcomponents - You can view an entity reference to another component of which the template is a part. 

- Docs - You can view the technical documentation of the selected template. See Viewing and Managing Docs .


## Viewing and Managing Groups in the Catalog

If you select the Group from Kind dropdown, a catalog list of groups opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the group you want to manage. 

You can search the key information of a group by using the following columns. 

## Group Name 

This column shows the list of groups present in the catalog. Click any group name from the column to view the following details. 

- Group Overview - The overview tab is segmented into the following details. 

- About the Organization - You can view the group details like email information, parent, and associated child groups. Click the child group name to view its details. To edit the About Organization, click the Edit Metadata icon. This takes you to the source repository location of the group, where you can make the changes. To view the changed metadata of the domain, click the Schedule Entity Refresh icon. 

- Ownership - You can view the count of Services, APIs, Components, Systems, and so on, the group owns. To view the complete list in the catalog, click any entity name. Use the toggle switch to view the direct relations or aggregated relations of entities within the group. 

- Members - You can view the members of the group with their email information. To view the user information in detail, click the name of the user. 

Note: From TIBCO Control Plane , you can manage the group permissions of TIBCO Developer Hub . All the assigned permissions of the group also apply to its members. You cannot modify the individual member permissions as they are part of the group.


## Viewing and Managing Users in the Catalog

If you select the User from the Kind dropdown, a catalog list of the users opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the user you want to manage. 

You can search the key information of a user by using the following columns. 

## User Name 

This column shows the list of users present in the catalog. Click any name of the user from the column to view the following details. 

User Overview 

The overview tab is segmented into the following details. 

- About the User - You can see the group name the user belongs to. Click the group name to view in details. To edit the user information, click the Edit Metadata icon. It takes you to the source repository location of the user, where you can make the changes. 

- Ownership - You can view the count of services, APIs, components, systems, and more, owned by the group. To view the complete list in the catalog, click any entity name. Use the toggle switch to view the direct relations or aggregated relations of entities within the group.


## Viewing and Managing Locations in the Catalog

If you select the Location from Kind dropdown, a catalog list of entity locations opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the location you want to manage. 

You can search the key information of a location by using the following columns. 

## Location Name 

This column shows the list of entity locations present in the catalog. Click any location name from the column to view the following details. 

- Service Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of the entity locations in the View Source and technical documentation in the View TechDocs . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the resource, where you can make the changes. To view the changed metadata of a resource, click the Schedule Entity Refresh icon. To view owner information in detail, click the owner name. Targets show a list of all the entity locations in the source repository. To view the YAML file of an entity location in the source repository, click the target path/URL. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the location of all entities. To view the elaborated relations of the resource, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Links - You can view development resources, such as service URL, demos, code editor links, and more, that can help you learn more about the entity location. 

- Has Subcomponents - You can view the list of subcomponents that belongs to the entity location. 

- Docs - You can view the technical documentation of the entities that location covers. See Viewing and Managing Docs .


## TIBCO Platform App Linking

# TIBCO Platform Application Linking 

You can link one or more running applications in the TIBCO Platform (for example, TIBCO BusinessWorks 6 (Containers) or Flogo apps) to a TIBCO Developer Hub component. This allows you to open the application detail page in the TIBCO Control Plane from the Components detail page. 

In the Software Catalog table, if the entity type is component , and it is associated with a platform tag (case-insensitive), then the TIBCO Platform application deployments section shows on the catalog detail page of that component. 

The following highlighted section shows a list of applications deployed in the TIBCO Control Plane and its respective data plane. 

TIBCO platform application deployments table shows a column for ‘Control Plane’ if controlPlaneName and controlPlaneUrl or ControlPlaneId is provided in one of the items the tibcoPlatformApps array configuration as described in detail below. Suppose for an item in the array neither controlPlaneName and controlPlaneUrl or ControlPlaneId is provided. In that case, default Control Plane name will shown as ‘Primary Control Plane’ and clicking on the link will redirect to Control Plane where the TIBCO Developer Hub is provisioned. 

To view the data plane details in TIBCO Control Plane, click the data plane name. 
To go to TIBCO Control Plane, click the Control Plane name. 
You can click the application name to view the application details in TIBCO Control Plane. 

## Configure TIBCO Platform Application Instance Links 

In the entity YAML file of the component, add the below configuration. 

Under the metadata section, tags should be added as an array that contains a platform tag and tibcoPlatformApps should be added as an array that must have the following properties: 

- appType - This shows the type of an app. The respective appType icon is visible under the Application column in the table. 

Note: Currently, the BW6 (Containers) and flogo apps are supported. 

- appName - The name of the application deployed in the TIBCO Control Plane . This is visible in the Application column. 

- dataPlaneName - The name of the data plane in the TIBCO Control Plane . This is visible in the Data Plane column. 

- dpId - The id of the data plane. This is used to redirect to the data plane link in the TIBCO Control Plane and to redirect to the application link deployed in the TIBCO Control Plane . 

- capabilityInstanceId - An id of the capability instance. This is used to redirect to the application link deployed in the TIBCO Control Plane . 

- appId - The id of the application. This is used to redirect to the application link deployed in the TIBCO Control Plane . 

- controlPlaneName - The name of the TIBCO Control Plane. This is visible in the Control Plane column if it exists. This should be provided along with controlPlaneUrl 

- controlPlaneUrl - The full URL of the additional TIBCO Control Plane. This is used to redirect to the TIBCO Control Plane. This should be provided along with controlPlaneName 

- controlPlaneId - The id of the secondaryControlPlane configured while adding secondaryControlPlanes configuration while provisioning/updating configuration. Refer to Adding multiple control planes section for more information. 

Note: Providing (controlPlaneName and controlPlaneUrl) or controlPlaneId is optional. If no item in the tibcoPlatformApps array is there, the Control Plane column will not be visible. 

## EMPTY State of TIBCO Platform Application Deployments 

If the entity type is component and contains the platform tag and there is no tibcoPlatformApps configuration found in the entity YAML file or it is a blank array that does not contain any applications, you see the empty state screen displaying the configuration steps to list the deployed applications in the TIBCO Control Plane .
