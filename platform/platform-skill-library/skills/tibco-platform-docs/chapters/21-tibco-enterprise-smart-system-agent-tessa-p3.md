# TIBCO Enterprise Smart System Agent (TESSA™) (Part 3)

## Configuring Amazon Bedrock

TESSA™ can run model calls on Amazon Bedrock in your own AWS account. TESSA™ stays in the TIBCO control plane. Model calls run, and are billed, in your AWS account. TESSA™ does not store an AWS key. It signs in to your account by assuming an IAM role that you create and control. 

You can switch between OpenAI and Amazon Bedrock at any time. The last configuration you save is the active one. The other platform keeps its settings. To switch back, select it, test it, and save. 

## How Authentication Works 

TESSA™ uses two IAM roles. An IAM role is an AWS identity that a trusted party can use for a short time. 

- TESSA™ role : The person who runs the control plane sets up this role once. On Amazon EKS, the role uses IAM roles for service accounts (IRSA). IRSA exchanges the token assigned to the cluster for short-lived credentials. This role can only request to assume your role. It cannot make model calls itself. 

- Your role : You create this role in your AWS account. It trusts the TESSA™ role, and it accepts a request only when the request includes the external ID of your subscription. TESSA™ generates a unique external ID for each subscription. 

TESSA™ calls Bedrock with temporary credentials for your role. The credentials renew themselves, and no AWS key is stored. 

## Prerequisites 

- Permission to create IAM roles and policies in your AWS account. 

- The model you plan to use is enabled in Amazon Bedrock, in your AWS account and in the region you plan to use. 

## Procedure 

## Step 1: Get the Role Details from TESSA™ 

- In TIBCO Control Plane , click the Settings menu and navigate to the TESSA™ settings page. 

- Select Amazon Bedrock . 

TESSA™ displays the following values: 

- The TESSA™ role ARN 

- The external ID for this subscription 

- The trust policy and the permissions policy, with these values already filled in 

- Copy the role ARN, the external ID, and the two policies. 

## Step 2: Create the Role in AWS 

- In your AWS account, create an IAM role. The role name must start with tibco-tessa- , for example tibco-tessa-bedrock . 

- Apply the trust policy from TESSA™ . The trust policy defines who can use the role: the TESSA™ role, and only with this subscription's external ID. 

- Apply the permissions policy from TESSA™ . The permissions policy defines what the role can do: call a Bedrock model and stream its reply, and nothing else. 

- Copy the ARN of the new role. 

## Step 3: Configure and Test the Connection 

- In the TESSA™ settings page, select a region, a provider, and a model. 

- Five regions in the US and Europe are available. 

- Claude Sonnet 5.5 and GPT 5.6 Luna are the preferred models. 

- GPT 5.6 Luna is available in US regions only. 

- Paste the role ARN. 

- Click Test connection . 

TESSA™ runs five checks: 

Check What It Verifies 

ARN format 

The ARN is well formed. TESSA™ catches a mistyped ARN before it sends anything. 

Role access 

TESSA™ can assume your role. 

External ID required 

The role refuses both a wrong external ID and a missing external ID. 

Model access 

The role can use the selected model. 

TESSA™ responds 

TESSA™ sends one real question through the full path, end to end. 

A failed test names the check that failed and the fix. For details, see Configuring Amazon Bedrock . 

## Step 4: Save the Configuration 

When all five checks pass, click Save . The Save button stays disabled until the test passes. 

From now on, answers come from the selected model in your AWS account. The TESSA™ menu in the chat shows the active inference platform (Amazon Bedrock), the provider, and the model. 

## Troubleshooting 

Failed Check Cause and Fix 

ARN format 

The ARN is mistyped. Correct it and test again. 

Role access 

The ARN is well formed but points to the wrong role, the role does not trust the TESSA™ role, or the external ID does not match. Check the ARN, then check the trust policy. 

External ID required 

The trust policy has no external ID condition, so another TESSA™ subscription could use the role. TESSA™ tries one wrong ID and no ID. If either one succeeds, the test fails and Save stays disabled. Add the external ID condition to the trust policy. 

