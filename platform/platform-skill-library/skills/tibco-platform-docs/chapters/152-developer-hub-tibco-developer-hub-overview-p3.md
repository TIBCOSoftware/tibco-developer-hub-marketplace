# Developer Hub: TIBCO Developer Hub Overview (Part 3)

## GitHub Apps

TIBCO Developer Hub can be configured to use GitHub Apps for backend authentication. It offers higher rate limits and that TIBCO Developer Hub function as an app instead of a bot or a user account. Refer to GitHub Docs to learn more about GitHub Apps integration. Also, you can learn more about GitHub Apps integration from Backstage Documentation . 

## Need of GitHub Apps 

The GitHub API limits the rate to 5000 requests per hour, which can cause throttling issues, whereas GitHub Apps offer much higher rate limits (~12500 per hour). 

## Setting up GitHub Apps 

To create a GitHub App and integrate it with the TIBCO Developer Hub , refer to the following procedure. 

Creating a GitHub App 

Procedure 
- Go to your individual or organization account and click Settings . 
- Select the Developer Settings, and click GitHub Apps . Then, click Register a New GitHub App , and authenticate yourself to view the GitHub Apps Form. 

- Use the form to customize the GitHub App . Fill out the details, such as your GitHub App name and the description. A homepage URL can be the URL of your GitHub App , or the URL of your TIBCO Developer Hub instance. 

- Click the Expire User Authentication Tokens and Enable Device Flow checkboxes. 

- Ignore the Webhook checkbox as support for Webhook is not required in the TIBCO Developer Hub . 

- Select the list of Repository and Organization permissions as described in Backstage Documentation . You can also select other permissions as needed, but ensure to include these basic permissions. 

- Select the below option for security reasons. 

- Click Create GitHub App to view the homepage of your GitHub App. 

- Install the created GitHub App in an individual or organization account. For more information, see GitHub Docs . 

## Using GitHub Apps with TIBCO Developer Hub 

Creating Client Secrets 

To create Client secrets , go to your GitHub App and fetch these variables - GITHUB_WEBHOOK_SECRET (optional), GITHUB_APP_ID, GITHUB_APP_CLIENT_ID, and GITHUB_APP_CLIENT_SECRET . Then, generate a new client secret ( GITHUB_APP_PRIVATE_KEY ) and download the Private key. You can create a key if you are a first-time user or generate multiple keys as needed. 

## Applying Client Secrets to Your Data Plane 

Procedure 
- Create the secrets file (for example - tibco-hub-secrets.yaml ). 
- Open the .PEM file in any code editor and copy the private key. Then, add those values in the following configurations. 
apiVersion: v1
kind: Secret
metadata:
name: tibco-hub-secrets
type: Opaque
stringData:
# replace with your values
GITHUB_WEBHOOK_SECRET: ${GITHUB_WEBHOOK_SECRET} 
GITHUB_APP_ID: ${GITHUB_APP_ID}
GITHUB_APP_CLIENT_ID: ${GITHUB_APP_CLIENT_ID}
GITHUB_APP_CLIENT_SECRET: ${GITHUB_APP_CLIENT_SECRET}
GITHUB_APP_PRIVATE_KEY: |
-----BEGIN RSA PRIVATE KEY-----
Your Secret Key goes here,
Indentation is important.
-----END RSA PRIVATE KEY----- 
Run this command to apply the secret to your Data Plane: 
kubectl apply -f tibco-hub-secrets.yaml -n <namespace> 

## Configuration While Provisioning 

Procedure 
- Add the following code to the custom configuration file while provisioning your TIBCO Developer Hub instance. You can see the integrations part, where the new configuration is added to allow GitHub Apps in your instance. integrations:
github:
- host: github.com
apps:
- appId: ${GITHUB_APP_ID}
clientId: ${GITHUB_APP_CLIENT_ID}
clientSecret: ${GITHUB_APP_CLIENT_SECRET}
webhookSecret: ${GITHUB_APP_WEBHOOK_SECRET}
privateKey: |
${GITHUB_APP_PRIVATE_KEY} 
- If all the components and templates are loaded in your instance, the GitHub app is successfully integrated.


## GitHub OAuth Apps

TIBCO Developer Hub can be configured to use OAuth Apps for backend authentication. Refer to GitHub Docs to learn more about OAuth Apps. Also, you can learn more about OAuth Apps integration from Backstage Documentation . 

## Setting up OAuth Apps 

The following procedure can create and integrate an OAuth App with the TIBCO Developer Hub. 

Creating an Oauth app 

Procedure 
- Go to your individual or organization account and click Settings . 
- Select the Developer Settings , and click OAuth Apps . Then, click New OAuth App , and authenticate yourself to view the OAuth Apps Form . 

- Use the form to customize the OAuth App. Fill out the details, such as your Application Name and the Application Description . A Homepage URL should be the URL of your TIBCO Developer Hub instance. An Authorization callback URL should point to the auth backend of your TIBCO Developer Hub instance. 

Settings for TIBCO Developer Hub 

- Application name: tibco_developer_hu b (or your custom app name) 

