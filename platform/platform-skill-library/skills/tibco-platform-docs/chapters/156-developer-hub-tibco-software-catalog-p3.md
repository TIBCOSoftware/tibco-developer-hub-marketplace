# Developer Hub: TIBCO Software Catalog (Part 3)

## Importing a Component Using Import Flows

If you provision the TIBCO Developer Hub without adding catalog location config, then you get the following three Import Flows by default. You can use these registered import flow to import a new software component. 

These following examples can help you understand how the import flow works. 

- Import Flow for TIBCO BusinessWorks 6 (Containers) Projects 

- Import Flow for Flogo Projects 

## Import Flow for TIBCO BusinessWorks 6 (Containers) Projects 

To import a TIBCO BusinessWorks 6 (Containers) project, create an import yaml file (for example, import-flow-bwce.yaml ) where kind: template and ensure to add the following details: 

- Add this tag - 
tags:
- import-flow 
- Add steps and include the Installed Actions - 

- Extract Parameters - 
- id: extract
name: Extract Parameters
action: tibco:extract-parameters 
You can extract parameters in 4 ways - 

- XML (using JSONPath or xPath). See, xpath. 

- JSON (using JSONPath). See, JSONPath . 

- File (using RegEx). See, Regular Expressions . 

- Workspace (using RegEx) on the directory structure. See, Regular Expressions . 

- Create YAML - 
- id: createYaml
name: Create YAML
action: tibco:create-yaml 

You can refer the following example to understand how to create an import yaml file for TIBCO BusinessWorks 6 (Containers) projects. 
apiVersion: scaffolder.backstage.io/v1beta3
kind: Template
metadata:
name: import-flow-bwce
title: Import flow for BWCE projects
description: Import existing BWCE projects into TIBCO Developer Hub
tags:
- import-flow
- tibco
- template
- developer-hub
spec:
owner: group:default/tibco-imported
type: import-flow

parameters:
- title: Repository Location
required:
- repoUrl
properties:
repoUrl:
title: GitHub repository with Existing BWCE Project
type: string
ui:field: RepoUrlPicker
ui:options:
allowedHosts:
- github.com

- title: Fill in some steps
required:
- application
- owner
properties:
application:
title: BWCE Application
type: string
description: Name of the BWCE Application to import
owner:
title: Owner
type: string
description: Owner of the template
ui:field: OwnerPicker
ui:options:
allowedKinds:
- Group

# The import flow consists out of 4 steps:
# 1. Fetch the project from GitHub
# 2. Generate the Component YAML
# 3. Commit the Component YAML file back to the GitHub project branch creating a pull request
# 4. Register the Component in the catalog

steps:
- id: fetch
name: Fetch project
action: fetch:plain
input:
url: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo }}

- id: extract
name: Extract Parameters
action: tibco:extract-parameters
input:
failOnError: true
extractParameters:
bwce_project_name:
type: xml
filePath: ${{ parameters.application + "/" + parameters.application + ".application/.project" }}
# For xml type extractParameters both json path and xpath are supported
# jsonPath: $.projectDescription.name
xPath: string(/projectDescription/name)
bwce_project_description:
type: xml
filePath: ${{ parameters.application + "/" + parameters.application + ".application/.project" }}
# For xml type extractParameters both json path and xpath are supported
# jsonPath: $.projectDescription.comment
xPath: string(/projectDescription/comment)

# extractParameters type json, file and workspace also supported
# example_parameter1:
# type: json
# filePath: <File path>
# jsonPath: <Json path>
# example_parameter2:
# type: file
# filePath: <File path>
# regex: <Regex>
# example_parameter3:
# type: workspace
# onlyName: true
# directoryPath: <Directory path>
# regex: <Regex>

- id: createYaml
name: Create YAML
action: tibco:create-yaml
input:
# Add application name
outputFile: ${{ parameters.application + '/'+ parameters.application + "-bwce-catalog-info.yaml" }}
# outputFile: "bwce-catalog-info.yaml"
outputStructure:
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
# Output of the Extract Parameters action step will always be an array, so we are using first item from the array
name: ${{ steps.extract.output.bwce_project_name[0]}}
description: ${{ steps.extract.output.bwce_project_description[0] }}
tags:
- bwce
links:
- title: TIBCO Business Works
url: https://www.tibco.com/products/tibco-businessworks
annotations:
github.com/project-slug: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo }}
backstage.io/techdocs-ref: dir:.
spec:
type: bwce
lifecycle: production
owner: ${{ parameters.owner }}

# The import flow debug step, enable it for debugging

# - id: Log Debug
# name: Debug Log
# action: debug:log
# input:
# message: "Fetched the BWCE Skeleton template"
# listWorkspace: true
# bwce_project_name: ${{ steps.extract.output.bwce_project_name[0] }}
# bwce_project_description: ${{ steps.extract.output.bwce_project_description[0] }}
# repoUrl: ${{ parameters.repoUrl }}

