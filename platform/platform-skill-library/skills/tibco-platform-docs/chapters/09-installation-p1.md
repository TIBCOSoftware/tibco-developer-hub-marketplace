# Installation (Part 1)

## Installation

TIBCO Control Plane is available as self-hosted offering where you must manage all aspects including installation, infrastructure, storage, database, and also all resources required to run TIBCO Control Plane . 

## Benefits of Self-Hosted TIBCO Control Plane 

Self-hosted TIBCO Control Plane provides you many benefits as listed below: 

- Increased Control : Self-Hosted TIBCO Control Plane provides you more control over your infrastructure, data, deployment decisions, security, and all other aspects. You can customize the environment according to your needs and have full control over resources. 

- Enhanced Data Privacy and Security : In self-hosted TIBCO Control Plane , you have direct control over security practices within your infrastructure. Data and sensitive information is within your infrastructure. You can regulate security policies as per your requirement to ensure data protection and system security. 

- Improved Performance : You have more control over hardware choices and resource configurations to optimize performance. 

You can deploy TIBCO Control Plane components in your Kubernetes Cluster by installing Helm charts provided in the GitHub repository. Before deploying TIBCO Control Plane , you must set up required infrastructure such as ingress controller, storage, database and so on. For deploying TIBCO Control Plane in your Kubernetes cluster, see the following topics: 

Subtopics


## Setting up Amazon EKS Cluster for TIBCO Control Plane

Before deploying TIBCO Control Plane , you must set up the Kubernetes cluster with the required infrastructure. Use the following steps to set up the Kubernetes cluster infrastructure on Amazon EKS. 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up Kubernetes Cluster and infrastructure on Amazon EKS. You can choose the way suitable for you to set up required infrastructure for TIBCO Control Plane . 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop for TIBCO Control Plane 

For hands-on experience to set up Kubernetes Cluster on Amazon EKS for deploying TIBCO Control Plane , see Control Plane Cluster Workshop on GitHub . 

## Setting up Amazon SES Email Service 

If you are going to use Amazon Simple Email Service (SES) as an email server for TIBCO Control Plane, ensure that the service account, you created, can assume an AWS Identity and Access Management (IAM) role with necessary actions to send emails. This is managed by IAM roles for service accounts (IRSA). For more information, see Amazon EKS documentation . 

To use this feature, you need to annotate the service account with the Amazon Resource Name (ARN) of the IAM role that you want the service account to assume. 

Following is sample command: 
kubectl annotate serviceaccount ${CP_INSTANCE_ID}-sa -n ${CP_INSTANCE_ID}-ns eks.amazonaws.com/role-arn=<IAM_ROLE_ARN> 
Replace the <IAM_ROLE_ARN> with the ARN of the IAM Role. 

What to do next 
After setting up Kubernetes cluster with required infrastructure, you can deploy TIBCO Control Plane in your Kubernetes cluster. For more information, see Deploying TIBCO Control Plane in a Kubernetes Cluster .


## Setting up AKS Cluster for TIBCO Control Plane

Before deploying TIBCO Control Plane , you must set up the Kubernetes cluster with the required infrastructure. Use the following steps to set up the Kubernetes cluster infrastructure on Azure Kubernetes Service (AKS). 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up Kubernetes cluster and infrastructure on AKS. You can choose the way suitable for you to set up the required infrastructure for TIBCO Control Plane . 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop for TIBCO Control Plane 

For hands-on experience to set up a Kubernetes Cluster on AKS for deploying TIBCO Control Plane , see Control Plane Cluster Workshop on GitHub .


## Setting up OpenShift Cluster for TIBCO Control Plane

Before deploying TIBCO Control Plane , you must set up the Kubernetes cluster with the required infrastructure. Use the following steps to set up the Kubernetes cluster infrastructure on OpenShift. 

Note: The following are ways recommended by TIBCO. There are many valid ways to set up Kubernetes Cluster and infrastructure on OpenShift. You can choose the way suitable for you to set up required infrastructure for TIBCO Control Plane . 

For Kubernetes compatibility, see System Requirements . 

## GitHub Workshop for TIBCO Control Plane 

For hands-on experience to set up Kubernetes Cluster on OpenShift for deploying TIBCO Control Plane , see Control Plane Cluster Workshop on GitHub .


