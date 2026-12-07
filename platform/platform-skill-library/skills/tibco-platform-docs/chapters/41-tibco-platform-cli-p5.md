# TIBCO Platform CLI (Part 5)

## TIBCO BusinessWorks 6 (Containers) Commands

## tibcop bwce:capability-info 

Show BW6 (Containers) Capability information from the data plane. 

USAGE 
tibcop bwce:capability-info [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>]
[--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Flag Description 

-d, --debug 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane URL 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> 
OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:capability-info tibcop bwce:capability-info --json 

## tibcop bwce:create-build 

Create a TIBCO BusinessWorks 6 (Containers) application build. The command expects application ear file, BW6 (Containers) base version and image tags as an input along with Connectors dependencies details. BW6 (Containers) version tags and connectors details can be retrieved by invoking respective commands to list provisioned software details. 

USAGE 
tibcop bwce:create-build EARFILE --bwce-version <value> --base-image-tag <value> [--json] [--no-warnings] [--config <value>]
[--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--request-json
<value>] [--custom-profile <value>] [--auto-provision] [-d] 
ARGUMENTS 

EARFILE: EAR file to be used for creating BW6 (Containers) app build 

FLAGS 

Flag Description 

--auto-provision Auto Provision 

--base-image-tag=<value> (required) BW6 (Containers) Version Base Image Tag 

--bwce-version=<value> (required) BW6 (Containers) Version 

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
tibcop bwce:create-build --bwce-version <bwceVersion> --base-image-tag <baseimagetag> <earFile> tibcop bwce:create-build --request-json <requestPayloadJsonFile> --bwce-version <bwceVersion> --base-image-tag <baseimagetag> <earFile> tibcop bwce:create-build --request-json <requestPayloadJsonFile> --custom-profile <customProfileFilePath> --bwce-version <bwceVersion> --base-image-tag <baseimagetag> --auto-provision <earFile> 

## tibcop bwce:delete-app 

Delete BW6 (Containers) app from the data plane 

USAGE 
tibcop bwce:delete-app --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Flag Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:delete-app --app-id <appId> tibcop bwce:delete-app --app-id <appId> --namespace <namespace> tibcop bwce:delete-app --app-id <appId> --ns <namespace> 

## tibcop bwce:delete-build 

Delete an application Build. Please ensure the build to be deleted is not used by any applications. 

USAGE 
tibcop bwce:delete-build --build-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--build-id=<value> (required) BW6 (Containers) Application Build Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:delete-build --build-id <buildId> 

## tibcop bwce:delete-bwceversion 

Delete BW6 (Containers) from the dataplane. Please ensure the BW6 (Containers) version to be deleted is not used in any applications and builds 

USAGE 
tibcop bwce:delete-bwceversion --version <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--base-image-tag <value>] [-d] 
FLAGS 

Flag Description 

--base-image-tag=<value> BW6 (Containers) Version base image tag 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> (required) BW6 (Containers) Version 

EXAMPLES 
tibcop bwce:delete-bwceversion --version <version> tibcop bwce:delete-bwceversion --version <version> --base-image-tag <base-image-tag> 

## tibcop bwce:delete-connector 

Delete Connector from the dataplane. Please ensure the connector to be deleted is not used in any applications or builds 

USAGE 
tibcop bwce:delete-connector --version <value> --connector-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) BW6 (Containers) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> (required) BW6 (Containers) Connector Version 

EXAMPLES 
tibcop bwce:delete-connector --connector-id <connectorId> --version <version> 

## tibcop bwce:delete-supplement 

Delete Connector supplement from the dataplane. Please ensure the supplement to be deleted is not used in any applications or builds 

