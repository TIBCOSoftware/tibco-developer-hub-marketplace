# Getting Started (Part 1)

## Getting Started

Refer the following topics to get started with TIBCO Control Plane . 

Subtopics


## Quick Start

By using the quick start steps, you can deploy an existing TIBCO BusinessWorks 6 (Containers) application in TIBCO Control Plane . Then you can monitor performance metrics, also analyze logs and traces. 

The following is the workflow of deploying, managing, and monitoring your existing TIBCO BusinessWorks 6 (Containers) application in TIBCO Control Plane . 

- Install TIBCO Control Plane 

- Signing in to TIBCO Control Plane 

- Registering a Data Plane 

- Provisioning a Capability 

- Deploying an App 

- Scaling the App 

- Viewing Endpoints 

- Viewing Performance Monitoring Statistics 

- Viewing Logs and Traces 

Before you begin 

- See System Requirements . 
- If you have an existing Kubernetes cluster, see Preparing a Kubernetes Cluster for Data Plane Registration . 
- Helm is installed and configured. 
- You must have Data plane Manager, Capability Manager, and Application Manager permissions. For more information, refer Permissions . 

## 

## Install TIBCO Control Plane 

If you want to use self-hosted version of TIBCO Control Plane , you must first install TIBCO Control Plane . To deploy TIBCO Control Plane in your Kubernetes cluster, see Deploying TIBCO Control Plane in a Kubernetes Cluster . 

Alternatively, if you want to use TIBCO Operated Control Plane , you can skip this step. 

## Signing in to TIBCO Control Plane 

TIBCO Operated Control Plane 

You can sign in to TIBCO Control Plane by using your corporate account or with a TIBCO account. Newly added users receive an email to sign in to TIBCO Control Plane. Added users need to click the link in the email to accept the invite and sign in. 

You can see two options to sign in: 

- To sign in using your corporate account, click Your corporate account . You are redirected to the configured IdP sign-in page. 

- To sign in using a TIBCO account, click Sign in with TIBCO . User can sign in with a TIBCO account if the TIBCO Sign in checkbox is selected when adding a user. 

Self-Hosted TIBCO Control Plane 

You can sign in to self-hosted TIBCO Control Plane by using default IdP or with your corporate account. For more information about Single Sign-On using corporate account, see Configure IdP . 

You can see two options to sign in: 

- To sign in using default IdP, click Sign in with Default IdP . 

- To sign in using your corporate account, click Your corporate account . You will be redirected to the configured IdP sign in page. 

## Registering a Data Plane 

You have to register your existing Kubernetes cluster as a data plane before you start using the different capabilities provided by TIBCO Control Plane . When you register a Kubernetes cluster as a data plane, TIBCO Control Plane infrastructure components get deployed in your Kubernetes cluster. These infrastructure components are required to create the connection between data plane and TIBCO Control Plane . 

Procedure 
- On TIBCO Control Plane home page, click Register a Data Plane . 
- On the Existing Kubernetes Cluster card, click Start . 
- Complete all the steps of the Register Data plane wizard. 

- On the Register a Data Plane page, the helm commands for namespace creation, service account creation, and cluster registration are provided. Download and Run the helm commands in your Kubernetes cluster in the sequence specified on the screen. It is mandatory to run all three commands whether you have an existing namespace and service account or you want to create a new one. 

After registering the data plane, the status on the data plane card
is red for few minutes and then the data plane status changes from red to green. The monitor agent gets the status information for all infrastructure components. For more information about data plane and infrastructure component statuses, see Monitoring . As a next step, provision a capability on the data plane. 

## Provisioning a Capability 

Before you start using the capability and applications of capability, you need to first provision a capability. When you provision a capability, infrastructure components specific to the capability get deployed in your Kubernetes cluster. 

Procedure 
- In TIBCO Control Plane, click Data Planes from the left navigation. 

- On the Data Plane card, click Go to Data Plane . 

- Then click Provision a Capability . 

- On the Provision TIBCO BusinessWorks (Containers) card, click Start . 

- Select the storage required and ingress controller resource to provision capability. If there is no existing resource, you can add a resource. For more information about resources, see Managing Resources . 

- Click Next. 

- Add the path prefix in the Path Prefix textbox for the ingress resource that is used for provisioning public APIs. Select the EULA checkbox to accept the End-User License Agreement. 

- Click Provision BW6 (Containers) Capability . It takes some time to provision the capability. 

After you have provisioned a capability, you see that a capability card gets added on the data plane details page. In the next step, you have to deploy a BW6 (Containers) app on the data plane. 

## Deploying an App 

In this step, you upload an existing EAR file in TIBCO Control Plane and deploy the application in your Kubernetes cluster. 

Procedure 
- Go to the data plane details page and click Deploy App . 

- On the Deploy BusinessWorks card, click Start and complete all the steps of app deploy wizard. 

After deploying the app successfully, the app is listed in the applications list on the data plane details page. Click the app to go to the app details page. 

## Scaling the App 

Procedure 
- In TIBCO Control Plane, go to the app details page. 

- In the top-right corner, specify number of instances to scale. 

- Click Scale . 

## Viewing Endpoints 

Procedure 
- Sign in to TIBCO Control Plane and go to the data plane details page. 

- From the list of applications, click a running TIBCO BusinessWorks 6 (Containers) application. 

- Click the Endpoints tab. All the endpoints are shown. 

- Click Test to display the contents of the URL in Swagger. 

## Viewing Performance Monitoring Statistics 

You can monitor app performance metrics such as Memory and CPU usage by performing the following steps: 

Procedure 
- Sign in to TIBCO Control Plane and go to the data plane details page. 

- From the list of applications, click a running TIBCO BusinessWorks 6 (Containers) application. 

- Click the Monitoring tab. 

