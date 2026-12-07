# BW6: Accessing the API Documentation with Swagger UI (Part 3)

## Managing Provisioned Software and Plug-ins

This section displays all the APIs available to manage the provisioned software and plug-ins for the TIBCO BusinessWorks6 (Containers) Capability. 

## API for Viewing the Provisioned TIBCO BusinessWorks6 (Containers) Versions 

Use the GET /v1/dp/bwceversions API to return a list of all the TIBCO BusinessWorks6 (Containers) versions provisioned on the data plane. This returns the base versions and the list of base image tags. 

METHOD Path Parameters 

GET 
None 

## API for Updating the TIBCO BusinessWorks6 (Containers) Version Tags 

Use the PUT /v1/dp/bwceversions/{versions}tags for updating TIBCO BusinessWorks6 (Containers) the version tags. 

To update the tags you need the Version parameter 

Version: The TIBCO BusinessWorks6 (Containers) base versions. 

METHOD Path Parameters 

PUT 

- Parameters: version (required) 

- Type: String 

## API for Adding Custom Base Image 

Use the PUT /v1/dp/bwceversions/{version}/custombaseimage API to add custom TIBCO BusinessWorks6 (Containers) base image from the data plane. 

Note: Before invoking this API, ensure the custom container image registry is configured for your subscription and it should be present in the container image registry. 

To add a TIBCO BusinessWorks6 (Containers) custom base image you need the Version parameter 

Version: The TIBCO BusinessWorks6 (Containers) base versions. To find the list of all provisioned versions on the data plane invoke the GET /v1/dp/bwceversions API. 

METHOD Path Parameters 

PUT 

- Parameters: version (required) 

- Type: String 

## API for Provisioning TIBCO BusinessWorks6 (Containers) 

Use the POST /v1/dp/bwceversions/{version} API to provision TIBCO BusinessWorks6 (Containers) on the data plane. 

To delete an application build you need the Version parameter 

Version: The TIBCO BusinessWorks6 (Containers) base versions. 

METHOD Path Parameters 

POST 

- Parameters: version (required) 

- Type: String 

## API for Deleting TIBCO BusinessWorks6 (Containers) 

Use the DELETE /v1/dp/bwceversions/{version} API to delete TIBCO BusinessWorks6 (Containers) from the data plane. 

Note: Ensure the TIBCO BusinessWorks6 (Containers) versions being deleted is not used by any other applications or builds. 

To delete an application build you need the Version parameter 

Version: The TIBCO BusinessWorks6 (Containers) base versions. To find the list of all provisioned versions on the data plane invoke the GET /v1/dp/bwceversions API. 

METHOD Path Parameters 

DELETE 

- Parameters: version (required) 

- Type: String 

## API for Deleting TIBCO BusinessWorks6 (Containers) Base Image Tag 

Use the DELETE /v1/dp/bwceversions/{version}/baseimages/{baseimagetag} API to delete TIBCO BusinessWorks6 (Containers) base image tags from the data plane. 

Note: Ensure the TIBCO BusinessWorks6 (Containers) versions being deleted is not used by any other applications or builds. 

To delete the base image tag, you need the following parameters: 

- Version: The TIBCO BusinessWorks6 (Containers) base versions. To find the list of all provisioned versions on the data plane invoke the GET /v1/dp/bwceversions API. 

- Base Image Tag: The TIBCO BusinessWorks6 (Containers) base image tag version. To find the list of all provisioned versions on the data plane invoke the GET /v1/dp/bwceversions API. 

METHOD Path Parameters 

DELETE 

- Parameters: version (required) 

- Type: String 

## API for Viewing the Provisioned Connectors 

Use the GET /v1/dp/connectors API to return a list of all the connectors provisioned on the data plane. 

METHOD Path Parameters 

GET 

- Parameters: filterKey, filterValue 

- Type: String 

## API for Provisioning Connectors 

Use the POST /v1/dp/connectors/{connector}/{version} API to provision the connectors on the data plane. 

To provision a connector, you need the following parameters: 

- Connector: The Connector Id 

- Version: The connector version 

METHOD Path Parameters 

DELETE 

- Parameters: connector (required) 

- Type: String 

- Parameters: version (required) 

- Type: String 

## API for Deleting Connectors 

Use the DELETE /v1/dp/connectors/{connector}/{version} API to delete connectors from the data plane. 

Note: Ensure the connector being deleted is not used by any other applications or builds. 

To delete a connector, you need the following parameters: 

- Version: The connector version 

- Connector: The Connector Id 

METHOD Path Parameters 

DELETE 

- Parameters: connector (required) 

- Type: String 

- Parameters: version (required) 

- Type: String 

## API for Updating Connector Tags 

Use the PUT /v1/dp/connectors/{connector}/{version}/tags API to update connector tags from the data plane. 

To update a connector tag, you need the following parameters: 

- Version: The connector version 

- Connector: The Connector Id 

METHOD Path Parameters 

DELETE 

- Parameters: connector (required) 

- Type: String 

- Parameters: version (required) 

- Type: String 

## API for Viewing the Namespaces 

Use the GET /v1/dp/namespaces API to return a list of all the namespaces on the data plane. 

METHOD Path Parameters 

GET 
None 

## API for Viewing the Provisioned Supplements 

