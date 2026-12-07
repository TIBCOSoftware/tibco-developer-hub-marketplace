# TIBCO MCP Hub (Part 8)

## Setting Up Plugins and Governance Policies

In MCP Hub, you govern the actions of an MCP client through a Virtual Server by attaching plugins to its request pipeline. A plugin is a policy control, such as input validation, PII masking, rate limiting, permission checks, or audit logging. It runs at a specific stage of a request, for example, before or after a tool call. The plugins attached to a Virtual Server, along with their settings, constitute that Virtual Server's governance policy. 

By setting up governance, you determine which controls run for the tools, prompts, and resources a Virtual Server exposes. You also define how each control behaves, whether it blocks a request, transforms the payload, or only records an audit trail. You can apply a ready-made starter policy, add and tune individual plugins, and override the policy for a single tool. Plugins you add are held as a draft in MCP Hub until you push them to the gateway. This allows you to compose and review a complete policy before it takes effect at runtime. 

Before you begin 

- Ensure that you have a deployed MCP Gateway that is Online . 
- Ensure that the gateway has at least one Virtual Server . Governance applies per Virtual Server, not to the gateway as a whole. 
- Ensure that you have the necessary permissions for governance work. Attaching and configuring plugins or a governance policy on a Virtual Server requires the Capability Manager permission. This is the same permission used to create and edit Virtual Servers. Creating or editing a shared governance-profile template that is reused across Virtual Servers requires the Application Manager permission. 

Note: 
Adding, editing, or removing a plugin changes only the draft policy held in MCP Hub. The policy takes effect on the gateway only after you push it. See Pushing Your Governance Policy to the Gateway . 

Note: 
Governance for prompts and resources is enforced at runtime only on gateways that support prompt and resource dispatch. If not supported, the pipeline shows Representable, not yet enforced for those flows. This means your policy is saved and pushed but does not yet block requests. Governance for tool calls applies on any deployed gateway. 

## Opening the Governance Canvas for a Virtual Server 

You set up governance from a Virtual Server's pipeline view, also known as the governance canvas. 

Procedure 
- In TIBCO Control Plane, open MCP Hub and select your gateway from the dashboard to open its detail page. 

- Open the Virtual Servers tab. Each Virtual Server is listed with chips showing the number of tools, prompts, resources, and plugins it has. A server with no plugins shows 0 plugins · not yet protected . 

- On the Virtual Server you want to govern, click Configure . Alternatively, open the row's actions menu (the ellipsis) and select Set up governance . 

Result 
The governance canvas for that Virtual Server opens, displaying the request pipeline as a data-flow diagram. At the top, the Govern switch allows you to choose which request flow you are governing: Tool calls , Prompt fetches , or Resource fetches . The diagram updates to show the stages for the selected flow. Use Add Plugin to begin building the policy. 

## Applying a Starter Governance Policy 

When a Virtual Server has no plugins, MCP Hub offers curated starter policies. These allow you to establish a baseline in a single step. 

Procedure 
- Open the governance canvas for a Virtual Server that has no plugins (see Opening the Governance Canvas for a Virtual Server ). With the Govern switch on Tool calls , the canvas displays the Your gateway is up — now add governance card. 

- Choose a starter policy. Each one adds the plugins listed here: 

Starter policy Plugins it adds Use it for 

Secure baseline JWT Claims, Rate Limiter, Schema Guard, PII Sanitizer, Telemetry Exporter Most production endpoints. 

Observability only JWT Claims, Telemetry Exporter, Span Attributes, Webhook Notify Watching traffic before you start enforcing. 

Strict compliance Unified PDP, Rate Limiter, Secrets Detection, PII Sanitizer, Content Moderation, Output Length Guard Regulated industries and sensitive data. 

To build a policy yourself instead, click I'll build my own. 

- Click Apply preset on your chosen policy. MCP Hub adds each available plugin from that policy to the pipeline as a draft. 

- Review the execution mode of each plugin the preset added, and change any that does not match your intent. A preset attaches each plugin in its own default mode, and for some plugins that default is Block. In particular, Observability only attaches JWT Claims in Block mode. To stop that plugin rejecting a request on a policy violation, set it to Audit — see Execution modes. 

Setting the mode to Audit governs what the plugin does when it reaches a verdict. It does not cover what happens if the plugin itself errors: that is Error handling, which is independent of the mode and defaults to fail, halting the request. A plugin can therefore still stop traffic in Audit mode if it errors at run time. See Error handling before you rely on a policy being purely observational. 

Result 
The selected plugins appear on the pipeline. A confirmation reports how many plugins were added and reminds you to Push to gateway to activate . You can then fine-tune each plugin as described in the next section. 

Note: 
A starter policy adds only the plugins its controls map to on this gateway. If a control has no matching plugin available, MCP Hub skips it and tells you which ones, so you can attach an equivalent from the catalog instead. 

## Adding and Configuring a Plugin 

Add individual plugins from the built-in Plugin Catalog and fine-tune their behavior. 

Procedure 
- On the governance canvas, click Add Plugin to open the Plugin Catalog . To add a plugin at a specific stage, click that stage's Add plugin … button in the pipeline instead. The catalog opens, filtered to plugins that support that stage. 

