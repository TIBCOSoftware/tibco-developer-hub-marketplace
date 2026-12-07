# Developer Hub: TIBCO Developer Hub Overview (Part 2)

## Rollback TIBCO Developer Hub Capability

This topic describes how to roll back TIBCO Developer Hub to a previously installed compatible version after an upgrade. It also outlines important considerations regarding data during the rollback process. 

Before you begin 
You must have Manage Capability permission. For more information, see Permissions . 

Procedure 
- Click the Data Planes menu from the sidebar and click Go to Data Plane to navigate to the data plane details page. 

- Click on Date plane configuration . 

- Navigate to the Upgrade/Rollback page. 

- Click the Rollback button for the available rollback versions. 

- Select the checkbox and click Yes, rollback to confirm.
Wait a few minutes for the capability to roll back. 

What to do next After completing the rollback, you will see the message Rollback Completed Successfully. On TIBCO Developer Hub Details, you can view rollback version details, such as the developer hub name, version name, host name, and Kubernetes secret object name. Click Go to Developer Hub to see the rollback version instance. Click Go back to the Capability Instance page to see the rollback version details. 

## Rollback Considerations 

You can rollback to specific compatible versions of Developer Hub that you previously provisioned. If any Developer Hub version's Backstage is upgraded, rollback is disabled for previous versions. 

No data is lost during the rollback process. However, if any Developer Hub version's PostgreSQL database is upgraded to a major version and you use a storage class while provisioning Developer Hub, data loss can occur. If you add or modify any data after the upgrade, this new data will be lost during a rollback. The data state will revert to the nearer previous PostgreSQL version, as each major PostgreSQL version stores data in a specific folder within persistent storage. A major version upgrade creates a new data folder. 

For example, if you upgrade Developer Hub to 1.10.0, where Backstage is upgraded, you cannot roll back to any previous versions. Suppose you upgrade to 1.17.0 from 1.16.0, and previously upgraded from 1.15.0 to 1.16.0. If you add or modify data in 1.17.0, then roll back to 1.15.0, the newly added or modified data for 1.17.0 will be lost. The data state will change to the 1.16.0 data, as this is the nearer PostgreSQL previous version data state from 1.17.0, where a major version of PostgreSQL was upgraded. 

The following table provides detailed information: 

DevHub version Backstage version Was Backstage upgraded in this release? Possible versions to rollback PostgreSQL major version upgrade 

1.17.0 1.41.1 No 1.10.0, 1.11.0, 1.12.0, 1.13.0, 1.14.0, 1.15.0, 1.16.0 Yes 

1.16.0 1.41.1 No 1.10.0, 1.11.0, 1.12.0, 1.13.0, 1.14.0, 1.15.0 No 

1.15.0 1.41.1 No 1.10.0, 1.11.0, 1.12.0, 1.13.0, 1.14.0 No 

1.14.0 1.41.1 No 1.10.0, 1.11.0, 1.12.0, 1.13.0 No 

1.13.0 1.41.1 No 1.10.0, 1.11.0, 1.12.0 No 

1.12.0 1.41.1 No 1.10.0, 1.11.0 No 

1.11.0 1.41.1 No 1.10.0 No 

1.10.0 1.41.1 Yes NA No 

1.9.0 1.36.1 No 1.8.0, 1.7.0, 1.6.0 No 

1.8.0 1.36.1 No 1.7.0, 1.6.0 No 

1.7.0 1.36.1 No 1.6.0 No 

1.6.0 1.36.1 Yes NA No 

1.5.1 1.33.5 No 1.5.0, 1.4.0 No 

1.5.0 1.33.5 No 1.4.0 No 

1.4.0 1.33.5 Yes NA No 

1.3.0 1.28.4 Yes NA No 

1.2.0 1.25.0 Yes NA No 

1.1.0 1.21.1 Yes NA No 

1.0.0 1.11.1 No NA No


## Installing a Custom Version

You can install a custom version of TIBCO Developer Hub . 

Note: Upgrading to a new version of TIBCO Developer Hub can overwrite your currently installed custom version. 

