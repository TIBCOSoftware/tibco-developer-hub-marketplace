# Developer Hub: TIBCO Software Catalog (Part 1)

## TIBCO Software Catalog

TIBCO Software Catalog functions like a centralized system that maintains the track of ownership and metadata for all the software in your software ecosystem (such as websites, libraries, services, data pipelines, and more). 

The catalog is based on metadata yaml files stored with code, then visualized in TIBCO Developer Hub . The catalog helps teams manage and maintain the software they own. Teams gets a uniform view of all their software like services, libraries, websites, pipelines, and more. It further helps you discover all the components of your software. 

You can navigate the Catalog from the side panel. The catalog consists of a list of entities. An entity is the fundamental unit of the catalog that shows some piece of your software ecosystem. Entities can take a form of any software type such as system, domain, resource, or even users and groups. All entities follow a common data structure, but each entity Kind may have a different relationship to others, schema or semantics. To learn more about the catalog, see Backstage Documentation . 

Subtopics


## Templates

A template can help you create developer assets (a starting point for a developer) and create pieces of executable code (which can be deployed directly). 

A number of questions (defined in the template) are asked. Based on the answers (in the template), actions are run. You can implement custom actions (for example, creating a Flogo service or run a Jenkins job and more). 

To view all available templates, navigate to Create . Every template contains its description, owner, and tags. The Owner comprises organization details, ownership count of services, APIs, systems, and members of the organization. 

The following color codes define the type of a template. 

