# TIBCO Enterprise Smart System Agent (TESSA™) (Part 2)

## Write Operations

## Overview 

In addition to querying your environment, TESSA™ can perform write operations — actions that change the state of your deployment, such as scaling an application, starting or stopping a service, or updating a configuration. 

Write operations are disabled by default. A subscription owner must enable them for the subscription before any user can perform them. Once enabled, each user controls how writes are handled in their individual chat sessions using the write mode setting. 

Note: Write operations are only available when explicitly enabled by a subscription owner. If you do not see write-capable options in your chat, contact your subscription owner. 

## Write Mode 

The write mode is a per-chat setting that controls how TESSA™ handles write operations in a session. It is available in the chat composer menu and can be changed at any time during a session — no restart or new chat is required. 

You can also set the write mode before you send your first message in a new chat. 

There are three modes to choose from: 

Mode Behaviour When to Use 

Read-only 

No write operations are performed in this session. The agent refuses any request that would change state and tells you how to lift the restriction. 

Exploring your environment or troubleshooting, when you want to be certain nothing changes. 

Follow guardrails 

Default. Each tool behaves according to its configured guardrail level. Tools configured to require approval pause and prompt the user before executing; tools set to Always allow execute immediately. See the Approval Flow section below for details on each approval type. 

Normal use. You see an approval prompt for sensitive operations and can review what the agent is about to do before confirming. 

Auto-approve 

Approval prompts are skipped for all Ask-level guardrails (Ask in session, Ask every time, Ask every time + OTP). All allowed writes execute without interruption. 

Bulk or repetitive operations where you have already reviewed the actions and do not want to confirm each one individually. 

## Setting Your Write Mode 

- Open a chat session in TESSA™ . 

- In the chat composer, click the Guardrails . 

- Select Read-only , Follow guardrails , or Auto-approve . 

- The setting takes effect immediately. No restart or new session is needed. 

Note: Your write mode applies only to the current chat. Other open chats and other users are not affected. 

## Approval Flow 

When the write mode is set to Follow guardrails , the approval behaviour for each write tool depends on the guardrail level configured for that tool by the subscription owner. Read operations are never gated by an approval, regardless of write mode. For more information, see section Write Operation Guardrails in Guardrails and Safety . 

## Enforcement Hierarchy 

Write restrictions are layered and can only ever be made narrower, not wider. Your per-chat write mode sits at the bottom of the hierarchy: 

Level Controlled by Effect 

Subscription 

Subscription owner 

Enables or disables write operations for all users in the subscription. See Settings and Controls . 

MCP server 

Subscription owner 

Per-server and per-tool guardrail configuration. Each write tool can be set to one of five levels: Allow , Ask , Ask every time , Ask every time + OTP . See Guardrails and Safety for a full description of each level. 

Per-chat write mode 

Individual user 

Applies only to the current chat. Can restrict further but cannot grant permissions that a higher level has not already allowed. 

Note: If your subscription or an individual MCP server is configured as read-only, setting your per-chat mode to Follow guardrails or Auto-approve does not enable writes. The agent names the administrative scope that is blocking the action so you know where the restriction originates. 

## Example Write Prompts 

The following are examples of write operations you can ask TESSA™ to perform, when write operations are enabled for your subscription: 

- "Scale my Flogo application MyApp to 3 instances" 

- "Stop the application MyApp on data plane prod-dp" 

- "Start all stopped BW5 applications on my data plane" 

For a full list of available read operations, see Getting Started . For safety controls that apply to all operations, see Guardrails and Safety .


## Settings and Controls

## Who Can Change Settings 

Most settings are controlled by the subscription owner and apply to all users within the subscription. 

## Available Settings 

Show Agent Thought Process 

Controls whether diagnostic information is visible on each chat response. 

Every response includes an info icon that reveals reference details when clicked. The amount of information shown depends on the thought process setting: 

Setting What the Info Icon Shows 

ON 

Conversation ID, Session ID, timestamp, tools called, execution times, response guard result, and expandable thought process section 

OFF 

Conversation ID, Session ID, and timestamp only 

Note: The Conversation ID, Session ID, and timestamp are always available via the info icon regardless of the thought process setting. This ensures users can always report issues to support with a traceable reference. 

When to enable : 

- Troubleshooting: See which tools were called, how long each step took, what went wrong 

- Evaluation: Understand how the agent processes queries during your preview period 

When to disable : 

- Demos and presentations: Clean interface without technical details 

- End user readiness: When your users don't need to see agent internals 

The setting takes effect on the next page load. No restart required. 

