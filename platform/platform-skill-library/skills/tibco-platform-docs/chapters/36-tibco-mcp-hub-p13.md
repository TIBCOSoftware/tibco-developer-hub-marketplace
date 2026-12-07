# TIBCO MCP Hub (Part 13)

## Troubleshooting MCP Hub

This guide describes common problems that you may encounter when you deploy MCP Gateways, push configuration, federate tools, or issue access tokens. It also provides recovery steps for each issue. Most issues appear as a status indicator on the gateway card or Overview page, or as an error message in a wizard or dialog. This document explains each state and the action to take. 

If a request fails during validation, your staged MCP Hub configuration remains unchanged. You can correct the cause and retry. If a deploy or push fails partway through, some entities may already be applied. Review applied items, correct failed items, and retry or reconcile to align the gateway. 

## Gateway Status and Connectivity 

## A gateway shows Offline on the dashboard 

Cause 

MCP Hub cannot reach the gateway. On the dashboard, the gateway card shows an offline health indicator and the message " Offline. Tunnel down or pod not running, configuration is read-only. " . Opening the gateway displays the banner " This gateway is offline. " with " Configuration management is read-only until the gateway pod is reachable. " . This occurs if the gateway pod is not running or if the connection between the Control Plane and the Data Plane is down. 

Resolution 

Procedure 
- Confirm that the Data Plane is online. A degraded or offline data plane cannot host a running gateway. 
- On the gateway card, open the ... (More actions) menu. Click Test connection . A reachable gateway reports Connected . An unreachable gateway reports Not reachable . 
- If MCP Hub deployed the gateway and it stays offline, click Redeploy MCP Gateway on the Overview banner or Redeploy in the gateway header to re-provision it. 
- If the gateway remains offline, review the Data Plane logs or contact your administrator. While a gateway is offline, its configuration is read-only. You cannot push or change entities until it is reachable. 

## The gateway shows "drift detected" or configuration is missing on the gateway 

Cause 

MCP Hub compares its configuration with the gateway's actual configuration. If the gateway is missing entities that exist in MCP Hub, the Sync indicator changes to drift detected . The Needs Attention panel lists the missing items. For example, it might state "2 MCP Servers exist in Hub but are missing on this gateway — push changes to restore." . This can happen after a gateway storage reset or a redeployment. 

Resolution 

Procedure 
- On the gateway Overview , click Review next to the drift alert. This allows you to preview the differences. 
- Push the changes to restore the missing entities on the gateway. Refer to Registering an MCP Server and pushing it to a gateway for more information. 

## Deploying or Registering a Gateway 

Deploying or registering a gateway fails 

Cause 

The Register Gateway wizard could not deploy the gateway. After you click Register and Deploy, the wizard shows "Could not register the gateway" and a short summary of what went wrong — for example, "The gateway could not be deployed. Check the Data Plane status and try again; if it keeps failing, review the Data Plane logs or contact your administrator." 

Resolution 

Procedure 
- Read the summary in the error banner. This helps you understand why the deployment failed. Examples include a Data Plane problem or an invalid configuration value. 
- Click Back to return to the earlier steps. Correct your inputs, for example, the target Data Plane, the route resource, or the deployment mode. 
- Click Register and Deploy again. Retrying does not create a duplicate gateway. 

A gateway with the same name already exists 

Cause 

A gateway name must be unique within the selected Data Plane. If you enter a name that is already in use, MCP Hub displays "A gateway with this name already exists. Choose a different name." under the Gateway name field. It then returns you to the step where you specify the name. 

Resolution 

Enter a different, unique name. Use lowercase letters, numbers, and hyphens. Then continue. 

The gateway was deployed but does not come Online 

Cause 

For a Hub-deployed gateway, the Verify step can end with " Gateway Deployed." and "Deployed — waiting for the gateway pod to report healthy." . This is a non-failure state. The gateway was installed and the deployment converged. However, its pod is not yet serving. It may still be starting, pulling its image, or crash-looping. 

Resolution 

Procedure 
- Click Finish and Open Gateway . The gateway appears on the dashboard. It reconciles to Online automatically once the pod is healthy. 
- If it stays offline, follow the steps under A gateway shows Offline on the dashboard . Test the connection, redeploy, or review the Data Plane logs. 

## Pushing Configuration to a Gateway 

Pushing an MCP server does not federate its tools 

Cause 

