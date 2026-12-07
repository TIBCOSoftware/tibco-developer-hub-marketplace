# Developer Hub: TIBCO Software Catalog (Part 5)

## Common Searching and Managing Features in the Catalog

There are some common features that can help you manage entities in the TIBCO Software Catalog . To see the following features, navigate to Catalog . 

Note: Some features can vary based on the entity you select from the Kind dropdown. 

- Kind - You can search and use the required entities like component, template, resource, and more, using this dropdown. If you select any entity from the Kind dropdown, a catalog list of that entity opens in the catalog table with different information. Additional filter dropdowns, basic inline search, and column filtering help in finding the entity information. 

- Type - To find entity-related details, for example, services, library, organization type, URL, use the Type dropdown. 

- Lifecycle - You can view the stage of an entity in your software ecosystem like development, production, and more. It appears mainly in entities such as components, resources, APIs. 

- All/Owned/Starred - The catalog shows an entity Owned by the team and it is logged in members. To see all the entities across your software ecosystem, switch to All . You can star the frequently visited entities and locate easily in Starred . If you star any entity from the catalog list, you can view that entity in the snippet view of the Dashboard. 

- Tags - These are the key terms that can help you search the entity in the catalog. 

- View/Edit - You can see the entity in the source repository. To update the entity, click Edit . 

- Description - You can view the short information about the entity. 

- Unregister Entity - You can delete an entity outright from the catalog. Open the entity properties from a Name or System or Owner catalog columns. From the upper-right corner, click the vertical ellipses icon and click Unregister Entity . A warning message appears to confirm if you want to delete the entity. 

Note: If your TIBCO Developer Hub instance syncs with a GitHub Organization, entities come back after you unregister it. 

- Inspect Entity - Open the entity properties from a Name or System or Owner catalog columns. From the upper-right corner, click the vertical ellipses icon and click Inspect Entity . In Entity Inspector, you can view the overview details of an entity like identity, metadata, relations with ancestry, and colocated information. 

You can also copy the raw entity data as received from the catalog in JSON and YAML format. 

- Copy Entity URL - You can copy entity URL for use. Open the entity properties from the Name or System or Owner catalog columns. From the upper-right corner, click the vertical ellipses icon and click Copy Entity URL . 

Additionally, refer to Backstage Documentation to learn more about the catalog.


## Managing Software Catalog Entities

You can view and manage the individual entities in the catalog, see the below topics. Additionally, see Backstage Documentation to learn more. 

Subtopics


## Viewing and Managing Systems in the Catalog

With the system view, you can create the overall architecture of your system. It displays the interaction of various components (like integration flows, API, and messaging layers) with non-TIBCO components like databases, UIs, and other resources. 

If you select the System from the Kind dropdown, a catalog list of the systems opens in the catalog table with different columns. 

When you provision TIBCO Developer Hub without adding catalog location config, you get the following system - document-generation-system . 

There are Common Searching and Managing Features in the Catalog that can help you find the system you want to manage. 

You can search the key information of a system by using the following columns. 

## System Name 

This column shows the list of systems present in the catalog. Click any system name from the column to view the following details. 

- Service Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of the system in the View Source and technical documentation in the View TechDocs . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the system, where you can edit the about information. To view the changed metadata of a system, click the Schedule Entity Refresh icon. To view owner or domain information in detail, click the name of the owner or domain. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of system relations with other entities. To view the elaborated relations of the system, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified and Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Has Components - You can see the components list of the system. Click Component name or Owner name to see their information in details. 

- API - You can view a list of APIs associated with the system. Click API name or Owner name to their information in details. 

- Has Resources - You can view the resource list of the system. Click Resource name or Owner name to their information in details. 

- Diagram - You can view the relation diagram of a system with other entities. To view the elaborated relations, click View Graph . You can refer Relations to learn more about the entity relations. 

## Owner 

In the catalog table, if you click the owner name of the system, you can see the owner overview details like organization information, members, and ownership of other entities. Learn more about the owner from Viewing and Managing Groups in the Catalog .


## Viewing and Managing Domains in the Catalog

# Viewing and Managing Domains in Catalog 

If you select the Domain from the Kind dropdown, a catalog list of Domains opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the domain you want to manage. 

You can search the key information of a domain by using the following columns. 

## Domain Name 

This column shows the list of domains present in the catalog. Click any domain name from the column to view the following details. 

- Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of a domain in View SOURCE and technical documentation in View TECHDOCS . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the domain, where you can make the changes. To view the changed domain metadata, click Schedule Entity Refresh icon. To view owner information in detail, click the owner name. 

- Relations - This is a non-exhaustive and read-only list of relations between current entities and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of domain relations with other entities. To view the elaborated relations of the domain, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switch to see simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Has Systems - You can view the list of systems that covers under the domain. 

## Owner 

In the catalog table, if you click the owner name of the domain, you can see the owner overview details like organization information, members, and ownership of other entities. Learn more about owner from Viewing and Managing Groups in the Catalog .


## Viewing and Managing Components in the the Catalog

# Viewing and Managing Components in the Catalog 

If you select the Component from Kind dropdown, a catalog list of components opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find a component you want to manage. Also, refer to Backstage Documentation to learn more about components. 

You can search the key information of a component by using the following columns. 

## Component Name 

This column shows the list of components present in the catalog. Click any component name from the column to view the following details. 

- Service Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of the component in the View Source and technical documentation in the View TechDocs . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the component, where you can make the changes. To view the changed metadata of a component, click the Schedule Entity Refresh icon. To view owner information in detail, click the owner name. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of component relations with other entities. To view the elaborated relations of the component, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Links - You can view development resources, such as service URL, demos, code editor links, and more, that can help you learn more about the component. 

- Has Subcomponents - You can view the list of subcomponents that belongs to the entity location. 

- API - APIs are a first-class citizen and the primary way to discover existing functionality in the ecosystem. In API tab, these two types of APIs provide complete API details. 

- Provided API - This shows an array of entity references to the APIs that the component provided. 

- Consumed API - This shows an array of entity references to the APIs that the component consumed. 

- Dependencies - This shows a dependency relation of one entity on another entity. 

- Depends On Components - This show on the array of components on which the present component depends on. 

- Depends on Resources - This show on the array of resources on which the present component depends on. 

- Docs - You can view the technical documentation of the selected component. 

## System 

In the catalog table, if you click the system name of the component, you can see the system overview details like about, relations, has subcomponents and APIs. To view complete relations of a component in the system, click the Diagram tab. Learn more about the system from Viewing and Managing Systems in the Catalog . 

## Owner 

In the catalog table, if you click the owner name of the domain, you can see the owner overview details like organization information, members, and ownership of other entities. Learn more about the owner from Viewing and Managing Groups in the Catalog .


## Viewing and Managing Resources in the Catalog

If you select the Resource from Kind dropdown, a catalog list of the resources opens in the catalog table with different columns. There are Common Searching and Managing Features in the Catalog that can help you find the resource you want to manage. 

You can search the key information of a resource by using the following columns. 

## Component Name 

This column shows the list of resources present in the catalog. Click any resource name from the column to view the following details. 

- Service Overview - The overview tab is segmented into the following details. 

- About - You can view the source repository of the resource in the View Source and technical documentation in the View TechDocs . To edit the About section, click the Edit Metadata icon. This takes you to the source repository location of the resource, where you can make the changes. To view the changed metadata of a resource, click the Schedule Entity Refresh icon. To view owner information in detail, click the owner name. 

- Relations - This is a non-exhaustive and read-only list of relations between the existing entity and other entities. Each relation has a source, a target, and a type that shows what relation the source has with the target. Relations are commonly bidirectional, so that there is a pair of relation types each describing one direction of the relation. 

In Relations, you can see the simple view of resource relations with other entities. To view the elaborated relations of the resource, click View Graph . Use the search filters like max depth, kinds, relations, directions, and curve to find the entity relations. Use the Simplified or Merge Relation toggle switches to see the simple or complex relations view. You can scroll to zoom in and zoom out and move around the relations diagram. Click to change the active node. To navigate the entity, press the Shift+Click button. 

- Links - You can view development resources, such as service URL, demos, code editor links, and more, that can help you learn more about the resource. 
- Has Subcomponents - You can view the list of subcomponents that belongs to the resource. 

- Docs - You can view the technical documentation of the selected resource. 

## System 

In the catalog table, if you click the system name of the resource, you can see the system overview details like about, relations, has resources, has subcomponents and APIs. To view complete relations of the resource in the system, click the Diagram tab. Learn more about the system from Viewing and Managing Systems in the Catalog . 

## Owner 

In the catalog table, if you click the owner name of the resource, you can see the owner overview details like organization information, members, and ownership of other entities. Learn more about the owner from Viewing and Managing Groups in the Catalog .
