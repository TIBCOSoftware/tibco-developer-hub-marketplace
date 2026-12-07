# TIBCO Platform CLI (Part 6)

## TIBCO BusinessWorks 5 (Containers) Commands

## tibcop bw5ce:capability-info 

Show BW5 (Containers) Capability information from the data plane. 

USAGE 
tibcop bw5ce:capability-info [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>]
[--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Flag Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane URL 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> 
OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:capability-info tibcop bw5ce:capability-info --json 

## tibcop bw5ce:create-build 

Create a TIBCO BusinessWorks 5 (Containers) application build. The command expects application ear file, BW5 (Containers) base version and image tags as an input along with Connectors dependencies details. BW5 (Containers) version tags and connectors details can be retrieved by invoking respective commands to list provisioned software details. 

USAGE 
tibcop bw5ce:create-build EARFILE --bw5ce-version <value> --base-image-tag <value> [--json] [--no-warnings] [--config <value>]
[--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--request-json
<value>] [--custom-profile <value>] [--auto-provision] [-d] 
ARGUMENTS 

EARFILE: EAR file to be used for creating BW5 (Containers) app build 

FLAGS 

Flag Description 

--auto-provision Auto Provision 

--base-image-tag=<value> (required) BW5 (Containers) Version Base Image Tag 

--bw5ce-version=<value> (required) BW5 (Containers) Version 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--custom-profile=<value> Custom Profile file 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--request-json=<value> Request Payload JSON file 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:create-build --bw5ce-version <bw5ceVersion> --base-image-tag <baseimagetag> <earFile> tibcop bw5ce:create-build --request-json <requestPayloadJsonFile> --bw5ce-version <bw5ceVersion> --base-image-tag <baseimagetag> <earFile> tibcop bw5ce:create-build --request-json <requestPayloadJsonFile> --custom-profile <customProfileFilePath> --bw5ce-version <bw5ceVersion> --base-image-tag <baseimagetag> --auto-provision <earFile> 

## tibcop bw5ce:delete-app 

Delete BW5 (Containers) app from the data plane 

USAGE 
tibcop bw5ce:delete-app --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Flag Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:delete-app --app-id <appId> tibcop bw5ce:delete-app --app-id <appId> --namespace <namespace> tibcop bw5ce:delete-app --app-id <appId> --ns <namespace> 

## tibcop bw5ce:delete-build 

Delete an application Build. Please ensure the build to be deleted is not used by any applications. 

USAGE 
tibcop bw5ce:delete-build --build-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--build-id=<value> (required) BW5 (Containers) Application Build Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:delete-build --build-id <buildId> 

## tibcop bw5ce:delete-bw5ceversion 

Delete BW5 (Containers) from the dataplane. Please ensure the BW5 (Containers) version to be deleted is not used in any applications and builds 

USAGE 
tibcop bw5ce:delete-bw5ceversion --version <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--base-image-tag <value>] [-d] 
FLAGS 

Flag Description 

--base-image-tag=<value> BW5 (Containers) Version base image tag 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> (required) BW5 (Containers) Version 

EXAMPLES 
tibcop bw5ce:delete-bw5ceversion --version <version> tibcop bw5ce:delete-bw5ceversion --version <version> --base-image-tag <base-image-tag> 

## tibcop bw5ce:delete-connector 

Delete Connector from the dataplane. Please ensure the connector to be deleted is not used in any applications or builds 

USAGE 
tibcop bw5ce:delete-connector --version <value> --connector-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) BW5 (Containers) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> (required) BW5 (Containers) Connector Version 

EXAMPLES 
tibcop bw5ce:delete-connector --connector-id <connectorId> --version <version> 

## tibcop bw5ce:delete-supplement 

Delete Connector supplement from the dataplane. Please ensure the supplement to be deleted is not used in any applications or builds 

USAGE 
tibcop bw5ce:delete-supplement --supplement-name <value> --connector-id <value> [--json] [--no-warnings] [--config <value>] [--profile
<value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) BW5 (Containers) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--supplement-name=<value> (required) Supplement Name 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:delete-supplement --connector-id <connectorId> --supplement-name <supplementName> 

## tibcop bw5ce:deploy-app 

Deploy or upgrade a TIBCO BusinessWorks 5 (Containers) application using Build Id. The API lets you provide override app properties, profile, engine variables, resource limits for the pod, replicas or autoscaling configuration and network policy configurations while deploying or upgrading the app. An AppId in payload is mandatory only for upgrading an existing application, otherwise it should be empty. 

