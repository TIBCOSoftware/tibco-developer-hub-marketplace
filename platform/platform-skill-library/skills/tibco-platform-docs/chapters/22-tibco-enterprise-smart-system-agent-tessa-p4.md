# TIBCO Enterprise Smart System Agent (TESSA™) (Part 4)

## Known Limitations

## LLM Behavior 

- Non-deterministic responses: The same question may produce slightly different responses each time. This is inherent to LLM-based systems. 

- Occasional inaccuracies: The agent may sometimes misinterpret a query or select the wrong tool. If a response seems incorrect, try rephrasing or enabling thought process to see what happened. See Settings and Controls for how to enable thought process. 

- No memory across sessions: The agent does not remember conversations from previous sessions. Each session starts fresh. 

## Token Limits 

- Input size: Very long or complex queries may be truncated before processing 

- Output size: Responses are limited to prevent excessive output. Large result sets (e.g., hundreds of applications) may be summarized or truncated 

- Context window: The agent has a fixed context window. Very long conversation chains within a single session may lose early context 

## Tool Execution 

- MCP server availability: If an MCP server is unreachable, tools from that server will fail. The agent will report the failure in the response. 

- Tool timeouts: Tool calls have configurable timeouts. Long-running operations may time out and return a partial or error response. 

- Parallel execution limits: The agent can call multiple tools in parallel, but there are limits on concurrent calls. 

## Data and Formatting 

- Table rendering: Complex nested data may not render perfectly as tables. The agent does its best to flatten structured data. 

- CSV export: Available for table data. Complex or nested structures may lose some formatting in CSV. 

- No file upload: The agent cannot accept file uploads or analyze documents in this preview. 

## Scope 

- Read-only operations: The agent only supports read-only operations on deployment and platform metadata. Write operations that affect deployment data (such as scaling, creating, or deleting applications) are not available. See TESSA Overview for the full scope. 

- No application-level data: Access to application-level data such as logs is not supported. The agent operates on platform metadata and cluster configuration data only. 

- Platform tools only: The agent can only call tools exposed by connected MCP servers. It cannot browse the web, access external APIs, or answer general knowledge questions. 

- No custom MCP servers: You cannot connect your own MCP servers. Only TIBCO Control Plane provided servers are available. 

- English only: The agent is optimized for English. Other languages may work but are not officially supported. 

Authentication 

- Session-based: The agent operates within the authenticated user's session. If the session expires, the user must re-authenticate. 

- Subscription-scoped: The agent can only access resources within the user's subscription that the user has access to. 

For details on how security and isolation work, see Guardrails and Safety .


## Frequently Asked Questions

## General 

Q: What can TESSA™ do? 

TESSA™ helps you interact with your TIBCO Platform applications and services using natural language. You can query application health, list resources, check versions, and get structured data as tables. 

Q: Does TESSA™ have access to all my data? 

No. TESSA™ only accesses data through MCP server tools, the same APIs your platform services expose. It cannot access your databases, file systems, or anything outside the connected tool set. 

Q: Is TESSA™ always correct? 

TESSA™ uses an LLM for reasoning, which means responses are non-deterministic. Most responses are accurate, but occasional misinterpretations can occur. If something seems wrong, try rephrasing your question or enable the thought process to see what the agent did. 

## Chat 

Q: Why did TESSA™ say it can't help with my question? 

TESSA™ is scoped to TIBCO Platform operations. Questions about general topics, personal advice, or subjects outside your platform tools will be politely declined. 

Q: Can I continue a conversation from yesterday? 

Yes, you can continue a conversation from yesterday. You can view past conversations in the sidebar, but the agent does not carry context from previous sessions into new ones. Each session starts fresh. 

Q: How do I get data as a table? 

Add "in a table" or "in table format" to your question. For example: "Show me all running applications in a table." 

Q: How do I export table data? 

When the agent returns a table, a CSV export option is available. 

## Settings 

Q: What is "Show Agent Thought Process"? 

It's an optional diagnostic view that shows how the agent processed your query — which tools it considered, execution times, and the response guard result. Subscription owners can toggle it in Settings. 

Q: Who can change settings? 

Only the subscription owner can modify settings. Changes apply to all users in the subscription. 

Q: Do settings require a restart? 

No. All settings take effect on the next page load without any restart. 

## Troubleshooting 

Q: TESSA™ is not responding or taking too long. 

This usually means an MCP server is slow or unreachable. Enable thought process to see which step is taking time. If the issue persists, click the info icon on the response to copy the Conversation ID and contact support. 

Q: How do I report an issue? 

Every response has an info icon that shows the Conversation ID, Session ID, and timestamp (always available, even with thought process disabled). Copy the Conversation ID and share it with support. This allows the support team to find the exact trace in seconds. 

Q: A tool call failed. What should I do? 

TESSA™ will report which tool failed in the response (when thought process is enabled). Try the same question again — transient failures (network, timeout) often resolve on retry. If it persists, contact support. 

## Security 

Q: Does the LLM provider see my data? 

The LLM sees the question you ask and the tool results needed to compose a response. It does not have direct access to your databases or files. Data handling is subject to the configured LLM provider's terms of service. 

Q: Can other subscriptions see my conversations? 

No. All data is subscription-scoped. Conversations, settings, and tool access are fully isolated between subscriptions. 

Q: Is my input moderated? 

Yes. All inputs pass through content moderation before processing. Harmful or inappropriate content is rejected. 

## Cost 

Q: Who pays for LLM usage? 

The subscription owner provides their own OpenAI API key. LLM usage costs are billed directly by OpenAI to the API key holder. 

Q: How can I monitor my LLM costs? 

You can monitor usage and costs through your OpenAI account dashboard. The agent also displays per-conversation cost information when the thought process setting is enabled.


## Legal Disclaimer

The functionality provided by TIBCO Enterprise Smart System Agent (TESSA™) , a Technical Preview feature, may be used internally only and is licensed solely for experimental, non-production internal use. This software is made available for the purpose of evaluating features and providing feedback to Cloud Software Group, and is not production-ready. Features, APIs, and behaviors may change without notice and may contain errors or unexpected behavior. 

This Technical Preview feature is designed to enable you to analyze your own data, to which you have legitimate access and usage rights. You may not use it to access, analyze, or otherwise process any materials provided by Cloud Software Group, including but not limited to proprietary data, system logs, internal APIs, source code, or Product Documentation. 

By using TIBCO Enterprise Smart System Agent (TESSA™) , you acknowledge and agree that: 

- It is provided “as is” with no warranties, express or implied; 

- You are responsible for ensuring that any data processed using TIBCO Enterprise Smart System Agent (TESSA™) complies with all applicable laws, regulations, and third-party rights; 

- Cloud Software Group does not monitor or access any data relating to your usage of the TIBCO Enterprise Smart System Agent (TESSA™) ; 

- Cloud Software Group may not be responsible for any inaccuracies resulting from your usage of TIBCO Enterprise Smart System Agent (TESSA™) ; 

- Use of this software to analyze content or intellectual property of Cloud Software Group is strictly prohibited; 

Note: This disclaimer is also applicable to TIBCO MCP Hub preview feature.
