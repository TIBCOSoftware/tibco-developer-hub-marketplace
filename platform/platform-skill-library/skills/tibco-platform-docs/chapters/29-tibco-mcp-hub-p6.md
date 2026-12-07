# TIBCO MCP Hub (Part 6)

## Composing Virtual Servers

A Virtual Server is a curated Model Context Protocol (MCP) endpoint. Instead of exposing every tool a gateway has federated, you compose a chosen subset of the gateway's tools, and optionally its prompts and resources, into a single endpoint that client applications connect to. A single MCP Gateway can host multiple Virtual Servers, each designed for a different audience or use case. 

Use a Virtual Server to expose only what a specific client requires. For example, a read-only support endpoint can surface a few tools from several upstream servers, organized by purpose rather than by source. Each Virtual Server has its own endpoint URL, authentication method (open, gateway-issued token, or external identity provider), and its own plugin and governance pipeline. Client applications connect to the Virtual Server's endpoint, not directly to the raw gateway, and present a token if authentication is required. 

Composing a Virtual Server stages it in MCP Hub. As with other gateway configurations, your changes become effective on the gateway only after you push them. A Virtual Server is also marked as Draft or Live to indicate its intended active state. 

Before you begin 

- You have a deployed MCP Gateway and it is online. 
- The gateway has tools available for composition. You select from the tools, prompts, and resources that have been federated to the gateway, so register and push at least one MCP server first. You can also compose Virtual Tools you have built and tools created from OpenAPI or WSDL specifications. If nothing has been federated yet, the picker will be empty. 
- You have the Capability Manager permission. 
- If you plan to protect the server with your own identity provider, have its Issuer URL (a valid https:// URL that supports dynamic client registration) and the Scopes to request ready. 

## Composing a Virtual Server 

Use the Add Virtual Server wizard on the gateway's Virtual Servers tab to name the endpoint, set its access, and select the items it exposes. 

Procedure 
- In TIBCO Control Plane, open MCP Hub , navigate to your gateway, and then open its Virtual Servers tab. 
- Click Add Virtual Server . 
- On the Basics step, define the server and its access: 

- In Name , enter a name for the server. MCP Hub suggests an endpoint path as you type. However, the gateway assigns the server's actual MCP endpoint, an ID-based path such as /servers/<id>/mcp , which becomes available only after you push the Virtual Server to the gateway. Copy the exact endpoint URL from the server's row (or the token dialog) rather than constructing it from the name. 
- (Optional) In Description , describe the server's purpose. 
- Under Access , choose Require authentication (recommended: clients must present a valid token) or Open access (marked RISKY : anyone with the endpoint URL can call any exposed tool; use for internal sandboxes only). 
- If you chose Require authentication , select an Authentication method : 

- Token : Clients present a bearer token that the gateway issues and validates. No external identity provider is involved. 
- OAuth 2.0 : Clients authenticate against your own identity provider. Enter the Issuer URL and the Scopes to request. 

- Click Next: Compose . 

- On the Compose endpoint step, choose what the server exposes. Use the Tools , Prompts , and Resources tabs to select items across all sources: 

- On the Tools tab, tools are grouped by their source server and tagged MCP or Virtual . Search by name, expand a group, and select individual tools, or use Select all for an entire group. Use Selected only to review your current choices. 
- (Optional) On the Prompts and Resources tabs, select any prompts and resources to expose alongside the tools. 
- Select at least one item. A Virtual Server can expose any combination of tools, prompts, and resources. A prompt-only or resource-only server is valid. 
- Click Create Virtual Server . 

Result 
The new Virtual Server appears in the list with a JUST CREATED marker and a Draft status. A confirmation message notes that you must push to the gateway to apply it. Its row displays the endpoint URL (once available) with a copy button, along with chips summarizing the number of tools, prompts, resources, and plugins, and the authentication method. 

Until you push the changes, the row shows Not synced — push to gateway to activate . Push the gateway's staged changes to make the endpoint live and callable. 

Note: A new Virtual Server has no plugins yet; its plugins chip will read 0 plugins · not yet protected . Attach governance before relying on the endpoint. See "Setting up plugins and governance policies." 

## Editing a Virtual Server 

You can change a server's name, description, exposed items, or authentication posture at any time. The endpoint path is not editable. 

Procedure 
- On the Virtual Servers tab, locate the server, open its actions ( ⋮ ) menu, and click Edit server / tools . The edit panel opens. 
- Update the server. The endpoint path is displayed as read-only ( Endpoint path is immutable ); all other fields are editable: 

- Change the Name or Description . 
- Re-select exposed Tools , Prompts , and Resources . As you change the selection, a banner indicates how many items will be added or removed after saving. 
- Toggle Require authentication and, when enabled, switch between the Token and OAuth 2.0 methods. 

- Click Save changes . 

Result 
MCP Hub saves the changes and confirms that you must push to the gateway to apply them. The row's chips update to reflect the new counts. As with creating a server, the changes take effect on the gateway only after you push them. 

## Activating, Deactivating, or Deleting a Virtual Server 

A Virtual Server is either Draft (not yet intended to serve traffic) or Live . You can change this state or remove the server from its row. 

Procedure 
- On the Virtual Servers tab, open the server's actions ( ⋮ ) menu. 
- Do one of the following: 

- To publish a draft, click Set live . To take a server out of service, click Set to draft . 
- To attach or adjust the server's plugin pipeline, click Set up governance (or click Configure on the row). 
- To remove the server, click Delete server and confirm. Deletion cannot be undone. 

Result 
The server's status badge updates, or the server is removed from the list. Each of these actions is a staged change; push the gateway's staged changes to apply it. 

Note: A Live server that has not been pushed, or whose last push failed, shows NEEDS ATTENTION with a red status dot and a sync message instead of a usable endpoint. Push the gateway (or, for a failed push, review the reported error) to bring it back online. 

## Optional Verification and Next Steps 

Procedure 
- Push the gateway's staged changes and confirm that the server's status dot turns green and its endpoint URL appears on the row. 
- Copy the endpoint URL from the row. This is the full, callable Virtual Server URL (the gateway address plus the Virtual Server's own /servers/<id>/mcp path). Point a client application at it. The Gateway URL shown above the list is only the gateway's base address and is not a callable Virtual Server endpoint on its own. 
- If the server requires authentication, provide the client with a token. Access tokens are managed on the gateway's Tokens tab. See Managing Gateway Access Tokens . 
- Attach the necessary plugins and governance policies to the endpoint. 

Note: Use the All , Live , and Draft filters and the search box at the top of the tab to find a server in a long list. The stat cards summarize the number of Virtual Servers, tools, prompts, resources, and plugin assignments exposed across them.


## Composing Virtual Tools

A Virtual Tool is a tool that you define directly within MCP Hub, as opposed to one federated from an upstream MCP server. By wrapping a single REST endpoint as a tool, you can expose an existing API through an MCP Gateway without deploying a dedicated MCP server for it. 

A Virtual tool differs from both a federated tool and a Virtual Server . 

- A federated tool originates from an MCP server that you register and push to a gateway. The gateway discovers and makes it callable. 
- A Virtual Tool is authored directly in MCP Hub and managed by the Hub. 
- A Virtual Server is a client-facing endpoint that exposes a curated set of tools (federated tools, Virtual Tools, or both) to a client application. You add a Virtual Tool to a Virtual Server to make it available to clients. 

You compose Virtual Tools on the Virtual Tools tab of a gateway. You can author a tool manually from a REST endpoint or import multiple tools from a specification. This topic covers building and testing a manually authored REST Virtual Tool. 

Before you begin 

- You have a gateway that is online . Virtual Tools are managed per gateway, and test runs execute through the gateway, so the gateway must be reachable. 
- You have the Capability Manager permission. 
- You have the details of the REST endpoint that you want to wrap ready: its URL, HTTP method, any required authentication, and the structure of its request arguments and response (used to define the tool's input and output schemas). 

## Adding a REST Virtual Tool 

Procedure 
- In TIBCO Control Plane, open MCP Hub , then open the gateway to which you want to add the tool. 
- On the gateway's detail page, select the Virtual Tools tab. This tab lists the gateway's Virtual Tools and summarizes them by source ( From OpenAPI , SOAP ops / services , and Hand-authored ). 
- Click Add REST Tool . The Add REST Tool panel opens. 
- Under Basic info , provide the tool's identity: 

- In Name , enter a unique tool name. The name must start with a letter, number, or underscore and contain only letters, numbers, periods, underscores, hyphens, and slashes. 
- (Optional) In Display name , enter a human-readable name for display in the console. 
- (Optional) In Description , describe what the tool does, and in Tags , enter a comma-separated list of tags. 

- Under Authentication , configure how MCP Hub authenticates to the backend API. This authentication is for the backend, not for clients. Credentials are stored encrypted and are never exposed to the client. 

- In Auth Type , select None , Basic , Bearer , API Key , or Custom Auth Headers . 
- If you selected an option other than None , enter the corresponding value, such as credentials, token, API key, or headers. 
- Keep Active selected. An inactive tool does not appear in Virtual Servers. 

- Under Endpoint , define the request: 

- In URL , enter the REST endpoint the tool calls (for example, https://api.example.com/data ). 
- In HTTP Method , select GET , POST , PUT , PATCH , or DELETE . 
- (Optional) In Timeout (ms) , adjust the request timeout (the default is 20000 ). 

- (Optional) Under Behavior , shape the request and response: 

- In JSONPath Filter , enter a JSONPath expression to extract a sub-tree from the response (for example, $.data.items[*] ). Leave it empty to pass the response through unchanged. 
- In Custom Headers (JSON) , edit the request headers sent to the backend. 

- Under Schemas , define the tool's contract as JSON Schema: 

- In Input Schema (JSON) , describe the arguments the tool accepts. This schema is visible to MCP clients and is used to pre-fill test arguments. 
- In Output Schema (JSON) , describe the structure of the response the tool returns. 

- Click Create . The Create button remains disabled until the form is valid. 

Result 
MCP Hub creates the Virtual Tool and adds it to the Virtual Tools list, where it is counted under Hand-authored and can be isolated using the Manual filter. Select the tool to open its detail panel, which shows its configuration, input schema, and MCP protocol name —the name a client uses to address the tool. The tool is now defined in MCP Hub. To make it callable by client applications, push it to the gateway and expose it through a Virtual Server (see "Verifying and next steps"). 

## Testing a Virtual Tool 

Use the Try it sandbox in a tool's detail panel to run the tool and inspect its result. The test runs through the MCP Gateway, as MCP Hub never calls the endpoint directly, so the gateway must be online. 

Procedure 
- On the Virtual Tools tab, select the tool you want to test. Its detail panel opens. 
- Locate the Try it section. The Arguments editor is pre-filled with a template derived from the tool's input schema. 
- In the Arguments editor, enter a valid JSON for the call. 
- Click Execute . The status changes from idle to running , then to done or error when the call completes. 

Result 
The Result pane displays the response the gateway received from the backend API, or an error message if the call failed. 

Note: You can test a tool before pushing it to the gateway. If the gateway is an older version that does not support testing an unpushed tool, MCP Hub prompts you to push the tool to the gateway first or to upgrade the gateway. 

## Optional Verification and Next Steps 

Procedure 
- Push the tool to the gateway so its definition is applied on the gateway. See "Registering an MCP Server and pushing it to a gateway." 
- Expose the tool to clients by adding it to a Virtual Server. See "Composing Virtual Servers." 
- Edit or delete the tool from its detail panel using Edit and Delete . If you delete a tool that a Virtual Server currently exposes, MCP Hub detaches it from that Virtual Server; push the gateway again to apply the change. 
- Govern the tool by binding plugins to it or to the Virtual Server that exposes it. See "Setting up plugins and governance policies."