- Find a plugin. Search by name, tag, or description, or filter by category: Security, Data Transform, Privacy & Compliance, Validation, Reliability, Observability, Auth & Request, or Encoding & Format. 

- Click Add on the plugin. MCP Hub attaches it to the Virtual Server as a draft with an empty configuration and opens the plugin editor. 

- In the plugin editor, set how the plugin runs: 

- Applies to : Keep VS default to run the plugin for every tool (or every prompt or resource) the server exposes. Alternatively, create a per-tool override. See Overriding Governance for a Specific Tool . 

- Execution mode : Choose how the plugin behaves. For more information, see Execution modes . 

- Priority : A value from 1 to 1000 that sets the order plugins run in within an execution mode. A lower number runs first, priority 1 runs before priority 100. 

- Plugin config : Complete the plugin's settings. Use the Form view for a guided form or the JSON view to edit the raw configuration, then click Apply config . Some plugins have no settings to configure. 

- Error handling : Choose what happens if the plugin itself errors at run time. See Error handling . 

- Click Done . To turn a plugin off without removing it, click Disable . To remove it from the policy, click Remove . 

Result 
The plugin appears on the pipeline at its stage, displaying its execution mode and scope. Repeat these steps to build the complete policy, then push it to the gateway to activate it. 

## Execution modes 

A plugin's execution mode is a combination of whether the plugin can block the request and whether it can modify the payload. 

Mode Blocks the request Modifies the payload How it runs 

Block Yes Yes Serial, chained. Use for policy enforcement. 

Transform No Yes Serial, chained. Use to reshape a payload, for example to redact PII. 

Audit No No Serial. Violations are logged and modifications are discarded. Use for observation only. 

Parallel Yes No Runs in parallel with the otherParallelplugins and stops at the first block. Modifications are discarded. Use for independent policy gates. 

Async No No Background side effect, run after every other mode. Use for telemetry. 

Off — — The plugin is not loaded for this scope. 

Modes always run in this order, whatever the priority of the individual plugins: Block, Transform, Audit, Parallel, Async. 

## Error handling 

Error handling controls what happens if the plugin itself errors at run time. It is independent of the execution mode. 

Option Behavior 

fail The request is halted and the error is returned. This is the default, and the only option that fails closed. 

ignore The error is logged and the request continues, without this plugin's check. 

disable The error is logged, the plugin is disabled automatically, and the request continues. 

Caution: For ignore and disable options, if the plugin errors, the request proceeds as though the plugin had passed it. On a plugin that enforces a security or privacy control — for example, PII masking or a permission check — keep fail so that a plugin outage cannot silently let traffic through. 

## Overriding Governance for a Specific Tool 

By default, a plugin on a Virtual Server runs for every tool it exposes. You can override the policy for a single tool, for example, to apply a stricter control to a sensitive tool. 

Procedure 
- On the governance canvas, keep the Govern switch on Tool calls . In the Scope bar, keep All tools (defaults) selected to edit the server-wide policy. Alternatively, select a specific tool to edit its overrides. Use Browse all to find a tool; tools are marked as having overrides or as inheriting the defaults. 

- Add or edit a plugin for the selected tool as described in Adding and Configuring a Plugin . You can also open a server-wide (VS default) plugin in the editor and click Create a tool-level override to base a tool override on it. 

Note: 
Per-tool overrides apply only to tool calls . Governance for prompts and resources is server-wide; it applies to every prompt or resource the Virtual Server exposes and cannot target an individual one. 

Result 
The tool override appears on the pipeline, marked as a tool-scoped control. The Virtual Server row displays an overrides count. The override runs only when that specific tool is invoked. 

## Custom plugins 

Authoring a custom plugin from within MCP Hub is not available in this release. The governance policy you build on a Virtual Server is composed from the plugins that the gateway's Plugin Catalog offers. 

If no built-in plugin covers a control you need, add that plugin to the gateway's own plugin configuration. It then appears in the Plugin Catalog, and you attach and configure it like any other plugin. 

## Pushing Your Governance Policy to the Gateway 

Plugins and policy changes are held as a draft in MCP Hub until you push them. Push to apply the policy on the gateway so it takes effect for MCP clients. 

Procedure 
- On the gateway detail page, click Push Changes to Gateway . If a previous push failed, the button reads Retry Push . 

- Review the preview of pending changes, then click Push to Gateway . 

Result 
MCP Hub applies the policy to the gateway and reports the outcome. The Virtual Server's plugin count updates, and its governance controls now run for requests that reach the Virtual Server's endpoint. 

## (Optional) Verifying and Next Steps 

Procedure 
- On the Virtual Servers tab, confirm that the Virtual Server shows the expected plugin count and is no longer marked not yet protected . 
- For prompt and resource flows, check the enforcement banner on the canvas. Actively enforcing confirms the policy runs at runtime, while Representable, not yet enforced indicates that the gateway does not yet support prompt and resource governance. 
- Review governance and security-relevant traffic for the gateway. 
- Manage the access tokens that MCP clients use to call the governed endpoints.