Note: The installation of a custom version of TIBCO Developer Hub triggers from the following procedure. Potential issues that may arise need to be investigated directly on the Kubernetes cluster. Ensure that the provided container image exists, and the authentication information to retrieve this image is valid, and built using the correct version of the open source TIBCO Developer Hub repository. Using a different version of a custom image is not currently supported and may cause unintended issues. You can retrieve potential startup issues with the custom version from Pod logs. If any issue occurs, you can still access the previous version of TIBCO Developer Hub . 

Before you begin 
Follow the Installing a Custom Plug-in procedure steps to build and push the docker container. 

Procedure 
- Click the Data Planes menu from the sidebar.
Go to the data plane where you have provisioned TIBCO Developer Hub capability. Click the capability card to see the TIBCO Developer Hub Details. 
- To install your custom version, click Install a Custom Version . 
- On Install a Custom Version , enter the Version Name , Docker image URI , and Docker Image Pull secrets Name (optional) and click Next . 
- To confirm the installation of the custom TIBCO Developer Hub version, click Yes Install . 
- On Install your custom TIBCO Developer Hub , wait for a few minutes until installation completes. 
- To see your installed custom version instance, click Go to Developer Hub . To see the installed custom version details, click Go back to the Capability Instance page . 

What to do next On TIBCO Developer Hub Details , you can view installed custom version details like version name, Docker image URI , and Docker image pull secrets name . You can also see these details when changing the current custom version to a new one.


## Integrations

Integrations enable TIBCO Developer Hub to read or publish data (like software catalogs, technical documentation, and software templates) using external providers like GitHub. TIBCO Developer Hub supports different integrations as given below. 

- GitHub 

- TIBCO BusinessWorks 6 (Containers) 

- GitHub Apps 

- GitHub OAuth Apps 

You can also see Backstage Documentation to learn more about integrations. 

Subtopics


## Github

# GitHub 

TIBCO Developer Hub supports integration with GitHub, which can be used as a source to store all the catalog-related information, technical documentation, and more. It hosts software templates that can be used to create software projects from scratch. This means you can manage and store all the information in a single place and use it in your application. 

TIBCO Developer Hub uses a GitHub Organization to store all of its catalogs, technical documentation, and software templates. See Backstage Documentation to learn more about GitHub integration. 

## Personal Access Token 

A personal access token (PAT) enables authentication with GitHub APIs to access private repositories containing crucial data for building software catalog. It also helps in accessing data from GitHub, creating projects from software templates, and storing them in new repositories created as a result of template invocation. You can link both public and private repositories to your developer hub. 

The personal access tokens (PAT) are of two types: 

- Individual PAT - For accounts that an individual manages. 

- Organizational PAT - For accounts managed by an organization. For example, you are an enterprise and have a developer hub that serves various software catalogs and templates. So, this information needs to reside in one location. 

## Adding Personal Access Token 

The personal access token (PAT) is a part of the app-config associated with your application. Ensure the below structure is added in your custom config file while provisioning. 

The above image shows the ${GITHUB_TOKEN} as an environment variable that gets replaced by an actual token value. The value gets replaced with the GITHUB_TOKEN variable that comes from the Kubernetes Secrets Object. 

## Permissions for GitHub Personal Access Token 

In your GitHub account, go to Settings , and click Developer Settings . From the personal access token, select the fine-grained tokens . Here, you can select on whose behalf the token is being generated. Select your organization that you want to link with the TIBCO Developer Hub , and complete the further steps. 

A fine-grained token helps to configure restricted access to your organization and its data. For example, you can configure read or write permissions to repositories, view administrative data, and manage members in a repository. These two types of permissions get assigned to a personal access token: 

- Organization permissions 

- Repository permissions 

The following is the minimum set of permissions required to integrate the TIBCO Developer Hub with GitHub. This helps you use a complete range of TIBCO Developer Hub features. 

Organization Permissions 

Permission Type Usage 

Administration Read & Write Admin access to an organization 

Custom Organization Roles Read & Write Create, edit, delete, and list custom organization roles. View system organization roles. 

