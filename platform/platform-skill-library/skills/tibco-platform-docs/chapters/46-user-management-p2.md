# User Management (Part 2)

## Permissions

Permissions specify user access to data planes, capabilities, and applications. You can assign one or more permissions to individual users, teams, or IdP Groups based on your business needs. 

Note: If you directly or indirectly update a user's permission and the user is logged in, the user must reload the page for the changes to take complete effect in the UI. 

## Control Plane Permissions 

Permission Description 

Owner 
Owner with this permission can: 

- Add users and assign permissions to other users including other owners. 

- Assign "Team Admin" permission. 

- Assign "IdP Manager" permission to the user who can configure Single Sign-on. 

- Enable or disable Default IdP Sign in for any user. 

- View the registered data plane on the Data Planes page in read-only mode. 

- Assign permissions to self. 

- View the Home page with all data and access to the data plane monitoring widget. 

- Add, edit, delete Global Observability resource configuration. 

Team Admin 
Team admin with this permission can: 

- Add, edit, and remove other users except owners or IdP managers. 

- Assign and update permissions to other users except owners or IdP managers. 

- View permissions assigned to users. 

- Enable or disable Default IdP Sign in for any user (including himself) except IdP Manager or Owner. 

- View the Home page with all data and access to the data plane monitoring widget. 

- View Data Planes page in read-only mode. 

- Add, edit, delete Global Observability resource configuration. 

View permissions Users with this permission can view details of assigned permissions to other users by navigating to the User Management > Permissions tab. 

IdP Manager User with this permission can configure Single Sign-on for the enterprise from the User Management > Configure SSO page. 

Data plane Manager 
Users with this permission can: 

- Register, manage, or de-register data planes. 

- Create, manage, and delete namespaces on a data plane. 

- View bare-metal applications and related details like machines, metrics, and so on. 

- View Global Observability resource configuration but cannot edit it. 

- View the Home page with all data and access to the data plane monitoring widget. 

Note: You must have Application Manager or Application Viewer permission to view applications for cloud under Assets on the Home page. 

## Data Plane and Capability Permissions 

Note: The following permissions get applied to data planes or capabilities that you selected when assigning permission. To assign permission to the user for all current and data planes which will be registered in future, select All current and future Data Planes checkbox. 

Permission Description 

Capability Manager 
Users with this permission can: 

- Provision, de-provision capabilities. 

- Users have read-only access to all data planes. 

- List namespaces on a data plane. 

- View the Home page with all data and access to click widgets on the Home page for details. 

Note: You must have Application Manager or Application Viewer permission to view applications for cloud and only view applications permission for bare-metal applications in the Assets list on the Home page. 

Application Manager 
Users with this permission can: 

- Users can view, deploy, undeploy, and delete applications of the capabilities. 

- Add, delete, edit tags for applications, data planes, and capabilities. 

- Can be scoped to a specific namespace within a data plane. When namespace-scoped, users can only view, deploy, undeploy, and delete applications within the assigned namespace(s). Also can list namespaces on a data plane. 

- View Home page with all data with access to click widgets on Home page for details. 

Note: In the Cloud Assets list on the Home page, users can only view applications from the data plane or Capability to which the user has access. 

Application Viewer 
Users with this permission can: 

- Users have read-only access to all the applications of the capability. 

- Can be scoped to a specific namespace within a data plane. When namespace-scoped, users have read-only access to applications within the assigned namespace(s) only. Also can list namespaces on a data plane. 

- View the Home page with all data. Users cannot click any widget for details. 

Note: In the Cloud Assets list on the Home page, user can only view applications from the data plane or Capability to which the user has access. 

Application Operator 
Users with this permission can: 

- Start, stop, restart, and scale applications. Deleting applications is not allowed. 

- Configure environment variables for applications 

- Can be scoped to a specific namespace within a data plane. When namespace-scoped, users can perform above operations for applications within the assigned namespace(s) only. 

## Product Permissions 

Users can be granted either READ (view-only) or WRITE (full management) access to specific domains in Control Tower data plane, ensuring that they can only interact with resources according to the permissions assigned. For more information, see Role-Based Access Control (RBAC) for Domains in Control Tower . 

## Namespace Level Permissions 

Application Manager, Application Viewer, and Application operator permissions can optionally be scoped to a specific namespace within a Kubernetes data plane. This enables multi-team environments where each team manages applications only in their assigned namespaces. You can select the one of following checkboxes also to apply changes for multiple namespaces. 

- All current and future capabilities and namespaces : Selects all capabilities AND all namespaces for this data plane. 

- Apply selected namespace permission to all current and future capabilities : Applies the currently selected namespaces across all capabilities at once. 

- All current and future namespaces : This grants access across all current and future namespaces for that capability and the data plan. 

Namespace Permission Scoping Combinations 

Scope Capability Namespace Access 

Data Plane level All All All applications in all namespaces 

Capability-scoped Specific (for example, BW) All All applications for that capability across all namespaces 

Namespace-scoped All Specific (for example, ns-team-a) All applications in that namespace regardless of capability 

Capability + Namespace Specific (for example, BW) Specific (for example, ns-team-a) Only applications for that capability in that namespace 

