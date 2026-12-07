# TIBCO MCP Hub (Part 12)

## Managing Gateway Access Tokens

An access token is the credential a client application, such as an agent, presents to an MCP Gateway. It calls the tools of a Virtual Server through the gateway's governed endpoint. 

An access token is a static bearer token that the MCP Gateway generates and signs. MCP Hub does not store the token itself. It does not store the secret or a hash of it. It retains only the token's metadata, which includes the name, scope, expiry, and owner. MCP Hub shows you the secret once at creation. Each token is scoped to a single Virtual Server. You can further restrict a token by MCP permission and by client IP address. Every token must expire. 

You issue, view, and revoke tokens from a gateway's Tokens tab. Alternatively, use the consolidated Tokens page, which lists tokens across all your gateways. From either location, you can reconcile MCP Hub's records against the gateway to find orphan tokens. Orphan tokens are records that exist on only one side. 

Before you begin 

- Ensure that you have a deployed MCP Gateway that is Online . You issue tokens through the gateway. 
- Ensure that the gateway has at least one Virtual Server that has been pushed to the gateway . A token is always scoped to one Virtual Server. Only pushed Virtual Servers can receive a token. Unpushed Virtual Servers are hidden from the selector. 
- Ensure that you have the Application Manager permission. 

## Issuing an Access Token 

Use the Issue Token action to generate a new bearer credential for a Virtual Server. 

Procedure 
- In TIBCO Control Plane, open MCP Hub . Open the gateway for which you want to issue a token. Select the Tokens tab. 

- Click Issue Token . The Issue New Token panel opens. 

- In Name , enter a label to identify this token. For example, use this in audit logs. Use lowercase letters and hyphens. 

- In Virtual Server , select the Virtual Server this token may call. The scope is locked when you issue the token. To grant access to another Virtual Server, issue a separate token. 

Note: 
Only Virtual Servers that have been pushed to the gateway appear in the list. If the one you want is missing, open the Virtual Servers tab. Push it to the gateway, then return here. On a gateway's Tokens tab, only that gateway's Virtual Servers are offered. 

- (Optional) In IP Restrictions , enter a comma-separated list of allowed CIDR ranges. For example, [REDACTED], [REDACTED] . Calls from any other IP address are rejected at the gateway. Leave the field blank to allow any IP address. 

- (Optional) In Permissions , select what the token may do. Every token is scoped to a Virtual Server. MCP Hub automatically grants servers.use . This allows the token to reach that Virtual Server's endpoint. This occurs whether or not you select a tools permission. 

Permission What it Grants 

Read / List tools ( tools.read ) Discover and list the Virtual Server's tools. 

Execute / Call tools ( tools.execute ) Invoke (run) the Virtual Server's tools. 

servers.use (added automatically) Reach the Virtual Server's MCP endpoint. 

Note: 
A token issued here always includes servers.use . It can authenticate and reach the endpoint. Without a tools permission ( tools.read or tools.execute ), it cannot list or call tools. 

- Under Expiration , enter a Duration and select a Unit . Units include Days , Weeks , or Months . Expiration is required; the platform requires every token to expire. 

Note: 
Token expiry is counted in whole days. The minimum is one day. The smallest unit you can select is Days . Weeks and Months are whole-day multiples. 

- Click Create Token . 

Result 
The Token Created dialog opens and displays the new bearer token once. Copy the token now and store it in a secure location, such as your CI secret manager. MCP Hub keeps only metadata and cannot show the secret again. If you lose the token, revoke it and issue a new one. 

The dialog includes the following: 

- Bearer token — the one-time secret, with buttons to show or hide and to copy it. 
- Summary — the token's Name , Virtual Server , Mechanism ( Static bearer token ), Expires date, Permissions , and IP restrictions . 
- Example usage — a ready-to-run snippet showing exactly how a client calls the scoped Virtual Server with this token. 

Click Done to close the dialog. The new token appears in the token list. 

## Using a Token to Call an MCP Gateway 

A client authenticates to the gateway by sending the token as an HTTP bearer credential on each call to the Virtual Server's MCP endpoint. 

