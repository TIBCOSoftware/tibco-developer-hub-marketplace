# TIBCO MCP Hub (Part 4)

## Monitoring MCP Gateway

After you deploy an MCP Gateway to a Data Plane and push MCP servers to it, the gateway records runtime activity. This activity includes every request that it handles, the duration of each request, and every policy decision its plugins make. 

MCP Hub displays this runtime information on a per-gateway dashboard. The dashboard has three views. Monitoring shows traffic volume, success rate, and latency. It also shows your busiest tools and plugins. Traces lets you inspect individual requests. You can see, step by step, how the gateway processed each request. Security shows which security and privacy plugins protect the gateway and which requests they rejected. All three views are read-only. They help you understand and troubleshoot the gateway. They do not change its configuration. 

The Dashboard reads runtime data that the gateway records. The Control Plane serves this data. Therefore, the Dashboard is available only when MCP Hub runs in TIBCO Control Plane. It is also available only for a gateway that is deployed and online. 

## Opening the Gateway Dashboard 

All three monitoring views are on one dashboard tab on the gateway's detail page. They share a time range and refresh control. 

Procedure 
- In TIBCO Control Plane, open MCP Hub . The dashboard lists your gateways under Your Gateways. 
- Select the gateway that you want to monitor to open its detail page. 
- On the gateway's tab bar, click Dashboard . The Dashboard opens on the Monitoring view by default. 
- Use the segmented control at the top of the dashboard to switch between the three views: Monitoring, Traces, and Security. 
- (Optional) Set the observation window for all three views. Use the Time range list at the upper-right. The choices are Last hour, Last 6 hours, Last 24 hours (the default), and Last 7 days. The Traces view additionally offers Last 30 days. 
- (Optional) Click Refresh to reload the current view's data. 

Result 

The selected view displays. It is scoped to the chosen time range. The time range remains as you switch between views. For example, you can set Last 7 days on Monitoring and see the same window when you open Traces or Security. 

## Viewing Traffic and Performance Metrics 

The Monitoring view answers "how is this gateway performing right now?". It shows request volume, success rate, latency, and which tools and plugins are busiest. 

Procedure 
- On the gateway Dashboard, click Monitoring . 

- Review the Execution Summary cards at the top of the view for the selected window: 

Card What It Shows 

Requests Total requests the gateway handled in the window, with a trend versus the previous window. 

Success rate Percentage of successful requests, with the number of errors. 

Avg latency Mean response time. 

Latency (p95 / p99) 95th and 99th percentile response time across the window, with a "peak" figure for the busiest single interval. 

- Review the Traffic chart to see requests and errors over time across the window. 
- Review the Top Tools table to see the busiest tools. Each tool shows its Executions, Avg, p95, and p99 latency. When your tools are organized into Virtual Servers, the table is titled Top Tools by Virtual Server. It groups tools under each server. Click a group to expand or collapse it. Tools that do not belong to a Virtual Server appear under Unassigned. 
- Review the Per-Plugin Activity table to see each plugin's Invocations, its Decision mix (how many requests it passed, transformed, or blocked), its Block rate, and its p95 latency. 
- To inspect individual requests, open the Traces sub-tab. 

Result 

You can quickly see how much traffic the gateway handles. You can also see its success rate, its response speed, and which tools and plugins account for the load. 

Note: The success rate is measured at the HTTP transport level. A request that returns HTTP 200 counts as a success even if the tool's own result represents an error. This figure reflects transport success rather than tool-result correctness. The p95/p99 latency figure is an upper-bound estimate over the window. A tilde (~) marks this figure when it is aggregated from more than one interval. 

## Inspecting Request Traces 

The Traces view is a per-request record of everything the gateway handled. Use it to investigate a specific request. You can see what it called, how long each stage took, and why it succeeded or was rejected. 

Procedure 
- On the gateway Dashboard, click Traces . The view opens as a list of requests (newest first) on the left. The details of the selected request are on the right. 
- (Optional) Narrow the list using the filter bar: 

- Type in the search box to search by trace name. Alternatively, paste a full trace ID to open that exact request. 
- Use the method list (Any method, GET, POST, PUT, PATCH, DELETE) to filter by HTTP method. 
- Enter a user@email value to filter by the user who made the request. 
- Click a result chip—All, Success, Error, or Blocked—to refine the loaded requests by outcome. 