Note: Data plane Manager retains access to all namespaces. No additional namespace-level assignment is needed for existing users. 

Note: Namespace-level permissions apply only to Kubernetes data planes, not Control Tower data planes. 

TIBCO Developer Hub does not require namespace-level permissions. It only shows "Grant Application Manager/Viewer permission" without a namespace picker. Only capabilities that deploy applications into Kubernetes namespaces (BW5, BW6, Flogo) display the namespace picker. 

For more information, see Managing Namespaces .


## Configuring Single Sign-On

With Enterprise SSO, users can sign in to TIBCO Control Plane by using a Single Sign-on with a corporate account. You must not set up new login credentials specific to TIBCO Control Plane. Instead, users in your organization can easily log in to TIBCO Control Plane with their organization credentials through custom IdP (identity provider). User authentication follows your organization security policies. 

The two supported protocols are SAML and LDAP. Only one is supported at a given time and switching between the two is not yet supported. 

Note: The following steps are applicable to TIBCO Operated Control Plane . For self-hosted TIBCO Control Plane Single-sign on configuration, see Configure IdP . 

## Configuring SAML IdP 

Before you begin 

- Your organization must have an IdP that is compliant with the SAML 2.0 web browser SSO profile. 
- You must have IdP Manager permission in the TIBCO Control Plane. For more information, see Permissions . 

Procedure 
- In TIBCO Control Plane UI, go to User Management > Configure SSO and click Request access . 

- In the Request permission to enable Sign in with Corporate account dialog, enter all the necessary information and click Send. 

An email is sent to the TIBCO Support team. The TIBCO Support team then contacts you with further questions and instructions to set up your IdP. After TIBCO and your IT department have configured and enabled services on both sides to authenticate users, all newly added users in the organization are authenticated by your IdP instead of setting up passwords at TIBCO Accounts. 

## Additional Information 

- As part of the IdP configuration questionnaire, the IdP manager must provide a fixed number of IdP Groups from their IdP. 

- If the IdP manager has to delete any of these IdP Groups after they are configured in TIBCO Control Plane , they must send a request to TIBCO Support. 

- If such a group has attached permissions, deleting the group deletes the attached permissions automatically. TIBCO Support lets the IdP manager know about the attached permissions and get confirmation from IdP manager. 

- The permissions for users who are part of the deleted group are automatically revoked. 

## Configuring External LDAP Server 

Before you begin 

- Your organization must have an LDAP directory. This directory must be accessible from TIBCO's Control Plane IP addresses. 
- Whitelist TIBCO's Control Plane IP addresses. See Whitelisting Requirements for TIBCO Control Plane for more information. 
- TIBCO's Control Plane validates users who sign in with LDAP credentials. User provides the realm name, user ID, and password. The realm's name acts as a shared secret among legitimate users. This filters invalid requests before TIBCO Control Plane passes credentials to the LDAP server. Realm name input field is applicable to TIBCO Operated Control Plane only. For self-hosted Control Plane, user will see User ID and Password fields. 
- Provide administrative user credentials. These credentials query the LDAP directory and validate user credentials. 
- Group membership is captured only when a group has users. You can assign permissions to LDAP groups or users. 
- You must have IdP Manager permission in TIBCO Control Plane. See Permissions for details. 

LDAP Configuration Process 

On the Configure SSO page, click Configure in the LDAP section. The IdP Manager configures the LDAP connection. This process does not require TIBCO Support interaction. A successful connection and authentication test must pass before you save the configuration. 

Configuration Parameters 

The following table describes the LDAP configuration parameters: 

Parameter Description 

Realm name This parameter acts as a shared secret. Users must provide this secret for authentication within TIBCO Control Plane. 

Server URL This is the LDAP server URL. Acceptable schemes are ldap and ldaps. For example: ldaps://server.example.com:3289 . 

Bind User DN This is the Distinguished Name of a user. The system binds this user to the LDAP directory. It searches for users and groups and verifies credentials. 

Bind User Password This password is saved in the encrypted format in the database. You must provide it every time you modify the LDAP configuration. 

Group Id Attribute This attribute holds the group's name. The system passes this name to TIBCO Platform. A typical value is CN. 

Group User Attribute This attribute denotes member users. A typical value is member. 

Sub Group Attribute This attribute denotes other subgroups. Often, the value is member. 

Groups Search Base DN This is the starting point for searching groups. For example: dc=groups,dc=company,dc=com . 

Group Search Expression This LDAP search expression searches for groups that contain a given user. For example: (&(member={0})(objectClass=group)) . 

User Id Attribute This is the user's ID attribute. For example: sAMAccountName . 

User Search Base This is the starting point for searching users. For example: dc=users,dc=company,dc=com . 

User Search Expression This LDAP search expression searches for the user with the given user ID. For example: (&(sAMAccountName={0})(objectClass=person)) . 

User Password Attribute This is an optional attribute that contains the user's password. 

Trusted Custom Certificates This option is enabled only for the ldaps URL scheme. It applies only if the server presents a self-signed X.509 certificate or a certificate issued by a private Certificate Authority. You can add at most three certificates. 

Test configuration You use a username and password to test whether user credentials validate. These are not part of the configuration and are not persisted. The response shows the groups to which this user belongs. The response may truncate to fit the display.