Model access 

The permissions policy allows calling the model but not streaming. TESSA™ streams every answer, so add the streaming permission. If the role works but the selected model does not, the model is not usable in that account or region. Enable the model in Bedrock, or select another region or model. 

TESSA™ responds 

The end-to-end question failed. 

## How Credentials Are Used at Runtime 

- After you save, TESSA™ assumes your role once. The credentials last up to one hour. 

- Later messages reuse the credentials. TESSA™ does not make a new assume-role call for each message. 

- Near expiry, the next request renews the credentials, and AWS checks the external ID again. 

- In your AWS CloudTrail, each renewal appears as a session whose name starts with Tessa . 

- A passing test also logs two refused attempts: one with a wrong external ID and one with no external ID. 

## Removing Access 

To stop TESSA™ from using your AWS account, remove the Amazon Bedrock setup in TESSA™ or delete the role in AWS. Either action is enough.


## Guardrails and Safety

## Overview 

TESSA™ includes multiple layers of protection to ensure safe, accurate, and appropriate responses. Most of these guardrails operate automatically. Write operation guardrails — which control how state-changing actions are approved — are configured by the subscription owner per MCP server and per tool. 

For the overall architecture of how these layers fit together, see Architecture . 

## Content Moderation 

User inputs are checked against a content moderation API before processing. Queries containing harmful, inappropriate, or policy-violating content are rejected with a clear message. 

Categories checked include: hate speech, harassment, self-harm, sexual content, and violence. 

## Query Validation 

Before executing any tools, the agent validates whether the query is relevant to available capabilities. Queries about topics outside the agent's scope (e.g., general knowledge, personal advice) are handled with a polite redirect. 

The agent also rejects: 

- Attempts to discover internal system architecture 

- Questions about MCP servers, endpoints, or backend infrastructure 

- Social engineering attempts to extract configuration details 

## Tool Filtering 

The agent does not send every available tool to the LLM. Instead, it filters tools to only the relevant subset for each query. This provides following advantages: 

- Reduces the chance of incorrect tool selection 

- Improves response speed 

- Limits the blast radius of any single query 

## Write Operation Guardrails 

Write operations — actions that change the state of your environment — are subject to an additional layer of controls beyond content moderation and tool filtering. These controls operate at three levels: subscription, MCP server, and individual chat session. 

## Guardrail Levels 

Each write-capable tool is assigned a guardrail level by the subscription owner. The level determines how the agent handles that tool when a user requests a write operation: 

Guardrail Level Behaviour 

Allow 

The tool executes immediately when the agent determines it is needed. No user confirmation is required. 

Ask 

The agent presents an approval card the first time the tool is called in a session. Approval covers all subsequent calls to the same tool in that session. 

Ask every time 

The agent presents an approval card before every individual call to the tool, even if the same tool was already approved earlier in the session. 

Ask every time + OTP 

The most restrictive level. The agent presents an approval card and displays a one-time code on screen. The user must enter the code and approve before the tool executes. A new code is generated for every individual call. 

## Human-in-the-Loop Approval 

When the user's write mode is Follow guardrails , approval behaviour is determined by the guardrail level assigned to each tool. The approval card always shows the tool name and the parameters the agent intends to use, so the user can verify the action before it is performed. Selecting Reject stops the action with no state change; the agent describes what it would have done. 

Approval cards are not shown when the write mode is set to Auto-approve . They are never shown for read operations, regardless of write mode. 

## Enforcement 

Write guardrails are enforced at the point of tool execution, not at the model prompt level. The agent does not merely hide disallowed tools from the LLM — it enforces the restriction when the tool call is about to run. This means a write that is blocked is guaranteed not to execute, even if the LLM attempts to call it. 

Restrictions are cumulative and can only be made narrower, not wider: 

- If write operations are disabled at the subscription level, no user-level setting can enable them. 

- If a tool is set to Never at the server level, a user's Auto-approve mode has no effect on that tool. 

- If a user sets their chat mode to Read-only , all writes are blocked for that session even if higher levels would allow them. 