USAGE 
tibcop bwce:delete-supplement --supplement-name <value> --connector-id <value> [--json] [--no-warnings] [--config <value>] [--profile
<value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--connector-id=<value> (required) BW6 (Containers) Connector Id 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--supplement-name=<value> (required) Supplement Name 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:delete-supplement --connector-id <connectorId> --supplement-name <supplementName> 

## tibcop bwce:deploy-app 

Deploy or upgrade a TIBCO BusinessWorks 6 (Containers) application using Build Id. The API lets you provide override app properties, profile, engine variables, resource limits for the pod, replicas or autoscaling configuration and network policy configurations while deploying or upgrading the app. An AppId in payload is mandatory only for upgrading an existing application, otherwise it should be empty. 

USAGE 
tibcop bwce:deploy-app JSONPAYLOADFILE [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
ARGUMENTS 

JSONPAYLOADFILE: json request payload file to be used for BW6 (Containers) app deployment 

FLAGS 

EXAMPLES 
tibcop bwce:deploy-app <jsonPayloadFile> tibcop bwce:deploy-app --namespace <namespace> <jsonPayloadFile> 

## tibcop bwce:deploy-app-release 

Deploy or upgrade a TIBCO BusinessWorks 6 (Containers) application Helm chart using values.yaml. An AppId inside values.yaml is mandatory for upgrading an existing application 

USAGE 
tibcop bwce:deploy-app-release VALUESYAMLFILE --eula [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value>
| --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--app-id <value>] [--namespace <value>] [--build-id
<value>] [--chart-name <value>] [--chart-version <value>] [--retain-failed-app] [-d] 
ARGUMENTS 

VALUESYAMLFILE: values.yaml file to be used for BW6 (Containers) app deployment 

FLAGS 

Flags Description 

--app-id=<value> BW6 (Containers) Application Id if provided overwrites the appId in values.yaml 

--build-id=<value> BW6 (Containers) Application Build Id. 

--chart-name=<value> BW6 (Containers) Application Helm Chart Name. 

--chart-version=<value> BW6 (Containers) Application Helm Chart Version. 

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
tibcop bwce:deploy-app-release --eula <valuesYamlFile> tibcop bwce:deploy-app-release --eula --app-id <appId> --namespace <namespace> --build-id <buildId> --chart-name <chartName> --chart-version <chartVersion> --retain-failed-app <valuesYamlFile> 

## tibcop bwce:export-build 

Export BW6 (Containers) app build from the data plane 

USAGE 
tibcop bwce:export-build --build-id <value> --output-dir <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
FLAGS 

Argument Description 

--build-id=<value> (required) BW6 (Containers) Application Build Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--output-dir=<value> (required) Build output directory 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:export-build --build-id <buildId> --output-dir <outputDir> 

## tibcop bwce:generate-values-from-build 

Generate values.yaml from an app Build for the provided Build Id. 

USAGE 
tibcop bwce:generate-values-from-build --build-id <value> --output-dir <value> [--json] [--no-warnings] [--config <value>] [--profile <value>
| --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--minimal] [-d] 
FLAGS 

Argument Name Description 

--build-id=<value> (required) BW6 (Containers) Application Build Id 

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
tibcop bwce:generate-values-from-build --build-id <buildId> --output-dir <outputDir> tibcop bwce:generate-values-from-build --build-id <buildId> --minimal --output-dir <outputDir> 

## tibcop bwce:get-app-release-history 

Release history of an Application deployment for an App Id. This is only for BW6 (Containers) Helm managed applications. 

USAGE 
tibcop bwce:get-app-release-history --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:get-app-release-history --app-id <appId> tibcop bwce:get-app-release-history --app-id <appId> --namespace <namespace> tibcop bwce:get-app-release-history --app-id <appId> --ns <namespace> tibcop bwce:get-app-release-history --app-id <appId> --namespace <namespace> --json 

## tibcop bwce:get-app-release-status 

Get BW6 (Containers) helm managed app release status from the data plane 

USAGE 
tibcop bwce:get-app-release-status --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:get-app-release-status --app-id <appId> tibcop bwce:get-app-release-status --app-id <appId> --namespace <namespace> tibcop bwce:get-app-release-status --app-id <appId> --ns <namespace> tibcop bwce:get-app-release-status --app-id <appId> --namespace <namespace> --json 

## tibcop bwce:get-app-release-values 

Get BW6 (Containers) helm managed app release values from the data plane 

USAGE 
tibcop bwce:get-app-release-values --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--output-dir <value>] [--all-values]
[-d] 
FLAGS 

Argument Name Description 

--all-values all (computed) values 

--app-id=<value> (required) BW6 (Containers) Application Id 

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
tibcop bwce:get-app-release-values --app-id <appId> --output-dir <outputDir> tibcop bwce:get-app-release-values --app-id <appId> --namespace <namespace> --output-dir <outputDir> tibcop bwce:get-app-release-values --app-id <appId> --ns <namespace> --output-dir <outputDir> --all-value 

## tibcop bwce:import-build 

Import BW6 (Containers) app build on the data plane 

USAGE 
tibcop bwce:import-build BUILDZIPFILE [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token
<value>] [--dataplane-name <value> | --dataplane-id <value>] [--auto-provision] [-d] 
ARGUMENTS 

BUILDZIPFILE: Build zip file to be used for importing BW6 (Containers) app build 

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
tibcop bwce:import-build <buildZipFile> tibcop bwce:import-build --auto-provision <buildZipFile> 

## tibcop bwce:list-app-endpoints 

List Application endpoints for provided App Id. The API returns details about public/private endpoint and ingress configuration for the public endpoint. 

USAGE 
tibcop bwce:list-app-endpoints --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:list-app-endpoints --app-id <appId> tibcop bwce:list-app-endpoints --app-id <appId> --namespace <namespace> tibcop bwce:list-app-endpoints --app-id <appId> --ns <namespace> tibcop bwce:list-app-endpoints --app-id <appId> --namespace <namespace> --json 

## tibcop bwce:list-app-instances 

Get list of Application instances for provided App Id. 

USAGE 
tibcop bwce:list-app-instances --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Flag Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
$ tibcop bwce:list-app-instances --app-id <appId> $ tibcop bwce:list-app-instances --app-id <appId> --namespace <namespace> $ tibcop bwce:list-app-instances --app-id <appId> --ns <namespace> $ tibcop bwce:list-app-instances --app-id <appId> --namespace <namespace> --json 

## tibcop bwce:list-builds 

List BW6 (Containers) app builds from the data plane 

USAGE 
tibcop bwce:list-builds [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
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
tibcop bwce:list-builds tibcop bwce:list-builds --json 

## tibcop bwce:list-bwceversions 

List BW6 (Containers) Versions provisioned the data plane 

USAGE 
tibcop bwce:list-bwceversions [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] [--all] 
FLAGS 

Flag Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--all List all BW6 (Containers) versions including non-provisioned versions 

EXAMPLES 
tibcop bwce:list-bwceversions tibcop bwce:list-bwceversions --json 

## tibcop bwce:list-connectors 

List BW6 (Containers) connectors from the data plane 

USAGE 
tibcop bwce:list-connectors [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] [--all] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--all List all BW6 (Containers) connectors including non-provisioned connectors 

EXAMPLES 
tibcop bwce:list-connectors tibcop bwce:list-connectors --json 

## tibcop bwce:list-supplements 

List BW6 (Containers) supplements from the data plane 

USAGE 
tibcop bwce:list-supplements [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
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
tibcop bwce:list-supplements tibcop bwce:list-supplements --json 

## tibcop bwce:provision-bwceversion 

Provision BW6 (Containers) Version on the data plane 

USAGE 
tibcop bwce:provision-bwceversion [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--version <value>] [-d] 
FLAGS 

Argument Name Description 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

--version=<value> BW6 (Containers) Version 

EXAMPLES 
tibcop bwce:provision-bwceversion --version <version> 

## tibcop bwce:provision-connector 

Provision BW6 (Containers) Connector on the data plane 

USAGE 
tibcop bwce:provision-connector --connector-id <value> --version <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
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
tibcop bwce:provision-connector --connector-id <connectorId> --version <version> 

## tibcop bwce:rollback-app-release 

Rollabck an Application helm chart Release for an App Id and specified revision. 

USAGE 
tibcop bwce:rollback-app-release --app-id <value> --revision <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--force] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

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
tibcop bwce:rollback-app-release --app-id <appId> tibcop bwce:rollback-app-release --app-id <appId> --namespace <namespace> --revision <revision> --force 

## tibcop bwce:scale-app 

Scale BW6 (Containers) app from the data plane 

USAGE 
tibcop bwce:scale-app --app-id <value> --count <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id 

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
tibcop bwce:scale-app --app-id <appId> --namespace <namespace> --count <count> tibcop bwce:scale-app --app-id <appId> --ns <namespace> --count <count> 

## tibcop bwce:update-app 

Update Application configuration from dataplane. The application will restart while applying the configuration. 

USAGE 
tibcop bwce:update-app JSONPAYLOADFILE --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [-d] 
ARGUMENTS 

JSONPAYLOADFILE: json request payload file to be used for BW6 (Containers) app deployment 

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
tibcop bwce:update-app --app-id <appId> <jsonPayloadFile> tibcop bwce:update-app --app-id <appId> --namespace <namespace> <jsonPayloadFile> 

## tibcop bwce:update-app-endpoint-visibility 

Make an Application endpoint public or private for BW provisioner managed apps. The API creates an Ingress resource with provided inputs - ingress class name, FQDN, path prefix, etc 

USAGE 
tibcop bwce:update-app-endpoint-visibility --app-id <value> --visibility public|private [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--json-payload <value>] [-d] 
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
tibcop bwce:update-app-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility private tibcop bwce:update-app-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility public --json-payload <jsonPayloadFile> 

## tibcop bwce:update-app-release 

Update helm chart values for BW6 (Containers) application chart. You can provide the values.yaml in the payload. 

USAGE 
tibcop bwce:update-app-release VALUESYAMLFILE --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> |--cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--build-id <value>] [-d] 
ARGUMENTS 

VALUESYAMLFILE: values.yaml file to be used for BW6 (Containers) app update 

FLAGS 

Argument Name Description 

--app-id=<value> (required) BW6 (Containers) Application Id to overwrite. Upgrades existing application matching the appId. 

--build-id=<value> BW6 (Containers) Application Build Id. Optional, if provided overwrites the buildId in values.yaml 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:update-app-release --app-id <appId> <valuesYamlFile> tibcop bwce:update-app-release --app-id <appId> --namespace <namespace> --build-id <buildId> <valuesYamlFile> 

## tibcop bwce:update-app-release-endpoint-visibility 

Make an Application endpoint public or private for Helm managed apps. The API creates an Ingress resource with provided inputs - ingress class name, FQDN, path prefix, etc 

USAGE 
tibcop bwce:update-app-release-endpoint-visibility --app-id <value> --visibility public|private [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--json-payload <value>] [-d] 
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
tibcop bwce:update-app-release-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility private tibcop bwce:update-app-release-endpoint-visibility --app-id <appId> --namespace <namespace> --visibility public --json-payload <jsonPayloadFile> 

## tibcop bwce:upload-supplement 

Upload the Supplement for a connector on the dataplane 

USAGE 
tibcop bwce:upload-supplement SUPPLEMENTFILE --connector-id <value> --supplement-name <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [--dataplane-name <value> | --dataplane-id <value>] [-d] 
ARGUMENTS 

SUPPLEMENTFILE: supplement file for the connector to be used for BW6 (Containers) app build 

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
tibcop bwce:upload-supplement --connector-id <connectorId> --supplement-name <supplementName> <supplement 

## tibcop bwce:export-supplement 

Export BWCE connector supplement from the data plane. 

USAGE 
tibcop bwce:export-supplement --connector-id <value> --supplement-name <value> --output-dir <value> [--json] [--no-warnings]
[--config <value>] [--profile <value> | --cpurl <value> | --token <value>] [-d] [--dataplane-name <value> | --dataplane-id
<value>] 
FLAGS 

Argument Name Description Required 

--config=<value> Path to the local config file FALSE 

--connector-id=<value> BWCE Connector Id TRUE 

--cpurl=<value> Control plane url FALSE 

--dataplane-id=<value> Dataplane id FALSE 

--dataplane-name=<value> Dataplane name FALSE 

--no-warnings Disable warnings from command output FALSE 

--output-dir=<value> output directory TRUE 

--profile=<value> Select a profile FALSE 

--supplement-name=<value> Supplement Name TRUE 

--token=<value> OAuth token to interact with the TIBCO Platform FALSE 

EXAMPLES 
tibcop bwce:export-supplement --connector-id <connectorId> --supplement-name <supplementName> --output-dir <outputDir> 

## tibcop bwce:update-app-exechist 

Enable or disable execution history of the specified app id for BW Provisioner managed applications. 

USAGE 
tibcop bwce:update-app-exechist --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
--token <value>] [-d] [--dataplane-name <value> | --dataplane-id <value>] [--namespace <value>] [--enabled] 
FLAGS 

Argument Name Description 

--app-id=<value> App Id to be used for updating the execution history config 

--config=<value> Path to the local config file 

--cpurl=<value> Control plane url 

--dataplane-id=<value> Dataplane id 

--dataplane-name=<value> Dataplane name 

--enabled Enable Execution history 

--namespace=<value> Namespace 

--no-warnings Disable warnings from command output 

--profile=<value> Select a profile 

--token=<value> OAuth token to interact with the TIBCO Platform 

EXAMPLES 
tibcop bwce:update-app-exechist --app-id <appId> --namespace <namespace>

tibcop bwce:update-app-exechist --app-id <appId> --namespace <namespace> --enabled 

## tibcop bwce:update-app-autoscaling 

Create, Modify or Remove autoscaling configuration for a BW Provisioner managed application. You can provide min/max replicas and CPU/memory thresholds for the HPA resource configuration. 
tibcop bwce:update-app-autoscaling --app-id <value> [--json] [--no-warnings] [--config <value>] [--profile <value> | --cpurl <value> |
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
tibcop bwce:update-app-autoscaling --app-id <appId> --namespace <namespace>

tibcop bwce:update-app-autoscaling --app-id <appId> --namespace <namespace> --enabled --json-payload <jsonPayloadFile>