For details on what the thought process reveals, see Key Capabilities (Tool Execution Transparency section). 

## Inference Platform and LLM Model Selection 

Choose the inference platform and the model the agent uses for reasoning. Different models offer different trade-offs between speed, cost, and quality. 

OpenAI : TESSA™ uses an OpenAI API key that you provide. It is recommended to use GPT-5.4-mini model. This model provides the best balance of cost efficiency and response speed, and it is the model on which the majority of testing and optimization has been performed. 

Amazon Bedrock : Model calls run, and are billed, in your AWS account. TESSA™ assumes an IAM role that you create, so no AWS key is stored. You select a region, a provider, and a model. For setup steps, see Configuring Amazon Bedrock . 

You can switch between OpenAI and Amazon Bedrock at any time. The last configuration you save is the active one. The other platform keeps its settings. To switch back, select it, test the connection, and save. 

The TESSA™ menu in the chat shows the active inference platform, the provider, and the model. 

## Enabling Write Operations 

Write operations allow TESSA™ to perform state-changing actions such as scaling, starting, or stopping applications. They are controlled at the MCP server level. Each MCP server has an Agent Access setting with three states: 

Agent Access State Effect 

Disabled 

The MCP server is not accessible to TESSA™ . No tools from this server are available, read or write. 

Read-only 

Only read tools on this server are available. Write-capable tools are blocked regardless of individual tool configuration or user write mode. 

Read & Write 

Both read and write tools are available. Each write tool is subject to its individual guardrail configuration. See Guardrails and Safety for how guardrail levels work. 

To change the Agent Access state for an MCP server: 

- Sign in to TIBCO Control Plane as the subscription owner. 

- Click the Settings menu and navigate to the TESSA™ settings page. 

- In the Agent Access column for the MCP server, select Disabled , Read-only , or Read & Write . 

The setting takes effect immediately for all users in the subscription. 

## Bulk read-only 

To set all MCP servers to read-only at once, use the Set all servers to Read-only option on the settings page. This is a bulk update that overrides the individual Agent Access setting on every server and is useful for temporarily preventing any write operations across the subscription. 

Note: Setting a server to Read & Write does not automatically allow all write tools. Each write tool still requires individual guardrail configuration before it is available to users. See Guardrails and Safety for how guardrail levels work. 

## Configuring Tool Guardrails 

When an MCP server is set to Read & Write , each write-capable tool on that server can be individually configured. The settings page lists all tools for the server and shows the current count of read tools, write tools, and disabled tools. 

For each tool, the subscription owner can: 

- Enable or disable the tool using the toggle next to it. Disabling a tool prevents TESSA™ from calling it regardless of user requests. 

- Set the guardrail level for write-capable tools. The guardrail level controls what approval — if any — is required before the tool executes: 

Guardrail Level Behaviour 

Always allow 

Executes immediately with no user confirmation. 

Ask in session 

Prompts the user once per session. Approval covers all subsequent calls to the same tool in that session. 

Ask every time 

Prompts the user before every individual call, even if the tool was approved earlier in the session. 

Ask every time + OTP 

Prompts the user and requires entry of a one-time code displayed on screen before every individual call. 

For a full description of each guardrail level and the approval flows they trigger, see Guardrails and Safety . 

## Write Mode 

The write mode is a per-user, per-chat control that each user sets independently in the chat composer menu. It determines how write operations are handled within that individual chat session and can be changed at any time — no restart or new chat is needed. 

There are three modes: 

Mode Behaviour 

Read-only 

No writes in this session. The agent refuses any state-changing request and tells you how to lift the restriction. 

Follow guardrails 

Default. Each tool follows its configured guardrail level. Tools requiring approval show an approval card before executing; tools set to Always allow execute immediately. 

Auto-approve 

Approval prompts are skipped for all Ask-level guardrails. All allowed writes execute without interruption. 

Note: The write mode can only restrict what is already permitted — it cannot grant write access that the subscription owner has not enabled. If a server or tool is blocked at the administrative level, changing your mode to Follow guardrails or Auto-approve has no effect. The agent names the administrative scope blocking the action so you know where the restriction originates. 

For full details on write mode behaviour, the approval flow, and the enforcement hierarchy, see Write Operations . 

## How Settings Are Applied 

- Subscription owner can change a setting in the Settings page in TIBCO Platform Console . 

- Setting is saved immediately (stored per-subscription in the database). 

- Users see the change on their next page load. 

- No pod restart or deployment needed. 

- Each subscription's settings are independent. One subscription's changes don't affect others. 

For details on how subscription isolation works, see Guardrails and Safety (Multi-Tenancy Isolation section).