- Click a request in the list to select it. If the window contains more requests than the current page, click Load older at the bottom of the list to fetch more history. 
- In the detail panel on the right, review the request: 

- The summary strip shows Latency, HTTP status, Method, and When. 
- The Request section lists the method, URL, HTTP status, result, duration, user, and start and end times. 
- The Status message and Attributes sections show any message and metadata the gateway recorded for the request. 
- The Pipeline section shows the request's execution as a step-by-step tree of stages. For example, it shows the tool invocation and each plugin that ran. Each stage has its own status and duration. If the gateway did not record per-step timing for the request, this section explains that instead. 
- If a citation-validation plugin checked any URLs during the request, a Citations section lists each URL with a Pass or Fail result and its HTTP status. 

Result 

You can trace an individual request end to end. You can see exactly which stages ran and how long each took. You can also confirm whether it succeeded or a plugin blocked it. 

Note: The count shown at the top of the Traces view is the number of requests loaded so far in the window. A trailing + means more requests can load. This count is not the same as the total requests figure on the Monitoring view. The Success, Error, and Blocked chips refine the requests currently loaded. To search the whole history, narrow the search with the name, user, or method filters. Then use Load older. 

## Reviewing the Security Posture 

The Security view shows which security and privacy plugins protect the gateway. It also shows how broadly they are applied and which requests they rejected. 

Procedure 
- On the gateway Dashboard, click Security . 

- Review the Posture cards for the selected window: 

Card What It Shows 

Security plugins Number of security and privacy plugins configured on this gateway, and how many are available in the catalog. 

Protected virtual servers Number of Virtual Servers covered by at least one security plugin. 

Policy blocks Number of requests rejected by a plugin, counted over the most-recent requests examined. 

Total requests Total requests the gateway is handled in the window. 

- Review the Security & privacy plugins table to see each configured plugin and how it is applied: 

Column What It Shows 

Plugin The plugin name. 

Category Its category (for example, Security or Privacy). 

Mode The configured enforcement mode(s). 

Hooks The number of request-processing hooks it runs on. 

Virtual servers The number of Virtual Servers (and any tools) it is bound to. 

Activity Its runtime activity in the window—invocation count and how many calls it passed, transformed, or blocked. 

- Review the Policy blocks table for requests a plugin rejected. Each row shows the Request (trace ID), the Tool, the blocking Plugin, its Category, the Reason (violation code), and When it occurred. Use Search blocks to filter the list. Click a row to open that request in the Traces view. Alternatively, click View all in Traces to see all of them. 

Result 

You can confirm which guardrails protect the gateway. You can also see how widely they are applied and review the requests they have rejected. 

Note: The block count and rate are measured over the most-recent requests examined, not the full-window Total requests.


## Managing MCP Server, tools, and registry

Subtopics


## Registering an MCP Server and Pushing to a Gateway

After you deploy an MCP Gateway to a Data Plane, you register your MCP servers on that gateway. This allows their capabilities to be federated, governed, and called by client applications through the gateway's single endpoint. 

Registering and activating a server is a two-phase flow. First, you register the server. This saves its configuration in MCP Hub and stages it for the gateway. Then you push the staged configuration to the gateway. When you push, the gateway connects to the upstream server. It discovers the server's tools, prompts, and resources. MCP Hub pulls this data. These items appear in the console. Client applications can then call them through the gateway. Before you push, you can preview exactly what will change. Afterward, MCP Hub shows whether the gateway could reach the server and how many tools it discovered. 

Before you begin 

- Ensure that you have an MCP Gateway that is Online deployed. You register MCP servers on a gateway. The gateway must exist and be reachable. To create one, follow the steps in Deploying an MCP Gateway to a Data Plane . 
- Prepare the upstream MCP server connection details: 

- The server's URL (endpoint). The Data Plane network must be able to reach it. 
- The server's transport type: Streamable HTTP or Server-Sent Events. 
- Any required server authentication, for example, a bearer token, basic credentials, custom headers, or an OAuth configuration. 

- Ensure you have the Capability Manager permission. This is the same permission required to deploy the gateway. Without this permission, the Add MCP Server , Push Changes to Gateway , and Re-sync actions are hidden or disabled. 

## Registering an MCP Server 