Custom Repository Roles Read & Write Create, edit, delete, and list the custom repository roles. 

Events Read Only View events triggered by an activity in an organization. 

Members Read & Write Organization members and teams. Fetch or change members and teams in an organization. 

Organization Codespaces Read & Write Manage Codespaces for an organization. 

Variables Read & Write Manage Actions organization variables. 

Repository Permissions 

Permission Type Usage 

Actions Read & Write 

Administration Read & Write Required for repository - creation, deletion, updation, settings, teams, and collaborators. 

Codespaces Read & Write GitHub Codespaces is an instant, cloud-based development environment that uses a container to provide you with common languages, tools, and utilities for development. 

Commit Statuses Read & Write To fetch and make commits to a repository. 

Contents Read & Write Repository contents, commits, branches, downloads, releases, and merges. 

Environments Read & Write Manage repository environments. 

Metadata Read & Write Search repositories, list collaborators, and access repository metadata. 

Pull Requests Read & Write Pull requests and related comments, assignees, labels, milestones, and merges. 

Actions Read & Write Manage Actions repository variables. 

The following image covers all the required permissions to run your TIBCO Developer Hub (with GitHub integration). 

Note: While creating a personal access token, you can configure which permissions to enable at repository level and organization level. You can change it later from your GitHub development settings. 

## Integrating the TIBCO Developer Hub with GitHub 

To integrate the TIBCO Developer Hub with GitHub for running templates and registering components, perform the following steps. 

Procedure 
- Create a Kubernetes secret in your data plane where the TIBCO Developer Hub is installed. To create a Kubernetes secret, complete the following steps. 

- Create a YAML config file by including the below structure and replace the ${VARIABLES} with your own values. 
apiVersion: v1
kind: Secret
metadata:
name: tibco-hub-secrets
type: Opaque
stringData:
# replace with your values
GITHUB_TOKEN: $<your-token-name> 
- To create the Kubernetes Secret, run the following command replacing the <REPLACE-WITH-YOUR-DP-NAMESPACE> with a namespace of your data plane. 

- To create an application config file (YAML file) comprised of required configurations. Follow the Provisining or Update Configuration steps and replace the $[VARIABLES] with your own value. Refer to Backstage Documentation . 

Note: The following structure is for reference only. 

integrations:
github:
- host: github.com
# This is a Personal Access Token or PAT from GitHub. You can find out how to generate this token, and more information.
# About setting up the GitHub integration here: https://backstage.io/docs/getting-started/configuration#setting-up-a-github-integration
token: ${GITHUB_TOKEN} 

## Linking GitHub Organization to Developer Hub 

After creating and adding a personal access token to your developer hub instance, you will need to link your GitHub organization to import all data into your developer hub instance. Use the below structure and replace the org name with your-github-org-name . 
# Configure auto discovery of Catalog
catalog:
providers:
# https://backstage.io/docs/integrations/github/discovery#configuration
github:
<CUSTOM-PROVIDER-ID>:
organization: <your-GITHUB-org-name>
schedule: # optional; same options as in TaskScheduleDefinition
# supports cron, ISO duration, "human duration" as used in code
frequency: { minutes: 30 }
# supports ISO duration, "human duration" as used in code
timeout: { minutes: 3 }
initialDelay: { minutes: 0 }
rules:
- allow:
[
Component,
API,
Location,
Template,
User,
Group,
Domain,
System,
Resource,
]
rules:
- allow:
[
Component,
API,
Location,
Template,
User,
Group,
Domain,
System,
Resource,
] 

## Overcoming Throttling Issue by Rate Limiting 

GitHub rate limits API requests to 5,000 per hour (or more for Enterprise accounts). The default catalog backend refreshes data every 100 seconds, which issues an API request for each discovered location. 

If you have more than ~140 catalog entities, you may get throttled by rate limiting. You might see an error on the UI saying 403 Forbidden. Rate limit exceeded . 

The default catalog refresh interval can be updated by adding a config catalogRefreshDelayInSec . The default value for this config is set to 100 seconds. The lower limit is 100 seconds and the upper limit is 900 seconds. See Backstage Documentation to learn more.