## Validating Prerequisites for TIBCO Control Plane Installation

You can use prerequisites validation script to validate that all prerequisites for TIBCO Control Plane installation are completed. This script validates prerequisites for TIBCO Control Plane installation. The script reads configuration values from a YAML file and environment files.


## Deploying TIBCO Control Plane in a Kubernetes Cluster

TIBCO Control Plane is deployed in a Kubernetes cluster by using the Helm package manager for Kubernetes. You need to install Helm charts for TIBCO Control Plane and its components in your Kubernetes cluster. 

Before you begin 

- If you have not already set up Kubernetes cluster infrastructure required for TIBCO Control Plane deployment, see Setting up Kubernetes Cluster on Amazon EKS . 
- If you have an existing Kubernetes cluster, See Preparing a Kubernetes Cluster for TIBCO Control Plane Deployment . 
- Ensure that Helm is installed and configured. 
- Ensure that kubectl is installed. 
- You can use prerequisites validation script to validate that all prerequisites for TIBCO Control Plane installation are completed. 
- If manageDbSchema in Helm chart values is set to false, the chart does not manage database schemas. You must use the script provided in GitHub repository to create, upgrade, and delete databases externally. For more information, see PostgreSQL Database Management Script . 

To deploy TIBCO Control Plane in your Kubernetes cluster, you must perform the following steps: 

Step 1: Get the JFrog Token 

Step 2: Add the Helm Chart Repository 

Step 3: Create a Namespace for TIBCO Control Plane 

Step 4: Configure TIBCO Control Plane Helm Chart Values 

Step 5: Install tibco-cp-base chart 

Step 6: Install Capability Charts 

Step 7: Provision Subscription from TIBCO Platform Console 

Step 8: Configure Email Server in TIBCO Platform Console 

Step 9: Sign in to TIBCO Control Plane 

## Step 1: Get the JFrog Token 

The Account owner must get the Jfrog token which is required to access the Docker images from the TIBCO JFrog repository. The account owner receives an activation email that contains the link to sign in to TIBCO Operated Control Plane environment. The account owner must click the link in the email to accept invite and sign in. After signing in to TIBCO Control Plane , perform the following steps to get the token: 

Procedure 
- In TIBCO Operated Control Plane , click Settings menu. 
- On the Account details page, in the Container Registry Credentials section, you can see Registry URL, Username, and Password. Copy all the three values. 
- Copy the Customer ID from the Account Details section. 

You must specify Registry URL, Username, and Password values in the tibco-cp-base chart values file. You must specify Customer ID in the tibco-cp-base chart. For more information about configuring Helm chart values, see Configuring TIBCO Control Plane Helm Chart Values . 

## Step 2: Add the Helm Chart Repository 

The Helm charts required to install TIBCO Control Plane are available in the GitHub repository . To add this repository in your local path, run the following command: 

Copy 
helm repo add tibco-platform https://tibcosoftware.github.io/tp-helm-charts 

Note: If you have access to Internet using Proxy, ensure that you have set the environment variables: HTTP_PROXY, HTTPS_PROXY, NO_PROXY on your machine before installing TIBCO Control Plane helm charts. 

## Step 3: Create a Namespace for TIBCO Control Plane 

Create a namespace where TIBCO Control Plane charts are installed. The namespace used must have the platform.tibco.com/controlplane-instance-id label along with the controlPlaneInstanceId value. 

Copy 
kubectl label namespace <namespace-name> platform.tibco.com/controlplane-instance-id=<controlPlaneInstanceId> 

Here controlPlaneInstanceId is the unique identifier (Example: prod, stag) that you specify in the tibco-cp-base chart values. The controlPlaneInstanceId must be lowercase alphanumeric string of maximum 5 characters. 

Specify this namespace created when installing the tibco-cp-base chart. 

## Step 4: Configure TIBCO Control Plane Helm Chart Values 

Before installing charts required to deploy TIBCO Control Plane , you must configure values used by these charts as per your environment. For more information, see Configuring TIBCO Control Plane Helm Chart Values . 

## Step 5: Install tibco-cp-base chart 

The tibco-cp-base chart installs all the required charts for TIBCO Control Plane components. 

To install the tibco-cp-base chart, run the following command: 

Copy 
helm upgrade --install -n <namespace> <release_name> tibco-platform/tibco-cp-base -f values.yaml --version=<Helm_Chart_Version> 