Use the GET /v1/dp/supplements API to return a list of all the supplements provisioned on the data plane. 

METHOD Path Parameters 

GET 

- Parameters: filterKey, filterValue 

- Type: String 

## API for Exporting the Supplements 

Use the GET /v1/dp/supplements{connector} API to export the supplement for a connector on the dataplane. 

METHOD Path Parameters 

GET 

- Parameters: connector, supplementName 

- Type: String 

## API for Uploading Supplements 

Use the POST /v1/dp/supplements/{connector} API to upload the supplement for a connector on the data plane. 

To upload supplements, you need the following parameters 

Connector: The Connector Id 

Supplement name: The name of the supplement 

METHOD Path Parameters 

POST 

- Parameters: connector (required) 

- Type: String 

- Parameters: supplementName 

- Type: String 

## API for Deleting Connector Supplements 

Use the DELETE /v1/dp/supplements/{connector} API to delete connector supplements from the data plane. 

Note: Ensure the connector supplement being deleted is not used by any other applications or builds. 

To delete the connector supplements, you need the following parameters 

Connector: The Connector Id 

Supplement name: The name of the supplement 

METHOD Path Parameters 

DELETE 

- Parameters: connector (required) 

- Type: String 

- Parameters: supplementName 

- Type: String 

## API for Updating Supplement Tags 

Use the PUT /v1/dp/supplements/{connector/tags} API to update the supplement tags. 

To update the supplement tags, you need the following parameters 

Connector: The Connector Id 

Supplement name: The name of the supplement 

METHOD Path Parameters 

PUT 

- Parameters: connector (required) 

- Type: String 

- Parameters: supplementName 

- Type: String


## Managing Smart Engine

This section displays all the APIs available to manage smart engine for the TIBCO BusinessWorks6 (Containers) Capability. 

Note: For any APIs using the Namespace parameter, if you want to use a namespace different from the default data plane namespace, see Deploying App Outside Data Plane Namespace . 

## API for Enabling or Disabling Smart Engine 

Use the POST /v1/dp/apps/{appId}/instances/{instanceId}/smartengine API to enable smart engine for an application instance of a specified app Id. Use the DELETE /v1/dp/apps/{appId}/instances/{instanceId}/smartengine API to disable smart engine for an application instance of a specified app Id. 

To enable or disable an app, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

POST 

DELETE 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId 

- Type: String 

- Parameters: namespace 

- Type: String 

## API for Viewing a list of Smart Engine Report 

Use the GET /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports API to view a list of reports generated for a specific app instance. 

To view a list of smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

GET 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId 

- Type: String 

- Parameters: namespace 

- Type: String 

## API for Generating Smart Engine Report 

Use the POST /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports API to generate reports for app instances that have smart engine enabled. 

To generate a smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Namespace: The namespace where the application is deployed. 

- EngineData: Set the optional engineData parameter to true or false . 

METHOD Path Parameters 

POST 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId 

- Type: String 

- Parameters: namespace 

- Type: String 

- Parameters: engineData 

- Type: Boolean 

## API for Deleting all Smart Engine Report 

Use the DELETE /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports API to delete all smart engine reports generated for an app instance of the specified app Id. 

To generate a smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The application Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Namespace: The namespace of the data plane. 

METHOD Path Parameters 

DELETE 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId 

- Type: String 

- Parameters: namespace 

- Type: String 

- Parameters: engineData 

- Type: Boolean 

## API for Downloading a Smart Engine Report 

Use the GET /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports/{reportsId} API to generate reports for app instances that have smart engine enabled. 

To generate a smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The application Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Report Id: The report Id to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports/ method. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

DELETE 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId (required) 

- Type: String 

- Parameters: reportId (required) 

- Type: String 

- Parameters: namespace 

- Type: String 

## API for Deleting a Smart Engine Report 

Use the DELETE /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports/{reportsId} API to delete a smart engine reports generated for an app instance of the specified app Id. 

To generate a smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The application Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Report Id: The report Id to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/reports/ method. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

DELETE 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId (required) 

- Type: String 

- Parameters: reportId (required) 

- Type: String 

- Parameters: namespace 

- Type: String 

## API for Viewing a list of Smart Engine Triggers 

Use the GET /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/triggers API to generate a list of smart engine triggers for an app instance of the specific app Id. 

To view a list of smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

GET 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId 

- Type: String 

- Parameters: namespace 

- Type: String 

## API for Updating Smart Engine Triggers 

Use the PUT /v1/dp/apps/{appId}/instances/{instanceId}/smartengine/triggers/{triggerId} API to update the trigger settings for an app instance of the specific app Id. 

To view a list of smart engine report for an app instance, you need the following parameters: 

- App Id: The application Id. This can be retrieved using the GET /v1/dp/apps method. 

- Instance Id: The Id of the application instance to be accessed. This can be retrieved using the GET /v1/dp/apps/{appId}/instances method. 

- Trigger Id: The trigger ID to be updated for the specified app instance. 

- Namespace: The namespace where the application is deployed. 

METHOD Path Parameters 

PUT 

- Parameters: appId (required) 

- Type: String 

- Parameters: instanceId (required) 

- Type: String 

- Parameters: triggerId (required) 

- Type: String 

- Parameters: namespace 

- Type: String
