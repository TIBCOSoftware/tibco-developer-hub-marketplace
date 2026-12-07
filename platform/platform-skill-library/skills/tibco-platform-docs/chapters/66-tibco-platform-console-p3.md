# TIBCO Platform Console (Part 3)

## Uninstalling Default Identity Provider (IdP)

The Default IdP is a temporary IdP until Corporate IdP is configured and required for all TIBCO Control Plane instances. For enhanced security and to free up idle resources running in your cluster, Default IdP can be uninstalled once the Corporate IdP is confirmed to be successfully integrated with TIBCO Control Plane . 

Note: This is a non-revertible action and it cannot be undone. All default IdP related configurations and users' passwords are deleted. 

Before you begin 

- You must have configured corporate IdP for all Control Planes and TIBCO Platform Console . You must have disabled default IdP for all users. 
- You must have Owner, IdP Manager, or Team Admin permission. For more information, see Permissions . 
- Ensure that kubectl is installed. 

Procedure 
- Find the current installed version of tibco-cp-base: 
helm ls -A | grep tibco-cp-base

Output:
tibco-cp-base cp1-ns 2 2024-11-25 16:03:02.4285482 -0800 PST deployed tibco-cp-base-1.3.358 1.3.0-HF2 

For example, here the installed version is 1.3.358. Alternatively, you can fetch the chart version using the following command by using jq command-line JSON parser. 
helm ls -aA -o json | jq -r '.[] | select(.name=="tibco-cp-base") | .chart' | awk -F- '{print $NF}' 

Output:
1.3.358

Note: this requires jq to be preinstalled on the machine. 

Use this tibco-cp-base chart version in the next step. 

- Disable Default IdP component 
helm upgrade --install --reuse-values -n <namespace> tibco-cp-base tibco-cp-base --repo "https://tibcosoftware.github.io/tp-helm-charts" --version "<current_tibco-cp-base_chart_version>" --set tp-cp-core.identity-provider.enabled=false 
Note: Use the value obtained from step 1 for <current_tibco-cp-base_chart_version> . 

This will upgrade the tibco-cp-base chart to the same chart version but this will disable and delete all identity-provider pods and deployment. 

- Confirm successful uninstall of the default IdP. 
kubectl get pods -n <namespace> | grep provider

This should be empty

kubectl get deployment -n <namespace> | grep provider

This should be empty


## Configuring Email Server

You must have access to an email service to send emails from TIBCO Control Plane. Currently, TIBCO Control Plane supports Amazon SES, SMTP, SendGrid, and Microsoft Graph. 

Before you begin 

- If you are using the Amazon SES email service, you must have configured from and reply to email address. For more information, see Amazon SES documentation . 
- If using Microsoft Azure’s Graph API as an email service, you must have registered an App of type single tenant under Microsoft Entra and grant it the Application Permission of Mail.Send . 

- Register a new App under Entra Admin Center of type “Accounts in this organizational directory only (single tenant)”. There is no need for a redirect URI because there is no user interaction. 

- In the app’s Manage / API Permissions menu, add an Application Permission under Graph API section. The only required permission is Mail.Send permission. You need to grant admin consent for your organization to the app. 

- Under Certificate and secrets establish the credentials for this app. You have a choice between certificates (public-private keys) or client secrets. 

- App details need to be provided as specified in the following table. 

Procedure 
- Sign in to TIBCO Platform Console . Click Email Server Configuration from side navigation bar. 

- Click the edit icon. Select the type of email service. 

- Depending on type of email service, specify the configuration details and click Save . 

Field 
Deprecated Value from 

tibco-cp-base chart 

Mandatory/ 

Optional 
Description 

Email Service Type emailServerType Mandatory 
Type of email service you have set up for email notifications. 

Supported values: 

- SMTP 

- SES 

- SendGrid 

- Microsoft Graph 

SES and SendGrid can be used in production environment. 

SMTP can be used for local deployment. 

SES Email Service Configuration 

ARN emailServer:
ses:
arn: "" 
Mandatory 

Amazon Resource Name (ARN) for Amazon SES. 

Example: arn:aws:ses:us-east-1:123456789012:identity/user@example.com 

SMTP Email Service Configuration 

SMTP Host Name emailServer:
smtp:
server: "" Mandatory Host name of the SMTP Server. 

SMTP Port port Mandatory 
The port number used by the SMTP server. 

