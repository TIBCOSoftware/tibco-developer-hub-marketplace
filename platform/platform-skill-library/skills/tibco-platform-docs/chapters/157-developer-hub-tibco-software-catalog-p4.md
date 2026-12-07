# Developer Hub: TIBCO Software Catalog (Part 4)

## Marketplace

TIBCO Developer Hub marketplace is a one-stop shop for developers on TIBCO Platform, where you can find and share documentation and assets with other developers. Also you can create new TIBCO assets based on templates, you can manage and view your build pipelines and running components. 

To access Marketplace, in TIBCO Developer Hub , click Marketplace menu in the left side navigation. 

Import flows are the same as templates with the tags: devhub-marketplace . You can install a marketplace item, which will create the catalog entities related to the marketplace item. 

New marketplace items are visible at the top and installed marketplace items are visible at the bottom of the list. 

To search for an available Marketplace item, use the search and filter options. Click on a Marketplace item to view the details. Users have the ability to bookmark preferred items in the Marketplace by adding them to their favorites. To easily locate these saved items later, the Marketplace interface includes a starred filter option. 

To install a marketplace item, click the Install button. Click on the Open button to navigate to the installed marketplace catalog entity in the catalog page. 

Note: Ensure that you allow all the catalog entities through catalog configuration rules to successfully install a marketplace entry. 

Add the following code to the custom configuration file when provisioning or updating configuration of your TIBCO Developer Hub instance to make Marketplace entries installable. 
catalog:
rules:
- allow:
[Group, Template, System, Domain, Location, Component, API, Resource]


## Integration Topology

The Integration Topology view gives you quick insight into your entire integration landscape. This provides you with a quick helicopterview of your entire information architecture. From the various entities in this view, you get quick access to more detailed information linked to these entities, like Documentation, APIs, Deployments, and more. 

The integration topology is built on top of Backstage's catalog graph plug-in. It customizes the node and edge labels to help visualize the relationships between entities, such as ownership, grouping, or API connections. Additionally, it provides detailed information about entities including type, name, description, documentation, source code, deployment status, and more. This makes catalog exploration productive and efficient directly within the topology view. 

Topology Page showing a complex system can be used to explore entity information and relationships. 

You can access and explore the topology view in two ways: 

Topology Page 

A standalone page that can be accessed via the side panel link. It provides a visualizer for your entities and their relationships. The viewer allows navigation through the catalog by selecting entity types or kinds, searching by entity name, or filtering for specific relationships. It also provides a switcher to switch between detailed topology view and classic graph view.The topology page also allows users to bookmark specific topologies for later access. A dropdown menu is available for selecting favorite topologies from a list, and the home page topology card also displays three favorites for quick access. 

Topology view showing entity details and relationships 

Topology Page showing a component with various filters to explore entity information and relationships 

Entity Details Page 

The entity details page has a card that displays the topology view of the current entity and its directly related entities. It also includes a view switcher to toggle between topology view and graph view and a link called View topology that navigates to the Topology page where users can explore the entity relationships in detail. 

Integration topology card embedded in the entity details page 

A zoomed-in entity node displays detailed information about its components and the links available for the user to explore further . 

When the lock detailed view is clicked, the detail view does not change on hovering, also when the details view is closed it can be retrieved again from this place. 

## Theme Customization 

The Topology Entity Node UI offers theme customization, entity icon customization, and status icon customization. All three customizations are optional and can be provided individually or together. 