- service - (#13405B) 

- library - (#7DC95E) 

- website - (#1B998B) 

- integration - (#259BC2) 

- messaging - (#A74064) 

You can search the available templates, star them to add as favorites, and filter using categories and tags. 

If you provision the TIBCO Developer Hub without adding catalog location config, then you get the following three templates by default. 

- BWCE - Bookstore 

- Documentation Template 

- Flogo Call Service Template 

To create a component using templates, see Developing a New Component Using a Template . Additionally, refer to Backstage Documentation to learn more about templates. 

Subtopics


## Writing Templates

In the software catalog, you can see all the templates under the kind Template . You can create your own templates using a small yaml definition. It should describe the template and its metadata, along with some input variables that your template requires. Then, add a list of actions that the scaffolding service runs. To learn more about writing templates, see Backstage Documentation . 

## Using Secrets in Templates 

When creating your template, you can add a secret to ensure that all values are protected and inaccessible through the REST endpoint. You can do this by using the built-in ui:field: Secret . 

Also, when adding secrets in existing templates to add secrets, do not use ui:widget: password with ui:field: Secret . 

Note: It is not recommended to pass the secret value as an input while writing the template in fetch: template action, which prints the secrets in the log and commits the secret value to GitHub directly. The recommended way is only after completing the fetch: template step, to pass the secret directly to the required service (for example, a Jenkins plug-in). It ensures that the secret is not printed in the logs and can only be accessed from the backend.


## Registering an Existing Component

In the TIBCO Developer Hub, you can register entities like templates, import flows, APIs, components, resources, locations, and more, to the TIBCO Software Catalog . Even if a company is not managing the software (for example, SaaS offerings), they can still create components for tracking ownership. 

There are two ways to register a component. To register your component, follow any of one of these procedures. 

- Link to an Existing Entity File 

- Link to a Source Repository 

## Link to an Existing Entity File 

Procedure 
- Navigate to Develop and click Register Existing Component . 
- Enter the complete URL path to your entity file to start tracking your component, and click Analyze . 

The registering wizard analyzes the file, previews the entities, and adds them to the TIBCO Software catalog. 

## Link to a Source Repository 

Procedure 
- Navigate to Develop and click Register Existing Component . 

- The registering wizard discovers all catalog-info.yaml files in the repository, previews the entities, and adds them to the TIBCO Developer Hub catalog. If no entities are available, the registering wizard creates a pull request. It adds an example catalog-info.yaml and prepares the TIBCO Developer Hub catalog to load all entities once merging the pull request. 

Note: It is possible to name a catalog-info.yaml file however you want, but prefer to name it as catalog-info.yaml. 

- Enter the name of the create component and select the entity owner. Click the Use CODEOWNERS File as the Entity Owner checkbox. 

- Preview the pull request and entities and click Create PR . 

- Review all the details and finish registering. 

What to do next After registering, see these below topics to view and manage the entities in the catalog. 

- TIBCO Software Catalog 

- Managing Software Catalog Entities 
- Common Searching and Managing Features in the Catalog 

Additionally, see Backstage Documentation to learn more about registering a component.


## Developing a New Component Using a Template

You can develop a component and its documentation using the registered or already available scaffolding templates. 

Procedure 
- To use the template, go to Develop . You can also navigate this option as Develop on the Catalog page and on the Home page as Develop New Component . 

- Click Choose on the template you want to use. 

- Enter the form details and click Create . These questions differ based on the template that you choose. 

- After completing the questionnaire, the template runs according to the selected actions, build a source repository, and make the template entry in the developer hub. To view all the details of the registered component in the catalog, click Open in Catalog . 

What to do next You can view and manage the entities in the catalog, refer these below topic to learn more. 

- Managing Software Catalog Entities 

- Common Searching and Managing Features in the Catalog 

- Task List 

Additionally, refer to Backstage Documentation to learn more about creating a component using the template.


## Template Editor

To view the Template Editor , click the vertical ellipsis icon from the upper-right corner of Develop a new component and select the Template Editor . 

You can edit, preview, and try out templates and template forms using the Template Editor. 

On the upper-right corner of Template Editor, click the vertical ellipsis icon to view the following options: 

- Developing a New Component Using a Template 

- Installed Actions 

- Task List 

On the Template Editor, you can see the following options: 

- Load Template Directory 

- Edit Template Form 

- Custom Field Explorer 

## Load Template Directory 

Load a local template directory that allows you to edit and run your own templates. The results of your changes appear directly on the right side of the screen. 

## Edit Template Form 

You can preview, and edit a template form, either using a sample template or by loading a template from the catalog. The results of your changes appear directly on the right side of the screen. 

Procedure 
- To edit an existing template, click Edit Template Form . 

- Click the Load Existing Template dropdown and select a template. You see the yaml file of the template form and the UI. You can edit the template parameters and view how they render in the template form UI. 

## Custom Field Explorer 

You can view and use already installed custom fields extensions for the templates. From the Choose Custom Field Extension dropdown list, select a custom field. You can see the Field Options, Example Template Spec (YAML editor preview), and the custom field UI. These three field areas of the form change based on the custom field that you choose from the dropdown.


## Installed Actions

Templates come with several custom actions for fetching content, registering in the catalog, and other actions for creating and publishing a Git repository. 

To view the Installed Actions , click the vertical ellipsis icon from the upper-right corner of Develop a new component and select the Installed Actions . 

On the upper-right corner of Installed Actions, click the vertical ellipsis icon to view the following options: 

- Developing a New Component Using a Template 

- Template Editor 

- Task List


## Task List

On the Task Editor, you can see a history list of all the templates that ran in the past, view ownerships, and overview details of the template. 

To view the Task List , click the vertical ellipsis icon from the upper-right corner of Develop a new component and select the Task List . 

Field Activity 

Task ID A Task ID performs the activity test run on the template in Task Activity and shows the template registration status. 

Template Shows an overview of the registered template and its related docs. 

Created Shows the template registration timeline. 

Owner Shows an owner overview of the registered template. You can also view the owner information from the catalog. 

On the upper-right corner of Task List, click the vertical ellipsis icon to view the following options: 

- Developing a New Component Using a Template 

- Template Editor 

- Installed Actions


## Configurable Template Groups

By default templates are not grouped and rendered under the “Templates” group. 

You can configure the templates to be rendered under configured groups as per their tags. 

## Configuration while Provisioning or Updating Configuration 

Procedure 

Add the following code to the custom configuration file while provisioning or updating configuration of your TIBCO Developer Hub instance. 
templateGroups:
- name: Group1
tagFilters: ['bwce', 'techdocs']
- name: Group2
tagFilters: ['flogo'] 
For example , for the above configuration, templates having tags as ‘bwce’ or ‘techdocs’’ will be part of ‘Group1’ and templates having tags as ‘flogo’ will be part of ‘Group2’