Procedure 
- In the Token Created dialog, or the token's detail panel, note the endpoint shown in the Example usage snippet. It has the form https://<your-gateway-host>/servers/<virtual-server-id>/mcp . 

- Configure your client to send the token in the Authorization header as a bearer credential. For example: 
# Set as an environment variable
export MCP_TOKEN=<your-token>

# Call the Virtual Server
curl -H "Authorization: Bearer $MCP_TOKEN" \
https://<your-gateway-host>/servers/<virtual-server-id>/mcp 
- Ensure that the call originates from an allowed IP address if you set IP Restrictions . Ensure that the token has the permissions the call requires. For example, Execute / Call tools to invoke a tool. 

Result 
The gateway validates the token. It enforces its scope, permissions, and any IP restrictions. It routes the request to the Virtual Server. Calls made with an expired, revoked, out-of-scope, or IP-blocked token are rejected at the gateway. 

## Viewing and Reconciling Tokens 

Use the Tokens tab per gateway, or the Tokens page across gateways, to review tokens. Inspect a token's scope and usage. Reconcile MCP Hub's records with the gateway. 

Procedure 
- Open the Tokens tab of a gateway, or the consolidated Tokens page. The list shows each token's name, Virtual Server scope, owner, and status. Use Search tokens… to filter by name or owner. 

- Select a token to open its detail panel. The Scope section shows the Virtual Server , Permissions , IP Restrictions , Gateway , Created date, Last used time, and Expires date. The Usage section shows live activity for the token over the last 30 days. This includes Requests , Successful , Blocked , Success rate , Avg latency , and Top endpoints . 

- Click Reconcile with Gateway to cross-check MCP Hub's records against the tokens the gateway actually holds. Each token is then labeled with a status: 

Status Meaning 

Healthy Present in both MCP Hub and the gateway. 

Orphan in Gateway Present on the gateway but with no active record in MCP Hub. The name is reserved on the gateway and you cannot reuse it until you clean the orphan. 

Orphan in Hub Recorded in MCP Hub but missing from the gateway. The token is no longer valid. 

Tokens due to expire within 14 days are also flagged as Expiring soon . 

Result 
The list reflects the reconciled state. If the system finds any orphan tokens, a banner offers a Clean Orphans action. Filter the list with the All , Active , Expiring , Expired , and Orphan chips to focus on a subset. 

Note: 
A token's Last used time and its liveness indicators reflect the most recent reconcile, not real time. Reconcile again to refresh them. The per-token Usage section is fetched live from the gateway each time you open the token. 

## Revoking or Removing a Token 

Revoke a token to invalidate it immediately. Remove a stale MCP Hub record for a token the gateway no longer has. Or, bulk-clean orphan tokens. 

Procedure 
- To revoke an active token, select it and click Revoke . Confirm in the Revoke Token dialog. You cannot undo revoking a token. 

- To clear a stale MCP Hub record for a token that is missing from the gateway, with a status of Orphan in Hub , select it and click Force Remove . Confirm in the Force Remove dialog. 

- To clean up all orphan tokens at once, click Clean Orphans in the orphan banner. Confirm in the Clean Orphan Tokens dialog. On a gateway's Tokens tab, this cleans only that gateway's orphans. On the consolidated Tokens page, it cleans across all your gateways. 

Note: 
If MCP Hub cannot confirm that it owns the tokens a gateway reports, for example, when several gateways share an external database, it preserves those tokens. It warns you instead of deleting them. You can then choose Force Clean to remove them. Only do so once you are certain they are not in use. 

Result 
A revoked token can no longer authenticate to the gateway. MCP Hub marks it revoked and removes it from the gateway. Its name becomes available for reuse. Cleaned orphan tokens are removed from the gateway, from MCP Hub, or from both. The list refreshes to reflect the result. 

## Optional Verification and Next Steps 

Procedure 
- Confirm that a newly issued token appears in the token list with the expected Virtual Server scope and expiry. 
- Make a test call from your client using the token. See Using a Token to Call an MCP Gateway . Confirm that the tools respond. 
- Before a token lapses, watch for the Expiring soon flag. Rotate the token by issuing a new one and updating your client to avoid disruption. 
- Periodically click Reconcile with Gateway and clean up any orphan tokens.
