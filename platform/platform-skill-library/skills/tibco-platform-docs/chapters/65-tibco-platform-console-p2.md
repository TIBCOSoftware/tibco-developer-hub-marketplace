# TIBCO Platform Console (Part 2)

## Managing IdP Groups

IdP Groups are logical collections of user identities. An Identity Provider (IdP) manages these groups. The IdP can be either SAML or LDAP. You assign permissions in TIBCO Platform to these groups rather than to individual users. This allows you to manage users at the IdP level. Teams are an alternative collection of users. You manage Teams at the Control Plane level. 

Assigning permissions to IdP Groups is only possible if an external identity provider that supports IdP Groups has been configured. 

## Assigning Permissions to IdP Groups 

Before you begin 

- The IdP manager must have configured Corporate IdP. 
- You must have Admin permission. 

Procedure 
- In TIBCO Platform Console , navigate to User Management > IdP Groups . Click Assign Permissions. 

- Select the group name and group value configured in your identity provider and click Next . Group value is text field and case sensitive. You can add multiple IdP Groups by using the Add new button. If multiple IdP Groups are added, the permission is assigned using the OR operation for users in multiple IdP Groups. 

The external IdP has a small set of group names. For example: Location, Manager Name, Cost Center, Business Group etc. Users have different values depending on their membership. Multi-valued attributes such as memberOf are also supported. 

While assigning permission, you select group name from the drop down and the corresponding value. For example, you can select group name as Location and value as New York, so that employees from New York gets assigned the permission. If you add one more group as Manager and value as John. Then employees with location as New York or Manager as John gets assigned the permission. 

Note: All the assigned permissions apply to all the selected users and IdP Groups in the list. You can update the permissions later by using the Users or IdP Groups pages in the User Management. 

- For more information about assigning permissions, see Managing Users . 

## Viewing Group Details 

On the IdP Groups page, click the group name to view group details and assigned permissions. To update permissions, click the vertical ellipsis icon next to the group and click Update permissions . If you have assigned any permission to group then only the group is listed in this IdP Groups list.


## TIBCO Platform Console Permissions

Permissions specify user access to perform different tasks in TIBCO Platform Console such as provisioning subscriptions and configuring corporate IdPs. You can assign one or more permissions to individual users based on your business needs. 

Note: If you update a user permission and the user is logged in, the user must reload the page for the changes to take complete effect in the UI. 

Permission Description 

Admin 
Admin with this permission can perform all operations in TIBCO Platform Console . 

Example: 

- Provision subscription 

- Update, disable, delete subscription 

- Add, edit, and remove other users 

- Assign and update permissions to other users 

- View permissions assigned to users 

- Enable or disable Default IdP Sign in for any user 

IdP Manager 
User with this permission can: 

- Configure and manage Corporate IdP for the enterprise from the User Management > Configure IdP page. 

- View details of the Subscriptions 

Viewer 
Users with this permission can view details of Subscriptions, Data Planes, Users, IdP Groups, Permissions, and IdP.


## Updating TIBCO Platform Console Permissions

You can update the permissions of users from the Users page. 

Note: If you update the user permissions and if the user is already signed in, the user must reload the page for the changes to take complete effect in the UI. 

Before you begin You must have Admin permission to manage users and user permissions. 

## Updating User Permissions 

Procedure 
- In TIBCO Platform Console , navigate to User Management > Users . 
- Click the vertical ellipsis icon next to the user. 
- Click Update permissions . 
- Add a new permission or delete an existing permission. 
- Preview the permissions assigned to the user. 
- Click Update Permissions . 

## Revoking Permissions 

You can revoke permissions assigned to the user. 

Before you begin You must have Admin permission to manage users and user permissions. 

## Revoking User Permissions 

Procedure 
- In TIBCO Platform Console , navigate to User Management > Users . 
- Click the email address of a user. The permissions assigned to the user are displayed. 
- Click the vertical ellipsis icon next to a permission. 
- Click Revoke permission .


## Configure IdP

TIBCO Platform supports connecting to corporate IdP instead of the built-in Default IdP. The two supported protocols are SAML and LDAP. SAML can be configured in TIBCO Platform console whereas LDAP in individual Control Plane subscription screens. 

In SAML protocol, TIBCO Control plane is a Service Provider (SP) which initiates a login request to the IdP via the browser. The IdP responds with the SAML assertion, again via the browser. IdP-initiated login is not supported. For more information about how to construct a URL which can take you to Corporate IdP and then TIBCO Control Plane, see, Bookmarking URL to Bypass Landing Page . 