USAGE 
tibcop bw5ce:deploy-app JSONPAYLOADFILE [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
ARGUMENTS 

JSONPAYLOADFILE: json request payload file to be used for BW5 (Containers) app deployment 

FLAGS 

EXAMPLES 
tibcop bw5ce:deploy-app <jsonPayloadFile> tibcop bw5ce:deploy-app --namespace <namespace> <jsonPayloadFile> 

## tibcop bw5ce:deploy-app-release 

Deploy or upgrade a TIBCO BusinessWorks 5 (Containers) application Helm chart using values.yaml. An AppId inside values.yaml is mandatory for upgrading an existing application 

USAGE 
tibcop bw5ce:deploy-app-release VALUESYAMLFILE --eula [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value>
| --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--app-id <value>] [--namespace <value>] [--build-id
<value>] [--chart-name <value>] [--chart-version <value>] [--retain-failed-app] [-d] 
ARGUMENTS 

VALUESYAMLFILE: values.yaml file to be used for BW5 (Containers) app deployment 

FLAGS 

Flags Description 

--app-id=<value> BW5 (Containers) Application Id if provided overwrites the appId in values.yaml 

--build-id=<value> BW5 (Containers) Application Build Id. 

--chart-name=<value> BW5 (Containers) Application Helm Chart Name. 

--chart-version=<value> BW5 (Containers) Application Helm Chart Version. 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--eula (required) EULA acceptance 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--retain-failed-app Retain application release if failed during deployment 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:deploy-app-release --eula <valuesYamlFile> tibcop bw5ce:deploy-app-release --eula --app-id <appId> --namespace <namespace> --build-id <buildId> --chart-name <chartName> --chart-version <chartVersion> --retain-failed-app <valuesYamlFile> 

## tibcop bw5ce:export-build 

Export BW5 (Containers) app build from the data plane 

USAGE 
tibcop bw5ce:export-build --build-id <value> --output-dir <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Description 

--build-id=<value> (required) BW5 (Containers) Application Build Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--output-dir=<value> (required) Build output directory 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:export-build --build-id <buildId> --output-dir <outputDir> 

## tibcop bw5ce:export-supplement 

Export BW5CE connector supplement from the data plane 

USAGE 
tibcop bw5ce:export-supplement --connector-id <value> --supplement-name <value> --output-dir <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [-d] [--dataplane-name <value> | --dataplane-id <value>] 
FLAGS 

Argument Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) BW5CE Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--output-dir=<value> (required) output directory 

--profile=<value> Select a profile 

--supplement-name=<value> (required) Supplement Name 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:export-supplement --connector-id <connectorId> --supplement-name <supplementName> --output-dir <outputDir> 

## tibcop bw5ce:generate-values-from-build 

Generate values.yaml from an app Build for the provided Build Id. 

USAGE 
tibcop bw5ce:generate-values-from-build --build-id <value> --output-dir <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--minimal] [-d] 
FLAGS 

Argument Name Description 

--build-id=<value> (required) BW5 (Containers) Application Build Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--minimal When true, generates minimal values.yaml for the app, otherwise generates detailed values.yaml. 

--no-warnings Disable warnings from command output 

--output-dir=<value> (required) values.yaml output directory 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:generate-values-from-build --build-id <buildId> --output-dir <outputDir> tibcop bw5ce:generate-values-from-build --build-id <buildId> --minimal --output-dir <outputDir> 

## tibcop bw5ce:get-app-release-history 

Release history of an Application deployment for an App Id. This is only for BW5 (Containers) Helm managed applications. 

USAGE 
tibcop bw5ce:get-app-release-history --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:get-app-release-history --app-id <appId> tibcop bw5ce:get-app-release-history --app-id <appId> --namespace <namespace> tibcop bw5ce:get-app-release-history --app-id <appId> --ns <namespace> tibcop bw5ce:get-app-release-history --app-id <appId> --namespace <namespace> --json 

## tibcop bw5ce:get-app-release-status 

Get BW5 (Containers) helm managed app release status from the data plane 

USAGE 
tibcop bw5ce:get-app-release-status --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:get-app-release-status --app-id <appId> tibcop bw5ce:get-app-release-status --app-id <appId> --namespace <namespace> tibcop bw5ce:get-app-release-status --app-id <appId> --ns <namespace> tibcop bw5ce:get-app-release-status --app-id <appId> --namespace <namespace> --json 

## tibcop bw5ce:get-app-release-values 

Get BW5 (Containers) helm managed app release values from the data plane 

USAGE 
tibcop bw5ce:get-app-release-values --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--output-dir <value>] [--all-values]
[-d] 
FLAGS 

Argument Name Description 

--all-values all (computed) values 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--output-dir=<value> values.yaml output directory 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:get-app-release-values --app-id <appId> --output-dir <outputDir> tibcop bw5ce:get-app-release-values --app-id <appId> --namespace <namespace> --output-dir <outputDir> tibcop bw5ce:get-app-release-values --app-id <appId> --ns <namespace> --output-dir <outputDir> --all-value 