- id: cpr
name: Create Pull Request in Current Repo
action: publish:github:pull-request
input:
repoUrl: ${{ parameters.repoUrl }}
update: true
branchName: ${{ parameters.application.replace("/", ".") }}
title: ${{ parameters.application }}
description: This PR adds a Component YAML to this Repository.

# Optionally you can leave this step out, if your developer hub synchronize with the GitHub organization
# When the pull request is merged, the component will be registered by the GitHub catalog provider, below is the example configuration
# catalog:
# providers:
# github:
# providerId:
# organization: '<organization>'
# catalogPath: '**/*catalog-info.yaml'
# schedule:
# frequency: { minutes: 30 }

- id: register
name: Register
action: catalog:register
input:
catalogInfoUrl: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo + "/blob/" + parameters.application.replace("/", ".") + "/" + parameters.application + "/" + parameters.application +"-bwce-catalog-info.yaml" }}

output:
links:
# If you are not using register step above, remove the below Open in catalog link.
- title: Open in catalog
icon: catalog
entityRef: ${{ steps.register.output.entityRef }}
- title: Repository (Pull Request)
url: ${{ steps.cpr.output.remoteUrl }} 
After creating the import yaml file, follow the registering existing import flows steps to register the import-flow-bwce.yaml file. 

Note: You can customize the import flow project yaml file based on your requirements. The previously mentioned requirements are an example demonstration of how to import TIBCO BusinessWorks 6 (Containers) projects in the import flows. 

To import new software components from TIBCO BusinessWorks 6 (Containers) projects, use the following procedure. 

Procedure 
- Navigate to Import . 
- Click Choose to select the import flow for TIBCO BusinessWorks 6 (Containers) projects. 
- Fill out the following form details, such as host (GitHub), owner (GitHub organization name), repository name, and click Next . 
- Add the application name, and repository owner name and click Review . Review all the details and click Create . 

- Import flow runs based on the steps defined in the yaml file, for example, Extract Parameters, Create YAML, and more. 

- When running steps, a pull request gets created in the current (GitHub) repository. 
- After completing the import flow run, your (TIBCO BusinessWorks 6 (Containers)) component gets registered in the catalog. Click Open in catalog to see the registered component. To view the created pull request in the current repository, click Repository (Pull Request) . 

- To stop the run of import flow during the run, click Cancel . To rerun the import flow, click Start Over . 
- To check the running logs of import flow, click Shows Logs . Click Hide Logs to hide the import flow logs. You can also see the import flow run in the Task List .
These options are also available on the upper-right corner if you click the vertical ellipsis icon. Click the Hide/Show Button bar to hide or show these options. 

## Import Flow for Flogo Projects 

To import a Flogo project, create an import yaml file (for example, import-flow-flogo.yaml ) where kind: template and ensure to add the following details: 

- Add this tag - 
tags:
- import-flow 
- Add steps and include the Installed Actions - 

- Extract Parameters - 
- id: extract
name: Extract Parameters
action: tibco:extract-parameters 
You can extract parameters in 4 ways - 

- XML (using JSONPath or xPath). See, xpath. 

- JSON (using JSONPath). See, JSONPath . 

- File (using RegEx). See, Regular Expressions . 

- Workspace (using RegEx) on the directory structure. See, Regular Expressions . 

- Create YAML - 
- id: createYaml
name: Create YAML
action: tibco:create-yaml 

You can refer the following example to understand how to create an import yaml file for Flogo projects. 
apiVersion: scaffolder.backstage.io/v1beta3
kind: Template
metadata:
name: import-flow-flogo
title: Import flow for Flogo projects
description: Import existing Flogo projects into TIBCO Developer Hub
tags:
- import-flow
- tibco
- template
- developer-hub
spec:
owner: group:default/tibco-imported
type: import-flow

parameters:
- title: Repository Location
required:
- repoUrl
properties:
repoUrl:
title: GitHub repository with Existing Flogo Project
type: string
ui:field: RepoUrlPicker
ui:options:
allowedHosts:
- github.com

- title: Fill in some steps
required:
- application
- owner
properties:
application:
title: Flogo Application
type: string
description: Name of the Flogo Application to import
owner:
title: Owner
type: string
description: Owner of the template
ui:field: OwnerPicker
ui:options:
allowedKinds:
- Group

# The import flow consists out of 4 steps:
# 1. Fetch the project from GitHub
# 2. Generate the Component YAML
# 3. Commit the Component YAML file back to the GitHub project branch creating a pull request
# 4. Register the Component in the catalog

steps:
- id: fetch
name: Fetch project
action: fetch:plain
input:
url: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo }}

- id: extract
name: Extract Parameters
action: tibco:extract-parameters
input:
failOnError: true
extractParameters:
flogo_project_name:
type: json
filePath: ${{ parameters.application }}
jsonPath: $.name
flogo_project_description:
type: json
filePath: ${{ parameters.application }}
jsonPath: $.description