## Configuring SAML IdP 

Before you begin 

- For provider details, Entity ID URLs of the identity provider and service provider are required. 
- IdP Upload Certificates to trust is the certificate service provider should trust from IdP (to ensure mutual trust has been established). 
- You must have IdP Manager permission. 

Procedure 
- In TIBCO Platform Console , go to User Management > Configure IdP and click Configure Corporate IdP . You can also navigate Configure IdP from the Home page. Click the Configure IdP button on the Configure IdP card. 
- On the Provider Details , select the host from the dropdown list. Enter the Identity provider's entity ID and the Service provider's entity ID . Then, enter the comments (optional) and click Next . 
- On the Sign-On and Logout , provide the following details and click Next . 

Field Description 

Sign On 

- Enter the IdP's Single Sign-On URL . Users are redirected to this URL when they are logging in. 

- Select the POST or Redirect Binding method for SSO requests. 

Expect encrypted payload from IdP If the checkbox is selected then either the SAML assertion or all SAML attributes must be encrypted by IdP, otherwise the login request will be rejected. 

Logout 
To issue a Single Logout (SLO) call to the IdP when signing out of the TIBCO Control Plane , select the checkbox. 

- Enter the Idp's Single Logout URL . 

- Select the POST or Redirect Binding method for the SLO request. 

Note: Assertion Consumer Service URL is where your IdP must post the SAML response. You must configure the following Assertion Consumer Service URL in your IdP: https://<adminHostPrefix>.<dnsDomain>/idm/acscallback .
Also logout URL must be https://<adminHostPrefix>.<dnsDomain>/idm/logout . 

Note: When upgrading to TIBCO Control Plane 1.15.0, administrators must update their IdP configuration whitelisting to include the new Platform Console hostname. This update is essential, especially for Microsoft Entra servers, to prevent authentication failures. Other SAML compliant servers must honor the signed SAML Authentication Request without requiring whitelisting. 

- Certificates that are mutually trusted establish the identities of the Identity Provider (IdP) and the Service Provider (SP). On the Certificates , the Service Provider Certificate is selected as Generated by Control Plane by default. Sign requests is also checked by default, which sends a signed authentication request to the IdP. You can select the signature algorithm to use from the dropdown menu. 

Upload the IdP certificates to trust . Upon uploading, you view, delete, or download the certificate. You can upload up to 3 certificates. 

Note: Only certificates with .pem file extension are allowed to upload. For example, okta.pem . 

By default, the Service Provider Certificate is generated from the Control Plane . Click Next . 

- On the IdP Groups , you need to configure the IdP Groups from your IdP that are displayed in the SAML assertion. Enter the group details such as First Name, Last Name, Email, and USER ID/ Subject for SAML assertion. For example, you can add details such as manager, department, location and so on. 

Enter the group names for role-based access control (RBAC). To add a new group name, click Add New . You can specify one or more IdP Groups (max 10) from your IdP that are expected in the SAML assertion and map those values when assigning permissions. Ensure all group names are 48 characters or less. Click Submit . 

Result Upon submitting, you can view the successfully Configured Corporate IdP. Click Go to Configured IdP to see it in the Corporate IdP list. You have to download or copy the (.json) metadata file and upload it to your IdP server. Click OK . 

What to do next 
After configuring IdP from Platform Console, you can sign in to TIBCO Control Plane by using your corporate email Id. 

## Viewing Corporate IdP Details 

You can view a list of all corporate configured IdPs in the Corporate IdP table. The Corporate IdP table displays the following information: Host Prefix, IdP ID, Service Provider ID, Required for all users . 

You can enable or disable default IdP for all user by using the toggle button Required for all users. By default, this is disabled. That means users can sign in by using corporate IdP or default IdP. 

To view the details of a configured corporate IdP, click the expand icon. 

You can also perform the following task in the Corporate IdP table. 

## Update the Configured Corporate IdP 

To update the Configured Corporate IdP, click the vertical ellipsis icon and follow the above procedure. 

Note: While updating the configured corporate IdP, you cannot select the host prefix. But, you can edit all other fields if required. 

## Copy the Configured Corporate IdP 

Each Control Plane (host) needs to have its own configuration of the Corporate IdP because the URLs are different. Rather than starting from scratch, you can copy an existing configuration and change the parameters as needed. The applicable host has to be different. To copy the Configured Corporate IdP, click the vertical ellipsis icon and complete the procedure. 

Note: Upon copying, the Configure Corporate IdP form fields get auto-filled but you can edit them if required. 

## Delete the Configured Corporate IdP 