## tibcop bw5ce:import-build 

Import BW5 (Containers) app build on the data plane 

USAGE 
tibcop bw5ce:import-build BUILDZIPFILE [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token
<value>] [--dataplane-name <value> | --dataplane-id <value>] [--auto-provision] [-d] 
ARGUMENTS 

BUILDZIPFILE: Build zip file to be used for importing BW5 (Containers) app build 

FLAGS 

Argument Name Description 

--auto-provision Auto Provision 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:import-build <buildZipFile> tibcop bw5ce:import-build --auto-provision <buildZipFile> 

## tibcop bw5ce:list-app-endpoints 

List Application endpoints for provided App Id. The API returns details about public/private endpoint and ingress configuration for the public endpoint. 

USAGE 
tibcop bw5ce:list-app-endpoints --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:list-app-endpoints --app-id <appId> tibcop bw5ce:list-app-endpoints --app-id <appId> --namespace <namespace> tibcop bw5ce:list-app-endpoints --app-id <appId> --ns <namespace> tibcop bw5ce:list-app-endpoints --app-id <appId> --namespace <namespace> --json 

## tibcop bw5ce:list-app-instances 

Get list of Application instances for provided App Id. 

USAGE 
tibcop bw5ce:list-app-instances --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Flag Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
$ tibcop bw5ce:list-app-instances --app-id <appId> $ tibcop bw5ce:list-app-instances --app-id <appId> --namespace <namespace> $ tibcop bw5ce:list-app-instances --app-id <appId> --ns <namespace> $ tibcop bw5ce:list-app-instances --app-id <appId> --namespace <namespace> --json 

## tibcop bw5ce:list-builds 

List BW5 (Containers) app builds from the data plane 

