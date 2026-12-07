# TIBCO Enterprise Smart System Agent (TESSA™) (Part 1)

## TIBCO Enterprise Smart System Agent (TESSA™)

See the following topics to get familiar with TIBCO Enterprise Smart System Agent (TESSA™) . 

Subtopics


## TESSA Overview

TIBCO Enterprise Smart System Agent (TESSA™) is an intelligent assistant built into the TIBCO Control Plane that helps users interact with TIBCO Control Plane , data plane, and capabilities using natural language. 

Instead of navigating multiple dashboards and tools, users can ask questions like: 

- "Show me all running applications" 

- "How many data planes exist in my environment?" 

- "List all applications in state Warning or Failure" 

The agent understands the question, determines which tools to use, runs the necessary operations, and returns a clear response, all within a single chat interface. 

Note: Currently, TESSA is available as Preview and for TIBCO Operated Control Plane US region only. It is not available for self-hosted TIBCO Control Plane. 

## How It Works 

- You ask a question in the chat interface 

- The agent validates your query against available capabilities 

- The agent calls MCP tools and skills depending on user query. 

- The agent composes a response from the tool results 

- A response guard validates the response for quality and security before delivery 

The agent does not have direct access to your data. It operates through MCP (Model Context Protocol) servers, each server exposes specific tools (APIs) that the agent can call on your behalf, subject to your permissions. 

For more details on how the components fit together, see Architecture . 

## Preview Scope 

Included Not Yet Included 

Natural language chat 

Custom MCP server onboarding by customers 

Multi-server tool orchestration 

Application-level data access (logs) 

Conversation history and session management 

File upload and document analysis 

Agent thought process (optional diagnostic view) 

Multi-language support 

Content moderation and response guard 

Table and structured data responses 

Thumbs up/down feedback 

For a full list of what the agent can do, see Key Capabilities . For known constraints, see Known Limitations . 

## Key Concepts 

Term Definition 

Session 

A named communication thread that persists across browser sessions. Users can switch between past sessions from the sidebar 

Conversation 

A single question-and-answer pair within a session. Each conversation has a unique ID 

MCP Server 

A service that exposes tools (APIs) the agent can call. Each server provides capabilities for a specific domain (for example, Flogo, BusinessWorks) 

Tool 

A specific API operation exposed by an MCP server (for example: "listApps", "epoch_to_human", "bw_get_app_endpoints") 

Thought Process 

An optional diagnostic view showing how the agent processed your query, which tools it considered, how long each step took, and what decisions it made. See Settings and Controls to enable it.


## Architecture

TESSA™ sits within the TIBCO Control Plane and acts as a bridge between users and TIBCO Control Plane services. 

## Components 

Browser (Chat UI) 

The web-based chat interface where users type questions and receive responses. The browser communicates with TIBCO Control Plane over HTTPS. Chat UI supports: 

- Real-time streaming (responses appear as they are generated) 

- Conversation history (switch between past sessions) 

- Table rendering (structured data displayed as tables) 

- Feedback (thumbs up/down on each response) 

- Rerun query, improve prompt, pin/unpin sessions , rename sessions, delete sessions, search in sessions 

CP Web Server ( TIBCO Control Plane ) 

The standard TIBCO Control Plane web server that handles authentication and routes requests. The browser never communicates directly with the TESSA™ , all traffic flows through the TIBCO Control Plane Web Server, which forwards requests via REST API. 

TESSA™ 

The core processing engine. When a question arrives, the agent: 

- Validates the query: is it relevant to available tools? 

- Filters tools: narrows down from all available tools to the relevant subset 

- Executes tools: calls the selected tools via MCP servers 

- Guards the response: validates the response for security and quality 

TESSA™ uses an LLM (Large Language Model) for reasoning, understanding the question, deciding which tools to call, and composing the final response. For details on the safety layers, see Guardrails and Safety . 

Database (Conversations and Subscription Configuration) 

The agent stores conversation history and per-subscription configuration in a database. This enables: 

- Persistent conversation history across browser sessions 

- Per-subscription settings isolation (each subscription has its own configuration) 

- Traceability (every conversation has a unique ID for support correlation) 

MCP Servers (Tool Providers) 

MCP (Model Context Protocol) servers are services that expose tools the agent can call. Each server provides capabilities for a specific domain: 

MCP Server Example Tools 

Control Plane 

listApps, listCapabilityInstances, listDataplanes 

Observability 

analyze_application, chart_dashboard, get_app_audit_history 

Flogo 

flogo_get_app_details, flogo_get_app_endpoints, flogo_get_app_instances 

BusinessWorks 

bw_capture_app_thread_dump, bw_get_app_details, bw_get_apps_for_build 

The agent automatically discovers available tools from connected MCP servers. When a new MCP server is connected, its tools become available to the agent without any code changes. 

For details on each MCP server's capabilities and available tools, refer to the respective MCP server documentation. 

## LLM Provider 

The agent uses OpenAI's GPT models for natural language understanding and reasoning. The LLM is used for reasoning only, it does not have direct access to your data. All data access goes through MCP server tools. 

The LLM provider is configured by the subscription owner using their own API key. See Settings and Controls for model selection guidance. 