To delete the Configured Corporate IdP, click the vertical ellipsis icon. The Delete Corporate IdP popup window opens. Enter the required comment. To delete the entire configured corporate IdP history, click the Delete history checkbox, and click Delete . 

## Configuring LDAP IdP 

Before you begin 

- Your organization must have an LDAP directory. This directory must be accessible from the Control Plane. 

- Provide administrative user credentials. We query the LDAP directory using given credentials. 

- Group membership is captured only when a group has users. You can assign permissions to LDAP groups or users. 

- You must have IdP Manager permission in TIBCO Control Plane. See Permissions for details. 

## LDAP IdP Configuration Process 

The IdP Manager configures the LDAP connection. This process is configurable for every Control Plane subscription. A successful connection and authentication test must pass before you save the configuration. 

## Configuration Parameters 

The following table describes the LDAP IdP configuration parameters: 

Parameter Description 

Server URL This is the LDAP server URL. Acceptable schemes are ldap and ldaps. For example: ldaps://server.example.com:3289 . 

Bind User DN This is the Distinguished Name of a user. The system binds this user to the LDAP directory. It searches for users and groups and verifies credentials. 

Bind User Password This password is saved in the encrypted format in the database. You must provide it every time you modify the LDAP configuration. 

Group Id Attribute This attribute holds the group's name. The system passes this name to TIBCO Platform. A typical value is CN. 

Group User Attribute This attribute denotes member users. A typical value is member. 

Sub Group Attribute This attribute denotes other subgroups. Often, the value is member. 

Groups Search Base DN This is the starting point for searching groups. For example: dc=groups,dc=company,dc=com . 

Group Search Expression This LDAP search expression searches for groups that contain a given user. For example: (&(member={0})(objectClass=group)) . 

User Id Attribute This is the user's ID attribute. For example : sAMAccountName . 

User Search Base This is the starting point for searching users. For example: dc=users,dc=company,dc=com . 

User Search Expression This LDAP search expression searches for the user with the given user ID. For example: (&(sAMAccountName={0})(objectClass=person)) . 

User Password Attribute This is an optional attribute that contains the user's password. 

Trusted Custom Certificates This option is enabled only for the ldaps URL scheme. It applies only if the server presents a self-signed X.509 certificate or a certificate issued by a private Certificate Authority. You can add at most three certificates. 

Test configuration You use a username and password to test whether user credentials validate. These are not part of the configuration and are not persisted. The response shows the groups to which this user belongs. The response may truncate to fit the display. 

Subtopics


## Bookmarking URL to Bypass Landing Page

TIBCO Control Plane currently only supports SP-initiated login flow. IdP-initiated login flow is not supported. However, you can achieve the portal use case of IdP-initiated login by navigating to a constructed bookmarkable URL, which will redirect to the corporate IdP and bypass the TIBCO Control Plane landing page. 

Note: This section is only applicable to SAML IdP. 

Procedure 
- Update the following JSON to include TIBCO Control Plane or TIBCO Platform Console landing page URL. 
{ 
"resumeURL": "https://admin.us-west.my.example.com" 
} 
- Base64 encode the above JSON. 
- URL encode the base64-encoded JSON. 
- Update the following URL with the applicable Control Plane or Platform Console host DNS and relayState query parameter value with the URL encoded value. 
https://<ControlPlane or Platform Console HostDNS>/idm/v1/login-saml?relayState=<Base64 encoded relayState JSON> 

For example, if TIBCO Control Plane Host DNS is acme.us-west.my.example.com, then you must perform the following steps: 

Update the JSON to include TIBCO Control Plane landing page: 
{ 
"resumeURL": "https://acme.us-west.my.example.com" 
} 
Base64 encoded RelayState JSON: ewogICAgInJlc3VtZVVSTCI6ICJodHRwczovL2FjbWUudXMtd2VzdC5teS5leG1hcGxlLmNvbSIKfQ== 

URL encoded RelayState: ewogICAgInJlc3VtZVVSTCI6ICJodHRwczovL2FjbWUudXMtd2VzdC5teS5leG1hcGxlLmNvbSIKfQ%3D%3D 

In this case, you can bookmark the following Control Plane URL to authenticate using Corporate IdP and redirect to TIBCO Control Plane landing page: 

https://acme.us-west.my.example.com/idm/v1/login-saml?relayState=ewogICAgInJlc3VtZVVSTCI6ICJodHRwczovL2FjbWUudXMtd2VzdC5teS5leG1hcGxlLmNvbSIKfQ%3D%3D