Register the upstream server from the gateway's MCP Servers tab. Registering saves the server in MCP Hub. It marks the gateway as having staged changes. The server is not live on the gateway until you push it. 

Procedure 
- In TIBCO Control Plane, open MCP Hub . The dashboard lists your gateways under Your Gateways . 

- Open the gateway where you want to add the server. Then open its MCP Servers tab. 

- Click Add MCP Server . The Add MCP Server panel opens on its Standard tab. 

- Enter the server details: 

- In the Name field, enter a name that is unique within the Data Plane . Use letters, numbers, dot, underscore, or hyphen. Do not use spaces or slashes. 
- In the URL field, enter the upstream MCP server endpoint (for example, https://example.com/mcp ). The Data Plane network must be able to reach this URL . 
- (Optional) In the Description field, describe what the server exposes. 
- In the Transport field, select Streamable HTTP (the default) or Server-Sent Events . 
- In the Auth type field, select how MCP Hub authenticates to the upstream server. Options include None, Basic, Bearer token, Custom headers, OAuth — Client Credentials, or OAuth — Authorization Code. Additional fields appear based on your choice, for example, Bearer token or Credentials. You must complete these fields. Secrets you enter are stored encrypted. The system never returns them in responses. In Control Plane deployments, an additional Control Plane Authentication option is available. It configures the OAuth connection automatically using the Control Plane's identity provider. You do not enter credentials. An Authorize link appears after you save for you to complete sign-in. 
- (Optional) Add one or more Custom headers . Use the Enabled toggle to control whether the server is active and discoverable. 

- Click Create . 

Result 
The server appears in the MCP Servers list with the status Pending push . A banner notes that you have configuration changes staged for this gateway. At this point, the server is saved only in MCP Hub . It is not yet live on the gateway. Its tools have not been discovered. Continue to Pushing the server to the gateway . 

Note: 
You can click Discover MCP servers to register servers already running on the Data Plane . Alternatively, click Browse Registry to install a server from the built-in catalog. Advanced users can switch the Add MCP Server panel to its Advanced (JSON) tab. This allows editing the full server configuration as JSON . 

## Pushing the Server to the Gateway 

Pushing applies your staged configuration to the gateway. It triggers tool discovery. Push is a gateway-level action. A single push sends all of the gateway's staged changes. This includes servers, virtual tools, virtual servers, prompts, and resources. 

Procedure 
- On the gateway's detail page, in the header, click Push Changes to Gateway . A badge on the button shows the number of staged changes. You can also click Review changes in the staged-changes banner. 
- In the Push to Gateway > Preview diff dialog, review the changes. The system groups changes by type. Types include MCP Servers, Virtual Tools, Virtual Servers, Plugin Bindings, Prompts, and Resources. Changes are summarized as To create, To update, Stale on Gateway, and Unchanged. Stale on Gateway refers to entities on the gateway that are no longer in MCP Hub. These entities are removed. 
- (Optional) Select Force reconcile . This re-pushes every entity. It includes those MCP Hub currently considers unchanged. This is useful to correct a server edited directly on the gateway. 
- Click Push to Gateway . 

Result 
MCP Hub applies the changes. The gateway connects to the upstream server and begins discovering its tools. MCP Hub shows Discovering tools… while it pulls the results. 

- On a clean push, the dialog closes. A Synced confirmation appears. The server's status changes to Pushed . Its discovered tools appear in MCP Hub . 
- If some entities could not be applied, the dialog shows Partial Failure . It provides per-entity details. You can fix the failed items and push again. Push is idempotent. Items already on the gateway are not duplicated. 
- If MCP Hub suppressed a cleanup step for safety, the dialog shows Synced with warnings . Review the warning before continuing. 

Note: 
If a push fails, the header button changes to Retry Push . The MCP Servers tab shows a banner with a Review errors action. Every server card also shows its push state: Pushed , Pending push , or Sync error . This allows you to see at a glance which entities are live on the gateway. 

## Managing Prompts and Resources Exposed Through the Gateway 

In addition to tools, a gateway can expose prompts and resources. Prompts are reusable message templates that a client selects. Resources are content a client reads, addressed by a URI. MCP Hub discovers the prompts and resources that upstream servers advertise. You can also author your own in MCP Hub. Then you push them to the gateway.