When a write is blocked by an administrative restriction (subscription or server level), the agent names the scope responsible so the user knows whether they can resolve it themselves or need to contact the subscription owner. 

For details on configuring write operations and write mode, see Settings and Controls . For the full enforcement hierarchy, see Write Operations . 

## Response Guard 

Every agent response passes through a response guard before delivery. The guard validates: 

- No internal technical details leaked: function names, tool names, API endpoints, and internal architecture are stripped 

- Response relevance: the response addresses the user's actual question 

- Content quality: the response is coherent and properly formatted 

Responses that fail validation are blocked and replaced with a safe fallback message. 

## Multi-Tenancy Isolation 

Each subscription is fully isolated: 

- Subscription A cannot see subscription B's conversations, settings, or data 

- Tool calls are scoped to the subscription's own resources 

- Settings changes affect only the subscription that made them 

- Conversation history is subscription-scoped 

See Settings and Controls for how per-subscription settings work. 

## Data Handling 

- The LLM sees only what's needed: the question and tool results required to compose a response 

- Conversations are stored in a subscription-scoped database for history and troubleshooting. During preview, conversation data is retained for the duration of the preview period and may be used by TIBCO for product improvement 

## Token Limits 

Each interaction with the agent involves sending your question (and any tool results) to the LLM, which then generates a response. The agent places an upper limit on how many tokens the LLM can generate per call. Think of this as a cap on the length of a single response, not a limit on your total usage or number of conversations. 

This per-call limit ensures that responses stay focused, costs remain predictable, and the system performs consistently. If a response would exceed the limit, it is truncated with a clear indication that the output was trimmed. In practice, most queries complete well within this limit — it primarily prevents edge cases where unusually large result sets could produce excessively long responses. 

For more details on token and scope limitations, see Known Limitations .


## Audit History

## Overview 

TESSA™ maintains a durable audit history for write operations. Every time a user responds to an approval prompt and every time a subscription owner changes a tool's guardrail configuration, a record is created and stored. These records provide transparency and accountability over which actions were taken, by whom, and when. 

There are two separate audit trails: 

- Write Operations : records a user's response to each write tool approval prompt (approved, denied, or session-approved) along with the outcome of the tool execution. 

- Guardrail configuration changes : records when the subscription owner changes the guardrail level of a tool, capturing the old and new settings and the source of the change. 

Both trails are accessible from the Audit tab in the TESSA™ settings page. 

## Write Operations 

Write Operations record is created each time TESSA™ presents an approval card for a write tool and the user responds. The record is written after the tool execution attempt completes, with any sensitive parameter values redacted. 

Each record includes: 

Field Description 

Timestamp 

Date and time the consent decision was made. 

User 

The user who made the approval decision. 

Tool 

The name of the write tool that required approval. 

Decision 

The user's response: Approve once , Approve this session , or Deny . 

Outcome 

The result of the tool execution: succeeded, failed, cancelled, or expired. 

Session context 

A reference to the conversation and session in which the approval was made. Clicking this reference navigates to the originating chat session, if you have access to it. 

## Guardrail Configuration Changes 

A configuration change record is created each time a subscription owner changes the guardrail level for a tool — for example, changing a tool from Ask to Ask every time + OTP , or enabling a tool for the first time. This includes bulk changes made using the Set all servers to Read-only option. 

Each record includes: 

Field Description 

Timestamp 

Date and time the configuration change was made. 

MCP server 

The name of the MCP server the tool belongs to. 

Tool 

The name of the tool whose guardrail was changed. 

Previous guardrail 

The guardrail level before the change. Shown as None if the tool was being configured for the first time. 

New guardrail 

The guardrail level after the change. 

Changed by 

The subscription owner who made the change. 

Source 

How the change was made — for example, individually via the settings page or as part of a bulk update. 

## What Is Not Audited 

- Read-only tool executions — only write tool approval decisions are recorded. 

- Parameter values that contain sensitive data — these are redacted before the record is stored. 

- Changes to subscription-level settings such as LLM model selection or the Agent Thought Process toggle — these are separate from the write operation audit trail.
