# TIBCO Platform Console (Part 1)

## TIBCO Platform Console

TIBCO Platform Console is used to manage subscription of TIBCO Control Plane . It is a tool used to set up the Control Plane. The TIBCO Platform Console allows you to provision and monitor the TIBCO Control Plane subscriptions and corporate IdPs from a central place. 

Subtopics


## Signing in to TIBCO Platform Console

## Signing in to TIBCO Platform Console for the First Time 

When you deploy TIBCO Control Plane , the first admin user will not receive an activation email, even if the email service is configured. Instead, their initial password must be set either during deployment or retrieved from the system logs. 

## Retrieving Initial Password from Create Admin Job Logs 

If you did not set the adminInitialPassword in the tibco-cp-base chart values file during deployment, you can retrieve the password for the first admin user from the logs. 

Note: The create-admin-user job is deleted four hours after deployment, so you need to retrieve the password within that timeframe. 

Procedure 
- Get the create admin job details by running the following command: 
kubectl get jobs -n <control_plane_namespace> | grep tp-control-plane-ops-create-admin-user 
- Get the logs and search for the initial password by running this command: 
kubectl logs -n <control_plane_namespace> jobs/<job-name> | grep initialPassword 

First-Time Login and Next Steps 

Once you have the initial password, you can sign in to the TIBCO Platform Console. Use the Default IdP for this first login. 

You must reset the password during your first login. After that, you can begin provisioning subscriptions, setting up an external IdP, adding more admin users, and so on.


## Resetting Forgotten Password

If you have forgotten your TIBCO Platform Console password, you can reset it by using Forgot Password option. 

Procedure 
- On TIBCO Platform Console sign in page, click Forgot Password . 
- Provide your email address. Email is sent to the email address which contains link to reset password. 
- Click on the link in email to reset password. Specify a new password and click Reset Password . The reset password link in the email is valid for 30 minutes only. If reset password link expires, you must follow the preceding steps to send reset password link mail again. 

After password is reset successfully, you can sign in with the new password.


## TIBCO Platform Console Home Page

After you sign in to the TIBCO Platform Console , the Home page is displayed. The username with which you have logged in is shown in the upper-right corner. The Get started card provides an overview of setting up TIBCO Control Plane . 

The Home page displays the Provisioning a Subscription and Configure IdP cards.


## Provisioning a Subscription

In TIBCO Platform Console , click the Subscription menu on the sidebar. 

On the Subscription page, you can view the number of subscriptions, the ways to provision a subscription, and filter the subscriptions. 

You can provision a subscription through one of the following methods: 

- Provisioning Subscription through Editor 

- Provisioning Subscription through Wizard 

Subtopics


## Provisioning Subscription through Editor

In provisioning subscription through editor, you need to modify the details in the provided JSON template. 

Before you begin 

- You must have Admin permission. 

Procedure 
- On the Subscription page, click Provision via Editor . 
- Update the fields in the JSON editor template. 

Note: If the email server is not configured, specify temporary password for the first TIBCO Control Plane user. If the email server is not configured, no email is sent to the subscription owner. Therefore, the login credentials including password and URL must be noted down and shared with the owner in an offline way for signing into their Control Plane subscription. 

Field Description 

Email Address Email address of the Control Plane subscription owner 

First Name First name of the Control Plane subscription owner 

Last Name Last name of the Control Plane subscription owner 

Password If the email server is not configured, specify temporary password for the owner. 

Country Country of the subscription owner 

Organization Name The name of the organization 

Owners allowed The number of owners allowed in a subscription. You can have a maximum of 10 owners. 

Host prefix The unqualified hostname of the TIBCO Control Plane . All TIBCO Control Plane subscriptions are part of the same domain. 
For example: <myhostprefix.company.com> . 

Use default Idp If you choose the default IdP, when TIBCO Control Plane gets installed, it uses the Default IdP for configuring or adding users. Default Idp is included by default in TIBCO Control Plane . To configure corporate IdP, see Configure IdP . 

- Click Provision . 

Result The subscription result is displayed on the Result pane.


## Provisioning Subscription through Wizard

In provisioning subscription through the wizard, you need to enter the details on the provided panel. 

Before you begin 

- You must have Admin permission. 

Procedure 
- On the subscription page, click Provision via Wizard . 
- On the User Details screen, enter the following information and click Next . 