Pushing and tool discovery are separate, asynchronous phases. A push sends MCP servers and other entities to the gateway and returns immediately. The gateway then connects to each upstream MCP server. It discovers its tools, which can take seconds to minutes. Until discovery completes, or if the gateway cannot reach the upstream MCP server, no tools appear. After a push, MCP Hub auto-refreshes. It shows a "Discovering tools…" indicator. Then it shows a Discovered summary listing each server as reachable or not, with the number of tools found. 

Resolution 

Procedure 
- Wait for discovery to finish. Alternatively, trigger Refresh on the gateway to pull the latest discovered tools and connection status. 
- In the push result, check if the MCP server shows as reachable . If it is not reachable, verify the server's URL and credentials. Confirm that the server is reachable from the Data Plane. 
- To see the tools discovered from a server, open the MCP Servers tab and select the server — these server-discovered tools are read-only because the gateway owns them, and they appear after discovery and a refresh. Tools you create in MCP Hub instead live on the Virtual Tools tab. REST tools imported from OpenAPI are owned by MCP Hub and are pushed to the gateway; SOAP tools imported from a WSDL are created directly on the gateway and are then shown back in MCP Hub, so a push does not send them. 

- If the push succeeded but discovery returned nothing, use Pull from Gateway . This reconciles MCP Hub with the gateway's current state. 

A push shows Partial Failure 

Cause 

Some entities pushed successfully while others failed. The result dialog shows a Partial Failure header. The gateway card shows a short Push failed status pill. The gateway's MCP Servers tab displays a push-status banner. For example, "The last push to this gateway failed, so staged changes have not been applied. Review the errors and retry." . Each failed item is listed with the reason that it was rejected. 

Resolution 

Procedure 
- Review the per-entity errors in the result. See which items failed and why. 
- Correct the failed items. Examples include an unresolved Virtual Server reference or an entity that the gateway rejected. 
- Push again. Items that already succeeded are not duplicated. A re-push applies only what still needs to change. 

A push shows Synced with warnings 

Cause 

The push succeeded. However, MCP Hub skipped a stale-cleanup step for safety. The result shows "Synced with warnings" and "Some stale-cleanup was skipped for safety." . This prevents the removal of entities that may belong to another gateway. This happens when MCP Hub's inventory for a type is empty, but the gateway still has entries of that type. 

Resolution 

Procedure 
- Read the warning. It indicates which entity types were skipped and how many gateway entries were preserved. 
- If you intend to remove those entries, open Preview Changes . Confirm the delete with the provided checkbox. Then push again. If you did not intend to remove them, no action is needed. 

## Access Tokens 

A client application gets an authorization error calling the gateway 

Cause 

A client calling a Virtual Server endpoint receives an authorization error, such as an HTTP 401 or 403 response. Common reasons include an expired or revoked token, a token scoped to a Virtual Server that was never pushed to the gateway, or a token scoped to the wrong gateway. 

Resolution 

Procedure 
- On the gateway Tokens tab, confirm the token is not expired or revoked. If it is, issue a new one. Refer to Managing gateway access tokens . 
- Confirm the token is scoped to the correct Virtual Server on the correct gateway. Also confirm that you have pushed the Virtual Server to the gateway. A token cannot be used for a Virtual Server that exists only in MCP Hub. 
- Confirm the client calls the Virtual Server's own MCP endpoint. It must send the token exactly as issued. 

You cannot create a token, or token creation fails 

Cause 

Token creation has specific requirements. A token must target a Virtual Server. It must have an expiry. Its name must be unique. If the Virtual Server you want is not selectable, you have not pushed it to the gateway. If you select a Virtual Server that belongs to a different gateway, MCP Hub reports "The selected Virtual Server does not belong to the selected gateway." . 

Resolution 

Procedure 
- Push the Virtual Server to the gateway first. Then create the token. The token picker lists only Virtual Servers that you have pushed. 
- Set an expiry. Tokens are issued in whole days, with a minimum of one day. 
- Use a token name that is not already in use. You can reuse revoked names after the old token is revoked. 

Orphan tokens are detected on a gateway 

Cause 

A token exists on only one side. It is present on the gateway but not in MCP Hub, or the reverse. The gateway Overview flags this in the Needs Attention panel. For example, "1 orphan token detected on this gateway — adopt or revoke." . 

Resolution 

Open the Tokens tab. Review the reconciled list. Clean up the orphan tokens by revoking the ones you no longer need. Refer to Managing Gateway Access Tokens .