- Homepage URL: <TIBCO Developer Hub instance URL> (ex: http://localhost:3000/tibco/hub) 

- Authorization callback URL: <TIBCO Developer Hub instance URL>/api/auth/github/handler/frame (ex: http://localhost:7007/tibco/hub/api/auth/github/handler/frame) 

Note: Replace <TIBCO Developer Hub instance URL> with your actual TIBCO Developer Hub instance URL. 

After completing the integration, click Register application to view the homepage of your OAuth App. 

## Using OAuth Apps with TIBCO Developer Hub 

Creating Client Secrets 

To create Client secrets, go to your OAuth App and fetch these variables - Client ID (AUTH_GITHUB_CLIENT_ID) and Client secrets (AUTH_GITHUB_CLIENT_SECRET) . 

## Applying Client Secrets to Your Data Plane 

Procedure 
- Create the secrets file (for example - tibco-hub-secrets.yaml ). 

- Open the .pem file in any code editor and copy the private key. Then, add those values in the following configurations. 
apiVersion: v1
kind: Secret
metadata:
name: tibco-hub-secrets
type: Opaque
stringData:
# replace with your values
AUTH_GITHUB_CLIENT_ID: ${AUTH_GITHUB_CLIENT_ID} 
AUTH_GITHUB_CLIENT_SECRET: ${AUTH_GITHUB_CLIENT_SECRET} 

Run this command to apply the secret to your Data Plane:
kubectl apply -f tibco-hub-secrets.yaml -n <namespace> 

Configuration While Provisioning 

Procedure 
- Add the following code to the custom configuration file while provisioning your TIBCO Developer Hub instance. You can see the auth part, where the new configuration is added to allow OAuth Apps in your instance. 
auth:
environment: production
session:
secret: ${OAUTH2_PROXY_COOKIE_SECRET}
providers:
guest: null
github:
production:
clientId: ${AUTH_GITHUB_CLIENT_ID}
clientSecret: ${AUTH_GITHUB_CLIENT_SECRET}
tibco-control-plane:
production:
metadataUrl: http://${CP_DOMAIN}/.well-known/openid-configuration
clientId: ${OAUTH2_PROXY_CLIENT_ID}
clientSecret: ${OAUTH2_PROXY_CLIENT_SECRET}
additionalScopes: ['offline_access']
tokenSignedResponseAlg: ES256
prompt: auto
enableAuthProviders: [tibco-control-plane]


## Plugins

# Plug-ins 

TIBCO Developer Hub is a single-page application composed of a set of plug-ins. You can add custom plug-ins that allow you to expose any kind of infrastructure or software tools as a plug-in. Learn more about plug-ins from Backstage Documentation . 

Subtopics


## Installing a Custom Plug-in

The following steps help to install custom plug-ins like Jenkins, JIRA, and more in your TIBCO Developer Hub instance. For more information, see Backstage Documentation . 

Procedure 
- Fork the open source repository - https://github.com/TIBCOSoftware/tibco-developer-hub and check out the fork on your machine. 

- Follow the instructions mentioned in the README.md , and use the following command to install the dependencies. 
yarn install 
- Search the plug-in that you want to install from Backstage Plug-ins . For example, a JIRA plug-in or Jenkins or more. 

- Follow the instructions mentioned on the README.md of the plug-in to install the custom plug-in in TIBCO Developer Hub . 

- Use the following command to run TIBCO Developer Hub locally that includes your custom plug-in. 
yarn dev 

## Building and Pushing a Docker Image 

Follow the below procedure to build and push the docker container that includes your custom plug-in. 

Procedure 
- Run the following command to create a docker image that includes your custom plug-in: docker build -t <customImageName:customImageTag> . 

- Verify the created image using the following command: docker images 

- After creating the Docker image, follow the instructions of the Docker registry provider to push the image to the registry of your choice. For example, refer to this article to push the image to the registry in AWS - Pushing a Docker image . 

- Follow the instruction to create docker image pull secrets - Pull an Image from a Private Registry . For example, refer to this tutorial for AWS ECR - Kubernetes - pull an image from private ECR registry. Auto refresh ECR token . 

What to do next 
After building and pushing the docker container, follow the Installing a Custom Version procedure to install the custom TIBCO Developer Hub that includes your custom plug-in.


## Adding Users and Groups

Users logged in TIBCO Developer Hub have an identity that can be used to determine their ownership over any entity. A group or a user can own multiple software components. Users can be a part of a group or multiple groups, depends on how a software component is structured inside an organization. See Backstage Documentation to learn more about adding users and groups. 

## Linking a Control Plane User with Developer Hub 

If a control plane user signs in to TIBCO Developer Hub , by default, a user identity is created for the user using the first part of their used email address. For example, if the email id of the user is example@domain.com . Then, the user identity is created with the first part ( example ) of their email before ‘@’ ). 

If a user entity exists in the software catalog with the same name, linking the user entity with other software catalog entities works fine. Otherwise, create a user entity in the software catalog with the same name. You can create the users by using the following two methods. 

Below are the two ways to create users and groups. 

- Manually registering users and groups 

- Adding Users and Groups from GitHub Organization 

## Manually Registering Users and Groups 

If a control plane user has an email id example@domain.com . A name of that user should be the first part of their email before ‘@’ . The name is referenced as example . Now, create a YAML config file in your GitHub repository by following the below structure. 

Note: The below structure is for reference only. 
apiVersion: backstage.io/v1alpha1
kind: User
metadata:
namespace: default
name: example
spec:
profile:
displayName: Fname Lname
email: example@domain.com 
After creating, use this GitHub YAML file link and follow the Registering an Existing Component steps to register users and groups manually. 

## Adding Users and Groups from GitHub Organization 

Note: Follow the instructions to integrate GitHub to TIBCO Developer Hub . 

Note: The GitHub username of the user must be the same as the first half of the email as described in the Adding Users and Groups to create the required user entity in the software catalog. 

After adding users (people) and groups (teams) to your GitHub organization, link your GitHub org with the developer hub instance to display all users and groups in the catalog. 

Use the below configuration while provisioning, replace the org name with your-github-org-name and provide a custom-provider-id .


## TIBCO Developer Hub Threat Model

To get an overview of TIBCO Developer Hub Trust Model and Operator Responsibilities, refer to the Backstage Threat Model document which outlines key security considerations of Backstage for operators, developers, and security researchers.