Note: If the email server is not configured, specify temporary password for the first TIBCO Control Plane user. If the email server is not configured, no email is sent to the subscription owner. Therefore, the login credentials including password and URL must be noted down and shared with the owner in an offline way for signing into their Control Plane subscription. 

Field Description 

Email Address Email address of the Control Plane subscription owner 

First Name First name of the Control Plane subscription owner 

Last Name Last name of the Control Plane subscription owner 

Password If the email server is not configured, specify temporary password for the owner. 

Country Country of the subscription owner 

- On the Subscription Details page, provide the following details: 

- Organization Name : The name of the organization. 
- Owners allowed : The number of owners allowed in a subscription. You can have a maximum of 10 owners. 
- Host prefix : The unqualified hostname of the TIBCO Control Plane . All TIBCO Control Plane subscriptions are part of the same domain. 
For example: <myhostprefix.company.com> . 

- Select Use Default IdP or Configure corporate IdP . 
If you choose the default IdP, when TIBCO Control Plane gets installed, it uses the Default IdP for configuring or adding users. Default Idp is included by default in TIBCO Control Plane . To configure corporate IdP, see Configure IdP . 

- (Optional) To use a custom container registry for TIBCO component docker images, specify the container registry details. By default, TIBCO Control Plane uses JFrog registry. This section is to provide the custom container registry details from where to pull the docker images. 
It is your responsibility to manually download the images from TIBCO default registry and push them to your custom registry. For list of images need to be pushed to your private registry, see Pushing Images to Custom Container Registry . 

This configuration is applicable by default to all data planes in the subscription. 

Field Description 

Registry URL 
The URL of the container registry. 

Example: registry.acme.io 

Repository The name of the repository 

Registry Authentication Registry Authentication 

Username The username to access the container registry. 

Kubernetes Secret The name of a pre-created Kubernetes secret containing the registry credentials. Use this as an alternative to providing a Username and Password . Ensure that secret is created in all the namespaces in Data Plane. 

None No authentication is required 

- Click Next to preview the subscription. 
- On the Preview page, you can view the user and subscription details. Before provisioning, check the details, click the icon to modify them. 
- Click Provision . 

Result You can view the subscription card on the Subscription page with all the information.


## Managing Subscription

After provisioning, you can perform the following tasks from the subscriptions page. 

Subtopics


## Viewing  Subscriptions

# Viewing Subscriptions 

You can view the provisioned subscriptions in the Subscription menu. The subscription card has all the details including the name of the organization, host prefix, the date and time of subscription provisioning, the number of owners, subscription ID, and account ID. 

If you have not configured the IdP, the subscription card shows IdP not configured link. Click the link to Configure IdP . 

To view detailed information of any individual subscription, perform the following steps. 

Procedure 
- To view the subscription details, go to the Subscription menu on the sidebar. 
- To view the detailed information of the subscription and the registered Data Plane , click Go to Subscription details . 

Result You can now view the subscription details, IdP configuration status and the registered Data Plane details. 

## Viewing Data Plane 

On the Subscriptions detail page, you can view the Data Plane registered within that subscription along with the registration details. To know more about an individual Data Plane , perform the following steps: 

Procedure 
- To view the details of the Data Plane , click Data Plane ID . 
- On the Data Plane page, in the Capabilities tab, you can view the ID, Instance ID, Capability Name, Region, Status, Namespace, Tags, and Version of all the deployed capabilities on that particular Data Plane . You can sort and search the ID and Instance ID accordingly. 

- On the Infrastructure Components tab, you can view the component information that is ID, Instance ID, Infrastructure component name, Region, Status, Namespace, Tags, and Version . You can sort and search the ID and Instance ID accordingly. 

Result The Data Plane detail table is displayed.


## Updating Subscription Details

To change the subscription details, such as organization name and the number of owners allowed, perform the following steps: 

Before you begin 

- You must have Admin permission to update subscription details. 

Procedure 
- On the subscription page, click the icon. 
- To make changes to the existing subscription details, click Update Settings . In the wizard you can change the Organization name and Owners allowed. 
- Click Update to apply the updates to the subscription, or Cancel . 

- To revert the updates made to the existing subscription, click Reset to Existing settings . 

Result You can now view the modified subscription details on the card. 