To customize, update the catalog YAML for the entity as follows: 
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
name: 'component-name'
description: 'A description'
tibco.developer.hub/topology: # Optional
theme: # Optional - Provide either name or colors. If both are provided, colors will override the chosen theme.
name: 'purple' # Optional | Choose from the theme colors below or add custom colors using the `colors` property.
colors: # Optional - Can provide either one or both.
background: 'hsla(203, 100%, 78%, 1)' # Optional - Can use CSS color codes or named colors (https://developer.mozilla.org/en-US/docs/Web/CSS/named-color).
iconColor: 'hsla(233, 100%, 33%, 1)' # Optional
entityIcon: # Optional
icon: 'cloud' OR 'path/to/link1/icon.svg' # Material v4 icon name OR custom image (requires URL - can be of type SVG, PNG, or JPEG).
iconTooltip: 'Entity Icon' # Optional
statusIcon: # Optional - List of icons.
- icon: 'VerifiedUser' # Material v4 icon name OR custom image (requires URL - can be of type SVG, PNG, or JPEG).
iconColor: 'hsla(101, 78%, 41%, 1)' # Optional
iconTooltip: 'Security Scan Passed' # Optional
- icon: 'path/to/status/icon.svg' # Material v4 icon name OR custom image (requires URL - can be of type SVG, PNG, or JPEG).
iconColor: 'darkorange' # Optional
iconTooltip: 'Status Icon' # Optional
spec:
type: service
lifecycle: experimental
owner: owner-name 

## Provided Theme Colors 

The following theme colors are available: 

- pink 

- orange 

- yellow 

- green 

- pastelGreen 

- purple 

- navy 

- blue


## Self Service Flows

Self-service provides the building blocks to create customizable templates. You use these templates to design end-to-end flows for performing a series of actions on the TIBCO platform. This feature allows for modular task execution through platform APIs. It serves as an alternative to traditional pipeline workflows. For example, you can automate direct application deployment, import platform applications into Developer Hub, and enable the setup of B2B partners. 

Developer Hub UI updates facilitate the discovery of registered "self-service" templates. These updates include a dedicated Marketplace category and a new self-service page. The new page filters templates by a self-service tag. A "Self service flow" homepage card displays your bookmarked favorites. 

The feature introduces several custom actions and enhancements. These streamline platform management. 

- Core Custom Actions : You can execute actions such as writing simple text files to the workspace ( tibco:file:write ). You can also fetch API definitions using valid entity names ( tibco:fetch-api-file ). You execute platform API calls by specifying endpoints, payloads, and request methods. These methods include GET, PUT, or POST ( tibco:call-platform-api ). 

- Custom Form Controls : You leverage two custom form controls within your templates to enhance precision. These controls allow for selecting a specific Data plane. This Data plane associates with a designated control plane. You can also filter a Data plane based on a particular capability ID. This ensures more granular control over resource targeting. 

## Self Service Custom Scaffolder Actions Overview 

Custom scaffolder actions for Self Service flows integrate as a dedicated plugin module. This Developer Hub backend plugin registers unique template actions. These actions tailor for TIBCO platform workflows. They enable functionalities such as managing workspace files, executing authenticated platform API calls, and fetching API definitions from the catalog. 

Core Custom Actions 

## tibco:fetch-api-file 

This action retrieves an API definition from the Developer Hub catalog. It stores the definition in the scaffolder workspace. It is compatible with API entities. This action resolves definitions from Component entities via the providesApis field. 

Input Parameters 

Parameter Type Required Default Description 

name string Yes — Entity identifier (for example, my-api) 

path string Yes — Workspace destination path 

kind string No — Override for entity kind 

namespace string No default Entity namespace 

preferredApiType string No — Preferred type for multiple APIs 

Output Fields 

Field Type Description 

filePath string Full path to the written definition 

sourceEntity string Reference of the source API entity 

apiType string Detected API type (for example, openapi) 

Usage Example 
steps:
- id: fetch-api
name: Fetch API Definition
action: tibco:fetch-api-file
input:
name: my-rest-api
path: api-definition.yaml 

## tibco:call-platform-api 

The tibco:call-platform-api action facilitates calling any TIBCO platform APIs with robust authentication support. It is designed to be versatile, handling diverse payload types including structured JSON, multipart forms for complex file uploads, and standard URL-encoded data. This action automates the resolution of base URLs and authentication tokens through a tiered priority system, ensuring reliable connectivity across local development and production environments. Additionally, it features automated MIME type detection based on file extensions such as .zip, .json, or .flogo to streamline data transmission. Users can execute flows by specifying a target endpoint, a payload, and a request method such as GET, PUT, or POST. If the HTTP method is not explicitly defined, it defaults to GET. Furthermore, this action is compatible with other custom actions, allowing users to successfully run flows that combine file writing tasks with platform API calls. 

Base URL Determination 

Priority 

Source 