The default port value is 25. Use a port ending in 465 or 443 for TLS connections. Otherwise, the client switches to TLS connection if the server supports the STARTTLS command. 

Custom Certificate customCertsSecretName Optional Set this field to the name of the secret containing SMTP TLS certificates. This option is only required for certificates, which are not issued by well-known CAs. Both PEM and DER formats are supported. 

Use Credentials Select Use Credentials checkbox to use authentication to the SMTP server. 

SMTP Username username If applicable Username for authentication to SMTP server 

SMTP Password password If applicable Password for authentication to SMTP server 

Insecure: skip TLS verification insecureSkipVerifyTls: "false" Optional In limited, controlled environments, you can select this option to bypass TLS certificate validation. This option can be used if the certificate is invalid and trusting it explicitly by adding into the secret does not help. The encryption protects you from a passive observer but not from an active man-in-the-middle attack. It is insecure and must not be used in production. 

Microsoft Graph Email Service Configuration : You can either specify credentials manually or upload JSON 

Directory (tenant) ID Mandatory Required value from Azure 

Application (client) ID Mandatory Required id of the Application 

Select Client Authentication Select authentication type 

Private key Mandatory 
Preferred alternative of client’s credentials; in either PEM or DER format. 

Certificate Mandatory Required if private key is provided; in either PEM or DER format. 

Client Secret emailServer:
graph:
clientDetailsSecretName: name Mandatory 
Details for calling the graph API should be specified inside a Kubernetes secret. 

For creating Kubernetes secret and rotating client’s credentials, see Providing and Updating Graph API Details in a Kubernetes Secret . 

Skip saving non-sensitive emails in the Sent folder emailServer:
graph:
skipSentFolder: boolean Optional This field controls whether non-sensitive emails are saved in the Sent folder. Graph API leaves by default a copy of the emails in the Sent folder. Sensitive emails from TIBCO Control Plane , for example: to reset passwords or invites with activation links, will never appear on the Sent folder. The operator has the option to control the behavior for non-sensitive emails, for example: alerts. 

SendGrid Email Service Configuration 

API Key 
emailServer:
sendgrid:
apiKey: "" Mandatory Key to authenticate access to SendGrid email services. 

From and reply to email address fromAndReplyToEmailAddress Mandatory From and reply to an email address to be used by the email service. 

Email address receiving cron job reports cronJobReportsEmailAlias Optional Cron Job reports are sent to this email alias if configured. 

Optional notification email address platformEmailNotificationCcAddresses Optional Optional email address to mark as CC for subscription email notifications. 

Subtopics


## Providing and Updating Graph API Details in a Kubernetes Secret

The client details to access the Graph API for sending email must be stored in a Kubernetes secret. Kubernetes secret must be in the same namespace as that of TIBCO Control Plane. You can use one of the following alternatives to store details in a Kubernetes secret. 

Alternative 1 

Put all the client details in a JSON file and then create the secret from it. 
## sample content; ensure it is valid JSON content
jq . < client-details.json
{
"tenant_id": "2391a641-26b7-4339-b3b4-529b609fbf85",
"client_id": "38442a6b-8455-4de3-80e1-42201852da16",
"private_key": "MIIEvQIBADANBgkqhkiG9w0BAQEFAA... DER format; PEM also accepted",
"x509_cert": "-----BEGIN CERTIFICATE-----\nMIIC ... PEM format; DER also accepted"
} 
Create a Kubernetes secret from the JSON file: 
kubectl create secret generic secrets-name --namespace <namespace> --from-file=./client-details.json 
Alternative 2 

Create a Kubernetes secret with explicit values. 
kubectl create secret generic secrets-name --namespace <namespace> \
--from-literal=tenant_id=2391a641-26b7-4339-b3b4-529b609fbf85 \
--from-literal=client_id=38442a6b-8455-4de3-80e1-42201852da16 \
--from-literal=client_secret=MyClientsSecretComesHere 

## Rotating Client Credentials 

Use the following steps to rotate or update any client details in the Kubernetes secret: 

- Update the existing secret with the new values. When editing a secret, the values may be shown in base64-encoded format. In that case, you must encode your clear-text values. Ensure to omit the trailing newline. 
echo -n secret-data | base64 
- Restart the tp-cp-orchestrator deployment: 
kubectl rollout restart -n <namespace> deployment/tp-cp-orchestrator 
- Monitor the deployment for any errors. Wrong values for the clientDetailsSecretName will raise a CreateContainerConfigError . Any wrong details in the secret will raise a CrashLoopBackOff with details shown in the logs. If the secret does not exist, then deployment fails with CreateContainerConfigError .