# extractParameters type xml, file and workspace also supported
# example_parameter1:
# type: xml
# filePath: <File path>
# xPath: <xpath>
# example_parameter2:
# type: file
# filePath: <File path>
# regex: <Regex>
# example_parameter3:
# type: workspace
# onlyName: true
# directoryPath: <Directory path>
# regex: <Regex>

- id: createYaml
name: Create YAML
action: tibco:create-yaml
input:
# Add application name
# outputFile: flogo-catalog-info.yaml
outputFile: ${{ parameters.application + "-flogo-catalog-info.yaml" }}
# outputFile: "catalog-info-flogo.yaml"
outputStructure:
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
name: ${{ steps.extract.output.flogo_project_name[0]}}
description: ${{ steps.extract.output.flogo_project_description[0] }}
tags:
- flogo
links:
- title: TIBCO Flogo Enterprise
url: https://docs.tibco.com/products/tibco-flogo-enterprise
annotations:
github.com/project-slug: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo }}
backstage.io/techdocs-ref: dir:.
spec:
type: flogo
lifecycle: production
owner: ${{ parameters.owner }}

# The import flow debug step, enable it for debugging

# - id: Log Debug
# name: Debug Log
# action: debug:log
# input:
# message: "Fetched the Flogo Skeleton template"
# listWorkspace: true
# flogo_project_name: ${{ steps.extract.output.flogo_project_name[0] }}
# flogo_project_description: ${{ steps.extract.output.flogo_project_description[0] }}
# repoUrl: ${{ parameters.repoUrl }}

- id: cpr
name: Create Pull Request in Current Repo
action: publish:github:pull-request
input:
repoUrl: ${{ parameters.repoUrl }}
update: true
branchName: ${{ parameters.application.replace("/", ".") }}
title: ${{ parameters.application }}
description: This PR adds a Component YAML file to this Repository.

# Optionally you can leave this step out, if your developer hub synchronize with the GitHub organization
# When the pull request is merged, the component will be registered by the GitHub catalog provider, below is the example configuration
# catalog:
# providers:
# github:
# providerId:
# organization: '<organization>'
# catalogPath: '**/*catalog-info.yaml'
# schedule:
# frequency: { minutes: 30 }

- id: register
name: Register
action: catalog:register
input:
catalogInfoUrl: ${{ "https://" + (parameters.repoUrl | parseRepoUrl).host + "/" + (parameters.repoUrl | parseRepoUrl).owner + "/" + (parameters.repoUrl | parseRepoUrl).repo + "/blob/" + parameters.application.replace("/", ".") + '/' + parameters.application + "-flogo-catalog-info.yaml" }}

output:
links:
# If you are not using register step above, remove the below Open in catalog link.
- title: Open in catalog
icon: catalog
entityRef: ${{ steps.register.output.entityRef }}
- title: Repository (Pull Request)
url: ${{ steps.cpr.output.remoteUrl }} 
After creating the import yaml file, follow the registering existing import flows steps to register the import-flow-flogo.yaml file. 

Note: You can customize the import flow project yaml file based on your requirements. The previously mentioned requirements are the example demonstration of how to import Flogo project in the import flows. 

To import new software components from Flogo projects, use the following procedure. 

Procedure 
- Navigate to Import . 
- Click Choose to select the import flow for Flogo projects. 
- Fill out the following form details, such as host (GitHub), owner (GitHub organization name), repository name, and click Next . 
- Add the application name, repository owner name, and click Review . Review all the details and click Create . 

- Import flow runs based on the steps defined in the yaml file, for example, Extract Parameters, Create YAML, and more. 

- When running steps, a pull request gets created in the current (GitHub) repository. 
- After completing the import flow run, your (Flogo) component gets registered in the catalog. Click Open in catalog to see the registered component. To view the created pull request in the current repository, click Repository (Pull Request) . 

- To stop the run of import flow during the run, click Cancel . To rerun the import flow, click Start Over . 
- To check the running logs of import flow, click Shows Logs . Click Hide Logs to hide the import flow logs. You can also see the import flow run in the Task List .
These options are also available on the upper-right corner if you click the vertical ellipsis icon. Click the Hide/Show Button bar to hide or show these options.


## Configurable Import Flow Groups

By default import flows are not grouped and rendered under the “Import Flows” group. We can configure the import flows to be rendered under configured groups as per their tags. 

## Configuration While Provisioning or Updating Configuration 

Add the following code to the custom configuration file while provisioning or Updating configuration of your TIBCO Developer Hub instance. 
importFlowGroups:
- name: Group1
tagFilters: ['bwce', 'bwce-5']
- name: Gro
tagFilters: ['flogo'] 
For example , For the above configuration, import flows having tags as ‘bwce’ or ‘bwce-5’ will be part of ‘Group’1 and import flows having tags as ‘flogo’ will be part of ‘Group2’.