Protocol 

1 

baseUrl (Action Input) 

https:// 

2 

CP_DOMAIN (Env Var) 

http:// (Internal) 

3 

cpLink (App Config) 

https:// 

Authentication Token Logic 

Priority 

Token Source 

1 

cpToken (Action Input) 

2 

cpToken (Template Secrets) 

3 

TIBCOPlatformToken (App Config) 

Input Parameters 

Parameter Type Required Description 

endpoint string Yes Path to the API endpoint 

method string No HTTP verb (default: GET) 

body object No JSON payload for the request 

filePath string No Workspace file for upload 

Output Metadata 

Field Type Description 

status number The numeric HTTP response code 

data object The parsed JSON response payload 

baseUrl string The fully resolved URL used for the API call 

Usage Examples 
steps:
- id: get-status
action: tibco:call-platform-api
input:
endpoint: public/v1/health
requireAuth: false 

## tibco:file:write 

This action enables direct writing of string content to files. It works within the active scaffolder workspace. 

Input Parameters 

Parameter Type Required Description 

filePath string Yes Target workspace path 

content string Yes String payload to write 

overwrite boolean No Replace existing file 

Output Summary 

Field Type Description 

filePath string Full absolute destination path. 

size number Total file size calculated in bytes. 

Integration Example 
steps:
- id: create-config
action: tibco:file:write
input:
filePath: app-config.json
content: '{"env": "prod"}' 
Developer Environment Setup 

Configure the following within your local Developer YAML settings: 
cpLink: 'https://control-plane.local'
TIBCOPlatformToken: 'dev-token-string' 

Configuration Key Required Description 

cpLink Yes Default URL for platform interactions 

TIBCOPlatformToken Yes Static bearer token for development 

## TIBCO Platform Custom Form Fields Overview 

The Developer Hub provides a specialized suite of custom scaffolder field extensions. These tailor for the TIBCO platform. These extensions integrate dynamic form controls within templates. This facilitates seamless interaction with platform resources during the scaffolding process. 

By leveraging the platform API backend ( scaffolder-backend-module-platform-api ), these form controls offer real-time data fetching and filtering. This allows you to select specific platform entities. You select them directly within the Scaffolder UI. This ensures that template inputs are valid and contextually relevant. 

Field Extensions 

The following custom field extensions are available for use in template definitions: 

Extension Name ui:field Value Description 

DataplaneSelectorExtension DataplaneSelector A dropdown menu for selecting a data plane. 

CapabilitySelectorExtension CapabilitySelector A multi-functional selector that filters targets by health status. 

CapabilitySelector: Combined Selector Logic 

The CapabilitySelector extension provides a consolidated interface. It manages Data plane selection based on functional requirements. It automates several complex tasks. These streamline the deployment configuration: 

- Retrieves a comprehensive list of all registered platform Data planes. 

- Validates the status of capability instances via platform API health checks. 

- Filters the list to display only Data planes where all required capabilities are healthy (green status). 

- Automatically selects the first eligible Data plane and resolves its deployment host and URL. 

YAML Configuration 
properties:
deploymentTarget:
title: Select Deployment Target
type: object
ui:field: CapabilitySelector
ui:options:
requiredCapabilities:
- FLOGO
- BWCE 
Emitted Value Metadata 

Property Type Description 

dataplaneId string The unique identifier of the chosen data plane. 

capabilityId string The instance ID targeted for the deployment. 

dataplaneUrl string The resolved base URL for API interactions. 

Usage in Scaffolder Steps 
steps:
- id: deploy
action: tibco:call-platform-api
input:
baseUrl: ${{ parameters.deploymentTarget.dataplaneUrl }}
endpoint: 'public/v1/dp/builds' 
Primary Capability Resolution 

If you list multiple capabilities, the resolution logic prioritizes the first entry of type PLATFORM. This determines the deployment URL. Additional INFRA capabilities serve exclusively for filtering purposes. This ensures the environment meets all prerequisites. 

Error State Definitions 

Condition User Notification 

Zero matches found No data-planes with the required capabilities are available. 

Backend API error Specific error details returned from the platform request. 

Invalid config No required capabilities specified in template configuration.