## Maintenance Mode

Maintenance
Mode allows SREs and platform administrators to put the Control
Plane into a Read-Only state during planned maintenance windows — such as
database migrations, schema upgrades, or data repairs. In this mode, all
user-initiated write operations are blocked while read operations continue to
function normally. Internal system processes (monitoring agents, Data
Plane Proxy) are unaffected and continue to operate. 

The platform also supports a System Notification Banner that administrators can
use to communicate upcoming release information, scheduled maintenance alerts, or
general notices on the login pages, independently of maintenance mode.

Both features are managed from the Settings section in the TIBCO Platform
Console. 

## What Remains Available During Maintenance Mode 

The following table summarizes what end users can and cannot do while maintenance mode is active. 

Action 

Available During Maintenance 

Sign in / sign out 

Yes 

Browse subscriptions, data planes, apps 

Yes 

View configurations and settings 

Yes 

View team members and permissions 

Yes 

Create / update / delete resources 

No — 503 error with maintenance message 

Invite or remove team members 

No — 503 error with maintenance message 

Generate or revoke OAuth tokens 

No — 503 error with maintenance message 

Register new OAuth clients 

No — 503 error with maintenance message 

Warning: Maintenance Mode blocks write operations through the UI, but does not prevent commands copied from the UI from being run directly in a command-line shell. If you copy and run Data Plane delete or modification commands outside the UI while Maintenance Mode is active, those operations will succeed and can cause data integrity issues. Avoid running such commands manually until Maintenance Mode is deactivated. 

## Activating Maintenance Mode 

Before you begin 

- You must have Admin permission in TIBCO Platform Console . 

- Coordinate with your team before activating maintenance mode. 

- If performing a database migration or schema upgrade, activate maintenance mode before starting the maintenance procedure to prevent data corruption from concurrent writes. 

Procedure 
- In the TIBCO Platform Console , select Settings from the left side navigation. 

- Select Maintenance Mode from the Settings submenu. 

The Maintenance Mode settings page opens, showing the current status of the platform with the Read only mode toggle and an informational banner. 

- Turn on the Read only mode toggle. The Enable maintenance mode confirmation dialog opens. 

- (Optional) To set a custom banner message, select the Show a custom banner message checkbox. The text area becomes editable — enter the custom message (up to 500 characters). 

- Click Enable to confirm. 

The platform transitions to Read-Only mode and a success notification confirms "Maintenance mode enabled successfully" . The maintenance banner appears across all Control Plane and Platform Console pages. 

Note: Regional replicas may take a few minutes for read-only mode to activate. Wait for the maintenance banner to appear on the TIBCO Control Plane UI before starting migrations or upgrades to protect data integrity. 

## Disabling Maintenance Mode 

Procedure 
- On the Maintenance Mode settings page, turn off the Read only mode toggle. 

- In the confirmation dialog, confirm the intent to restore normal operations. 

- Click Disable to confirm. 

The platform returns to Active mode. A success notification confirms "Maintenance mode disabled successfully" . The maintenance banner disappears from all pages and all write operations resume normally. 

## Managing the System Notification Banner 

The System Notification Banner allows administrators to display a general-purpose notice on the Control Plane and Platform Console login pages — for example, to pre-announce an upcoming maintenance window, a scheduled upgrade, or other platform-wide information. The notification banner can be used independently of maintenance mode. 

## Creating a Notification Banner 

Procedure 
- In the TIBCO Platform Console , select Settings from the left side navigation. 

- Select System Notification Banner from the Settings submenu. 

The System Notification Banner settings page opens with an informational banner and the Notification banner toggle. 

- Turn on the Notification banner toggle. The Notification banner message dialog opens with a text area. 

- Enter the notification message to display (up to 500 characters). 

- Click Save . 

The notification banner appears on the Control Plane and Platform Console login pages. 

## Updating or Disabling the Notification Banner 

- To update the message, click the Update link below the current message, edit the text in the dialog, and click Save . 

- To disable the banner, turn off the Notification banner toggle and confirm. The banner is removed from the login pages.