USAGE 
tibcop bw5ce:list-builds [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:list-builds tibcop bw5ce:list-builds --json 

## tibcop bw5ce:list-bw5ceversions 

List BW5 (Containers) Versions provisioned the data plane 

USAGE 
tibcop bw5ce:list-bw5ceversions [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] [--all] 
FLAGS 

Flag Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

[--all] List all BW5 (Containers) versions including non-provisioned versions 

EXAMPLES 
tibcop bw5ce:list-bw5ceversions tibcop bw5ce:list-bw5ceversions --json 

## tibcop bw5ce:list-connectors 

List BW5 (Containers) connectors from the data plane 

USAGE 
tibcop bw5ce:list-connectors [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] [--all] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--all List all BW5 (Containers) connectors including non-provisioned connectors 

EXAMPLES 
tibcop bw5ce:list-connectors tibcop bw5ce:list-connectors --json 

## tibcop bw5ce:list-supplements 

List BW5 (Containers) supplements from the data plane 

USAGE 
tibcop bw5ce:list-supplements [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Flag Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:list-supplements tibcop bw5ce:list-supplements --json 

## tibcop bw5ce:provision-bw5ceversion 

Provision BW5 (Containers) Version on the data plane 

USAGE 
tibcop bw5ce:provision-bw5ceversion [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--version <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> BW5 (Containers) Version 

EXAMPLES 
tibcop bw5ce:provision-bw5ceversion --version <version> 

## tibcop bw5ce:provision-connector 

Provision BW5 (Containers) Connector on the data plane 

USAGE 
tibcop bw5ce:provision-connector --connector-id <value> --version <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> (required) Connector Version 

EXAMPLES 
tibcop bw5ce:provision-connector --connector-id <connectorId> --version <version> 

## tibcop bw5ce:rollback-app-release 

Rollabck an Application helm chart Release for an App Id and specified revision. 

USAGE 
tibcop bw5ce:rollback-app-release --app-id <value> --revision <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--force] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--force Force rollback. Default is false 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--revision=<value> (required) Revision number to rollback to. 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:rollback-app-release --app-id <appId> tibcop bw5ce:rollback-app-release --app-id <appId> --namespace <namespace> --revision <revision> --force 

## tibcop bw5ce:scale-app 

Scale BW5 (Containers) app from the data plane 

USAGE 
tibcop bw5ce:scale-app --app-id <value> --count <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id 

--config=<value> Path to the local config file 

--count=<value> (required) Replica Count 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:scale-app --app-id <appId> --namespace <namespace> --count <count> tibcop bw5ce:scale-app --app-id <appId> --ns <namespace> --count <count> 

## tibcop bw5ce:update-app 

Update Application configuration from dataplane. The application will restart while applying the configuration. 

USAGE 
tibcop bw5ce:update-app JSONPAYLOADFILE --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
ARGUMENTS 

JSONPAYLOADFILE: json request payload file to be used for BW5 (Containers) app deployment 

FLAGS 

Argument Name Description 

--app-id=<value> (required) App Id to be used for updating the app 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:update-app --app-id <appId> <jsonPayloadFile> tibcop bw5ce:update-app --app-id <appId> --namespace <namespace> <jsonPayloadFile> 

## tibcop bw5ce:update-app-endpoint-visibility 

Make an Application endpoint public or private for BW provisioner managed apps. The API creates an Ingress resource with provided inputs - ingress class name, FQDN, path prefix, etc 

USAGE 
tibcop bw5ce:update-app-endpoint-visibility --app-id <value> --visibility public|private [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--json-payload <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) App Id to be used for updating the app 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--json-payload=<value> JSON payload file for public visibility 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--visibility=<option> <options: public|private> (required) app endpoint visibility 

EXAMPLES 
tibcop bw5ce:update-app-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility private tibcop bw5ce:update-app-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility public --json-payload <jsonPayloadFile> 

## tibcop bw5ce:update-app-release 

Update helm chart values for BW5 (Containers) application chart. You can provide the values.yaml in the payload. 

USAGE 
tibcop bw5ce:update-app-release VALUESYAMLFILE --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> |--cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--build-id <value>] [-d] 
ARGUMENTS 

VALUESYAMLFILE: values.yaml file to be used for BW5 (Containers) app update 

FLAGS 

Argument Name Description 

--app-id=<value> (required) BW5 (Containers) Application Id to overwrite. Upgrades existing application matching the appId. 

--build-id=<value> BW5 (Containers) Application Build Id. Optional, if provided overwrites the buildId in values.yaml 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:update-app-release --app-id <appId> <valuesYamlFile> tibcop bw5ce:update-app-release --app-id <appId> --namespace <namespace> --build-id <buildId> <valuesYamlFile> 

## tibcop bw5ce:update-app-release-endpoint-visibility 

Make an Application endpoint public or private for Helm managed apps. The API creates an Ingress resource with provided inputs - ingress class name, FQDN, path prefix, etc 

USAGE 
tibcop bw5ce:update-app-release-endpoint-visibility --app-id <value> --visibility public|private [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--json-payload <value>] [-d] 
FLAGS 

Flag Description 

--app-id=<value> (required) App Id to be used for updating the app 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--json-payload=<value> JSON payload file for public visibility 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--visibility=<option> <options: public|private> (required) app endpoint visibility 

EXAMPLES 
tibcop bw5ce:update-app-release-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility private tibcop bw5ce:update-app-release-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility public --json-payload <jsonPayloadFile> 

## tibcop bw5ce:upload-supplement 

Upload the Supplement for a connector on the dataplane 

USAGE 
tibcop bw5ce:upload-supplement SUPPLEMENTFILE --connector-id <value> --supplement-name <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
ARGUMENTS 

SUPPLEMENTFILE: supplement file for the connector to be used for BW5 (Containers) app build 

FLAGS 

Flag Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--supplement-name=<value> (required) Supplement Name 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bw5ce:upload-supplement --connector-id <connectorId> --supplement-name <supplementName> <supplement 

## tibcop bw5ce:export-supplement 

Export bw5ce connector supplement from the data plane. 

USAGE 
tibcop bw5ce:export-supplement --connector-id <value> --supplement-name <value> --output-dir <value> [--json] [--no-warnings]
[--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [-d] [--dataplane-name <value> | --dataplane-id
<value>] 
FLAGS 

Argument Name Description Required 

--config=<value> Path to the local config file FALSE 

--connector-id=<value> bw5ce Connector Id TRUE 

--cpurl=<value> Control plane url FALSE 

--dataplane-id=<value> Dataplane id FALSE 

--dataplane-name=<value> Dataplane name FALSE 

--no-warnings Disable warnings from command output FALSE 

--output-dir=<value> output directory TRUE 

--profile=<value> Select a profile FALSE 

--supplement-name=<value> Supplement Name TRUE 

--token=<value> OAuth token to interact with the TIBCO Platform FALSE 

EXAMPLES 
tibcop bw5ce:export-supplement --connector-id <connectorId> --supplement-name <supplementName> --output-dir <outputDir> 

## tibcop bw5ce:update-app-autoscaling 

Create, Modify or Remove autoscaling configuration for a BW Provisioner managed application. You can provide min/max replicas and CPU/memory thresholds for the HPA resource configuration. 
tibcop bw5ce:update-app-autoscaling --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [-d] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--enabled] [--json-payload
<value>] 

Argument Name Description 

--app-id=<value> App Id to be used for updating the autoscaling config 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--enabled Enable autoscaling 

--json-payload=<value> JSON payload file for autoscaling configuration 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

Examples 
tibcop bw5ce:update-app-autoscaling --app-id <appId> --namespace <namespace>

tibcop bw5ce:update-app-autoscaling --app-id <appId> --namespace <namespace> --enabled --json-payload <jsonPayloadFile>