## Updating Data Plane Limit 

After provisioning a subscription, if you want to increase the Data Plane numbers in a subscription, follow the below steps: 

Procedure 
- On the subscription card, click the icon. 
- Go to Update Data Plane Limit . Enter the Data Plane Limit. 
- Click Update or Cancel . 

Result The Data Plane limit is updated.


## Filtering a Subscription

Perform the following steps to filter a subscription: 

Procedure 
- On the Subscription page, click Filter by . 
- Choose any of the given options and enter the data accordingly. You can filter the subscription according to Subscription ID, Account ID, Host Prefix 
- If you want to clear the chosen fields, click Clear 
- To apply the selected filter, click Apply or Cancel to discard. 

Result The subscriptions with the applied filter are displayed.


## Disabling a Subscription

Follow the below steps to disable a subscription. 

Before you begin 

- You must have Admin permission. 

Procedure 
- On the Subscription page, click the icon. 
- Click Disable and add a comment in the dialog. 
- Click Next . 

Result The subscription card is disabled, but you can still access the subscription information on the card. 

What to do next You can enable the subscription whenever required. Click icon and then click Enable.


## Viewing Logs

All the log details of the subscriptions are displayed. To view the logs perform the following steps. 

Procedure 
- To view the log details by email address, enter the email ID and click Get Data Plane . Now select the Data Plane for which you want to view the logs. Select the Service Name from the dropdown and click Configure . 

- And if you want to view the logs by Manual Input method, enter the Subscription ID, DataPlane ID, Namespace and select the service from the drop-down and click Configure . 

Result The log details such as Log level, Time, Caller, Message is displayed. You can toggle between table and Raw button to view the logs. 

What to do next To filter the log, click Filters icon and select any or all of the log level filters, such as Error, Warning, Info and Debug. Click Apply.


## Deleting Subscription

You can remove a subscription permanently by using the Delete option. 

Procedure 
- In TIBCO Platform Console , click the Subscriptions menu from the sidebar. 

- Click the vertical ellipsis icon on the subscription card. 

- To delete a subscription, click Delete . The confirmation dialog opens. 

- Optionally, to delete all data related to Subscription, select the Delete History checkbox. 

- Click Delete . The subscription gets deleted.


## User Management

In the TIBCO Platform Console User Management, you can manage the Identity Provider (IdP) and users of the subscription. 

Subtopics


## Managing Users

Users are the individuals who can use their assigned permissions to access TIBCO Platform Console and perform different operations. 

Before you begin 

- You must have Admin permission to manage users and their permissions. 

## Adding a User and Assigning Permissions 

You can add one or more users and assign permissions to them. You can perform these steps from the Users or Permissions page in User Management. 

Procedure 
- Navigate to User Management > Users . 
- Click Add users and specify the email addresses of the users. You can also add multiple users at once. Click Next . 

- Select permission from the left pane. To assign the permission to the user, in the right pane, select the Grant permission checkbox. You can add multiple permissions at a single time. To allow users to sign in using Default IdP, select the Allow checkbox. By default this checkbox is not selected. For more information about permissions, see TIBCO Platform Console Permissions . 

- Click Next . 

- Preview the permissions assigned to the user. 

- Click Apply Permissions . 

The new user is added successfully with the assigned permissions. 

## Managing Users Information 

You can view the following information in the users table: 

- Email: An email of the user. Click the email to view the user's details. 

- Last Login: Displays the last time when a user signed in. 

- State: Displays the user status. Users are initially Invited , at which point an email is sent to their email address. Once that email is acted upon and the user establishes the account, the status changes to Active . 

You can perform the following tasks by clicking the vertical ellipsis icon of invited users. 

- Resend invitation: If the user has not received the email sign-in invitation, you can resend it. This option is available for invited users only. 

- Retract invitation: Cancel the invitation. This option is available for invited users only. This option is available for invited users only. 

The following options are available for active users only. 

- Update permissions: Update the permissions assigned to the user. See Updating Permissions . 

- Delete user: Delete the user from the account. 

- Disable sign in via Default IdP: This option is to disable user sign-in to TIBCO Platform Console by using default IdP. You must have configured corporate IdP before disabling default IdP sign for an user. 

- Enable sign in via Default IdP : This option is to enable user sign-in to TIBCO Platform Console by using default IdP.