## Viewing Logs and Traces 

To troubleshoot issues with an application, you can analyze logs and traces for an application. 

Procedure 
- Sign in to TIBCO Control Plane and navigate to the Data Plane details page. 

- From the list of applications, click a running TIBCO BusinessWorks 6 (Containers) application. 

- Click the Logs tab. 

- Click Filters to filter by using a custom time range. 

- To view traces, on the app details page, click the Traces tab. You must have configured the Observability resource to view traces. 

What to do next 
You have now deployed your first app in TIBCO Control Plane. This section describes just one way to get started with TIBCO Control Plane . See the following topics for the complete documentation about this workflow. 

- Registering a Data Plane 

- Provisioning a Capability 

- Creating a new App Build 

- Monitoring 

- Observability in TIBCO Control Plane


## Signing in to TIBCO Control Plane

The account owner receives an activation email which contains the link to sign in to TIBCO Control Plane . After clicking link in the email, users are prompted to set up a password first, if applicable. After account owner signs in to TIBCO Control Plane , it is recommended that account owner must add more owners or admin users, and IdP manager. 

For self-hosted TIBCO Control Plane , if email service is not configured, Admin can set the password for the subscription owner of TIBCO Control Plane . Admin must communicate the temporary password and subscription URL to the owner for the first time sign in to TIBCO Control Plane . 

After IdP manager configures Single Sign-On, users can sign in using their corporate account. Access is configured at Control Plane by assigning appropriate permissions. If users are added from TIBCO Control Plane UI, newly added users receive an email to sign in to TIBCO Control Plane. Added users need to click the link in the email to accept invite and sign in. 

## Signing in to TIBCO Operated Control Plane 

You can sign in to TIBCO Operated Control Plane environment by using your corporate account or with TIBCO Account. For more information about Single Sign-On using corporate account, see Configuring Single Sign-On . 

You can see two options to sign in: 

- To sign in using your corporate account, click Your corporate account . You will be redirected to the configured IdP sign in page. 

- To sign in using TIBCO Account, click Sign in with TIBCO . User can sign in with TIBCO Account if the TIBCO Sign in checkbox is selected when adding a user. 


You can sign in to self-hosted TIBCO Control Plane by using default IdP or with your corporate account. For more information about Single Sign-On using corporate account, see Configure IdP . 

You can see two options to sign in: 

- To sign in using default IdP, click Sign in with Default IdP . 

- To sign in using your corporate account, click Your corporate account . You will be redirected to the configured IdP sign in page. 

## Signing in using configured LDAP 

Once LDAP configuration and permission assignments are complete, users can authenticate using their LDAP credentials. For more information, (for TIBCO Operated Control Plane ), see Configuring Single Sign-On and (for self-hosted TIBCO Control Plane ), see Configure IdP . 

Procedure 
- Access the Control Plane subscription URL using a browser. 
- On successful LDAP configuration, the "Sign in with LDAP account" option will be enabled. 
- Users are required to enter their LDAP credentials into the "User ID" and "Password" fields. 

If credentials are correct, the user is redirected to the TIBCO Control Plane UI home page. An error message is displayed if the credentials are incorrect.


## Resetting Forgotten Password

If you have forgotten your TIBCO Control Plane password, you can reset it by using Forgot Password option. 

Procedure 
- On TIBCO Control Plane sign in page, click Forgot Password . 
- Provide your email address. Email is sent to the email address which contains link to reset password. 
- Click on the link in email to reset password. Specify a new password and click Reset Password . The reset password link in the email is valid for 30 minutes only. If reset password link expires, you must follow the preceding steps to send reset password link mail again. 

After password is reset successfully, you can sign in with the new password.


## Region Instances for TIBCO Control Plane

There are multiple instances for the TIBCO Operated Control Plane available in different regions. When your subscription is provisioned for TIBCO Operated Control Plane , an invitation email is sent to you, which contains a sign in link to TIBCO Operated Control Plane . 

Note: Region instances are available for TIBCO Operated Control Plane . For self-hosted TIBCO Control Plane , region instances are not applicable. 

The following instances are used for TIBCO Operated Control Plane : 

- US - Region Oregon: https:// <host-prefix> .us-west.my.tibco.com 

- Europe - Region Ireland: https:// <host-prefix> .eu-west.my.tibco.com 

Host prefix is unique prefix for the organization configured when provisioning subscription.


## Whitelisting Requirements for TIBCO Control Plane

You must whitelist the following URLs to allow outbound traffic from data plane to TIBCO Control Plane for users accessing it from behind any firewalls. 

In the following table, host prefix is unique prefix for the organization configured when provisioning subscription. 

Note: This topic is applicable for TIBCO Operated Control Plane environment and not applicable to self-hosted TIBCO Control Plane . 

AWS US- Oregon Region 

Component URL 

TIBCO Control Plane 
https:// <host-prefix> .us-west.my.tibco.com 

tunnel https:// <host-prefix> .us-west.tunnel.tibco.com 

Authentication using TIBCO Account 
https://sso-ext.tibco.com 

https://accounts.tibco.com 

AWS Europe - Ireland Region 

Component URL 

TIBCO Control Plane 
https:// <host-prefix> .eu-west.my.tibco.com 

tunnel https:// <host-prefix> .eu-west.tunnel.tibco.com 

Authentication using TIBCO Account 
https://sso-ext.tibco.com 

https://accounts.tibco.com 

## TIBCO Control Plane Egress IP Addresses 

TIBCO Control Plane initiates connections to customer LDAP servers when you configure LDAP as an alternative to external IdP. You must whitelist TIBCO's egress IP addresses for these connections as specified in the following table. 

Region IP Address 

us-west-2 (Oregon) 
100.21.48.36 

eu-west-1 (Ireland) 54.75.122.221