To install a specific chart version, use the --version flag. For more information about which chart version to install, see Helm Chart Version Matrix . 

After the chart is installed, you must sign in to TIBCO Platform Console and provision subscription. 

(Optional) To install TIBCO® Platform Add-on for Event Processing, run the following command. The tibco-cp-addon-eventprocessing chart installs all charts required for TIBCO BusinessEvents product. 

Copy 
helm upgrade --install -n <namespace> tibco-cp-addon-eventprocessing tibco-platform/tibco-cp-addon-eventprocessing -f values.yaml --version=<Helm_Chart_Version> 

## Step 6: Install Capability Charts 

After installing tibco-cp-base chart, you must install the capability charts. Until Capability charts are installed, all capability related workflows are disabled. For more information, see Installing Capability Charts . 

## Step 7: Provision Subscription from TIBCO Platform Console 

After the tibco-cp-base chart is installed, Administrator can use initialPassword to sign in to TIBCO Platform Console with default IdP or retrieve initialPassword from the system logs and then sign in. TIBCO Platform Console is web UI to provision and manage subscription for TIBCO Control Plane . Administrator must sign in to TIBCO Platform Console and provision subscription. For more information about provisioning subscription in TIBCO Platform Console , see Provisioning a Subscription . 

## Step 8: Configure Email Server in TIBCO Platform Console 

You must configure an email server to send and receive emails from TIBCO Control Plane . For more information, see Configuring Email Server . 

## Step 9: Sign in to TIBCO Control Plane 

After Administrator has provisioned subscription, the owner receives an email with the link to sign in to TIBCO Control Plane . For more information, see Signing in to TIBCO Control Plane . 

Subtopics


## Helm Chart Version Matrix

The following version matrix includes the mapping between the TIBCO Control Plane versions and Helm chart versions. Use this to choose the chart version when installing or upgrading TIBCO Control Plane . 

TIBCO Control Plane Release Chart Chart Version 

1.22.0 tibco-cp-base 1.22.0 

1.21.0 tibco-cp-base 1.21.0 

1.20.0 tibco-cp-base 1.20.0 

1.19.0 tibco-cp-base 1.19.0 

1.18.0 tibco-cp-base 1.18.0 

1.17.0 tibco-cp-base 1.17.0 

1.16.0 tibco-cp-base 1.16.0 

Version 1.15.0 tibco-cp-base 1.15.0 

Version 1.14.0 tibco-cp-base 1.14.0 

Version 1.13.0 tibco-cp-base 1.13.0 

Version 1.12.0 platform-bootstrap 1.12.0 

platform-base 1.12.0 

platform-addon-eventprocessing 1.12.0 

Version 1.11.0 platform-bootstrap 1.11.0 

platform-base 1.11.0 

platform-addon-eventprocessing 1.11.0 

Version 1.10.0 platform-bootstrap 1.10.0 

platform-base 1.10.0 

platform-addon-eventprocessing 1.10.0


## Pushing Images to Custom Container Registry

When registering a data plane, if you have specified custom container registry details, you must ensure to download and push TIBCO Control Plane component Docker images to your private registry. This section describes list of images that you must download and push to your private registry before getting started with TIBCO Control Plane . 

To authenticate with your custom container registry, you can either provide a username and password, or specify the name of a pre-created Kubernetes secret containing the registry credentials. If neither is provided, no imagePullSecrets will be added to the deployments. 

By default, all TIBCO Control Plane components and capability images are available on JFrog registry. When using your private registry with TIBCO Control Plane , you must first populate the registry with all images. Account owner can get the details of TIBCO default registry by signing into TIBCO Operated Control Plane . In the Settings menu, on the Account details page, you can view Registry URL, Username, and Password. 

The following are TIBCO default container registry URLs: 

- US region: csgprduswrepoedge.jfrog.io 

- EU region: csgprdeuwrepoedge.jfrog.io 

Repository name: tibco-platform-docker-prod 

Example: csgprduswrepoedge.jfrog.io/tibco-platform-docker-prod/image-name:tag 

## Version 1.15.0 

For image tags for version 1.15.0, see list of images available on GitHub repository . 

## Using Script to Push Images 

You can use script available in the GitHub repository to push images to custom container registry.