Note: LLM usage is billed directly by LLM provider to the API key holder. The subscription owner is responsible for providing and managing their API key and associated costs. 

## Data Flow 

When you ask a question: 

- Your browser sends the question to the Control Plane Web Server over HTTPS 

- Control Plane Web Server forwards the request to TESSA™ via REST API 

- TESSA™ sends the question to LLM provider for reasoning (what tools to call) 

- LLM provider returns a plan (which tools to call, with what parameters) 

- TESSA™ calls the tools via MCP servers (within the TIBCO Control Plane ) 

- Tool results are returned to TESSA™ 

- TESSA™ sends the results to LLM provider to compose a response 

- The response is validated by the response guard 

- The conversation is saved to the database 

- The final response is streamed back to your browser 

## Observability 

All interactions are traced for operational support and debugging. The platform uses LangFuse for trace management, enabling SRE teams to investigate issues by conversation ID.


## Key Capabilities

## Natural Language Interaction 

Ask questions in plain English. TESSA™ understands context and can handle: 

- Direct questions: "How many applications are running?" 

- Inventory queries: "List all capabilities installed on my data plane" 

- Table requests: "Show me all BW5 applications in a table" 

- Follow-up questions: "Now show me just the ones that are stopped" 

For sample prompts to get started, see Getting Started . 

## Multi-Server Tool Orchestration 

The agent can call tools across multiple MCP servers in a single response. For example: 

- "Show me the health status for all my Flogo and BW5 applications" — calls both Flogo and BW MCP servers 

- The agent determines which servers have the relevant tools and calls them in parallel when possible 

See Architecture for details on the available MCP servers. 

## Structured Data and Tables 

When results contain structured data, the agent formats them as tables. Users can: 

- View data in table format directly in the chat 

- Export table data as CSV 

- Download data as PDF, CSV, or in the form of Markdown from session history 

## Conversation History 

- Conversations are preserved across browser sessions 

- Switch between past sessions from the sidebar 

- Each conversation has a unique ID for traceability 

## Tool Execution Transparency 

When the agent thought process is enabled (see Settings and Controls ), users can see: 

- Which tools were called and on which servers 

- How long each processing step took 

- How the agent filtered from all available tools to the relevant subset 

- Whether the response passed the quality and security guard 

## Feedback 

Users can provide thumbs up/down feedback on each response. This feedback is stored and available for quality analysis. 

## Content Moderation 

User inputs are checked against content moderation policies before processing. Queries containing harmful, inappropriate, or policy-violating content are rejected with a clear message. For more details, see Guardrails and Safety . 

## Cross-Platform Queries 

The agent can answer questions that span multiple TIBCO products. For example, comparing application health across Flogo and BusinessWorks in a single response.


## Getting Started

Your Subscription Owner must sign into the TIBCO Platform Console and activate TESSA™ for your subscription. 

This involves: 

- Selecting OpenAI or Amazon Bedrock as the inference platform 
- For OpenAI, providing a valid OpenAI API key. For Amazon Bedrock, providing the ARN of an IAM role in your AWS account. No AWS key is stored. 
- Testing the connection to confirm the configuration works 

For the Amazon Bedrock setup steps, see Configuring Amazon Bedrock . 

Once activated, all users in the subscription who have access to TESSA™ can start using it. To access TESSA™ , sign in to TIBCO Control Plane and click TESSA menu in the side navigation. 

For recommended model selection, see Settings and Controls . 

## Your First Conversation 

Open the TESSA™ chat from TIBCO Control Plane navigation. Type a question and press Enter. 

## Sample Prompts to Try 

## Environment and Inventory 

- "How many data planes exist in my environment?" 

- "List all capabilities installed on a given data plane" 

- "What applications do I have?" 

- "Show me all running Flogo applications" 

- "Where are my BW5 applications running?" 

- "List all applications for BusinessWorks across all data planes" 

## Health and Status 

- "What is the health status of my applications?" 

- "List all applications in state Warning or Failure across all data planes" 

- "Are there any applications that are not running?" 

- "Get an environment readiness report for my data plane" 

## Configuration and Versions 

- "Get all configuration data for my application, including public endpoints" 

- "Detect mismatched or inconsistent versions of capabilities" 

- "Get details about a capability deployed in a data plane, including its version" 

- "Show me all Resource Types that are supported" 

## Cross-Product 

- "Compare the number of Flogo and BW5 applications I have" 

- "Show me health for all my applications across all products in a table" 

## What to Expect 

- Response time : Response time depends on how many tools need to be called. 

- Tables : When you ask for data "in a table" or the result is naturally tabular, the agent formats it as a table. 

- Follow-ups : The agent maintains the conversation context within a session. You can ask follow-up questions. 

- Errors : If a tool call fails, the agent tells you which tool failed and why (when the thought process is enabled). 

## Tips 

- Be specific : "Show me running Flogo applications" works better than "show me stuff". 

- Ask for tables : Adding "in a table" or "in table format" gives you structured, exportable data. 

- Use follow-ups : After getting a list, you can ask "now filter for just the stopped ones". 

- Check the thought process : If a response seems wrong, enable the thought process in Settings to see what the agent did internally. 

For known limitations and constraints, see Known Limitations . For common questions, see Frequently Asked Questions .
