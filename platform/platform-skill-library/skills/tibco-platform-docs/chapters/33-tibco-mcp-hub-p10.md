# TIBCO MCP Hub (Part 10)

## Reliability Plugins

Reliability plugins ensure the stability, responsiveness, and cost-control of tools exposed by a Virtual Server under load. These plugins manage the frequency and method of tool calls rather than inspecting content for safety or compliance. They throttle request volume, cache results, retry failures, cap output size and runtime, and disable failing tools. This prevents a busy or unreliable backend from degrading the experience for MCP clients. 

You attach and configure reliability plugins to each Virtual Server from the governance canvas. This process is the same as for any other plugin. When you add a plugin, you select its behavior, for example, Block , Transform , or Audit . 

Note: 
The Plugin Catalog originates from the MCP Gateway, not the MCP Hub. The specific reliability plugins available and their configuration fields vary by your gateway version. View the live catalog from the Plugin Catalog in MCP Hub for the definitive list for your gateway. 

## 1. RateLimiterPlugin 

This plugin limits and throttles requests per tool and per user (or tenant). This curbs abuse and controls costs. 

## Configuration 

You configure the RateLimiterPlugin with the following: 

- Request Limits: You set per-user, per-tenant, and per-tool request limits, for example, 30 requests per minute per user. 
- Counting: You define the counting window and algorithm. 
- Availability: You determine if the system allows or denies requests when the limiter's backing store is unavailable. 

## Runs 

This plugin runs before a prompt fetch and before a tool call. 

## When to Use 

Use this plugin to protect expensive or externally billed tools from excessive or abusive call volume. 

## 2. CachedToolResultPlugin 

This plugin caches results of idempotent tool calls in memory. Repeated identical calls return immediately without re-invoking the tool. 

## Configuration 

You configure the CachedToolResultPlugin with the following: 

- Cacheable Tools: You choose which tools are cacheable. 
- Time-to-Live (TTL): You define how long a cached result lives, for example, 300 seconds . 
- Cache Key: You specify which argument fields form the cache key. 

## Runs 

This plugin runs before and after a tool call. 

## When to Use 

Use this plugin when an idempotent tool, such as a read-only or lookup tool, is repeatedly called with the same arguments. 

## 3. RetryWithBackoffPlugin 

This plugin automatically retries a failed tool call using exponential backoff. This allows transient upstream errors to recover without failing the client's request. 

## Configuration 

You configure the RetryWithBackoffPlugin with the following: 

- Maximum Retries: You set the maximum number of retries, for example, 2 . 
- Backoff Delay: You define the base and maximum backoff delay. 
- Trigger Codes: You specify which response status codes trigger a retry, for example, 429 , 500 , 502 , 503 , and 504 . 
- Jitter: You decide whether to add jitter between attempts. 

## Runs 

This plugin runs after a tool call. 

## When to Use 

Use this plugin when a tool depends on an unreliable upstream service. This service occasionally returns rate-limit or server errors that typically succeed upon retry. 

## 4. OutputLengthGuardPlugin 

This plugin enforces minimum and maximum lengths on a tool's output. It either blocks or truncates the response if it falls outside the configured limits. 

## Configuration 

You configure the OutputLengthGuardPlugin with the following: 

- Length Limits: You set the minimum and maximum length in characters or tokens. 
- Measurement: You choose to measure by character or by token. 
- Strategy: You select the strategy: truncate, optionally at word boundaries with an ellipsis, or block. 

## Runs 

This plugin runs after a tool call. 

## When to Use 

Use this plugin when you must keep tool responses within a size budget. This protects a model's context window or a downstream size limit, for example. 

## 5. CircuitBreaker 

This plugin trips a per-tool breaker when its error rate is too high. It blocks further calls during a cooldown period, allowing a failing tool time to recover. 

## Configuration 

You configure the CircuitBreaker with the following: 

- Error Rate Threshold: You set the error rate threshold. 
- Evaluation Window: You define the sliding window and the minimum number of calls before the rate is evaluated. 
- Failure Threshold: You specify the consecutive failure threshold. 
- Cooldown: You set the cooldown period before the breaker probes the tool again. 

## Runs 

This plugin runs before and after a tool call. 

## When to Use 

Use this plugin when you want to stop repeatedly calling a failing tool. This protects both the backend and the client from cascading failures. 

## Watchdog 

This plugin enforces a maximum runtime per tool call. It either warns or blocks when a call exceeds this limit. 

## Configuration 

You configure the Watchdog with the following: 

- Maximum Duration: You set the maximum duration, for example, 30000 milliseconds . 
- Action: You define the action taken when this duration is exceeded: warn or block. 
- Overrides: You can apply optional per-tool overrides. 
- Blocking Mode: Run the plugin in Block mode to stop a slow call instead of only recording it. 

## Runs 

This plugin runs before and after a tool call. 

## When to Use 

Use this plugin when a tool occasionally hangs or runs long. You need to enforce a latency service-level objective in this scenario. 

## 6. ResponseCacheByPrompt 

This plugin is an advisory cache. It reuses a previous tool result when a new call's input is sufficiently similar to a cached one. Similarity is determined by cosine similarity over configured fields. 

## Configuration 

You configure the ResponseCacheByPrompt with the following: 

- Cacheable Tools: You choose which tools are cacheable. 
- Input Fields: You specify which input fields to compare. 
- Similarity Threshold: You define the similarity threshold. 
- Cache Lifetime (TTL): You set the cache lifetime, or time-to-live. 
- Maximum Entries: You define the maximum number of cached entries. 

## Runs 

This plugin runs before and after a tool call. 

## When to Use 

Use this plugin when a tool answers semantically similar queries, such as a search or retrieval tool. Near-duplicate requests can safely reuse a recent result.


## Privacy and Compliance Plugins

Privacy and compliance plugins protect sensitive data and help you meet regulatory and licensing obligations. These plugins detect and mask personally identifiable information (PII). They also honor publishers' AI-use and licensing terms for fetched content. Additionally, they inject standard privacy notices and license headers into the prompts, tools, and resources a Virtual Server exposes. 

Add these plugins to your Virtual Server's governance policy when you handle regulated data. This includes personal, health, or payment information. Add them also when you serve third-party content that carries usage restrictions. 

Note: 
The MCP Gateway provides the Plugin Catalog. Therefore, the available privacy and compliance plugins and their configuration fields depend on your gateway version. Browse the Plugin Catalog in MCP Hub to see the plugins available on your gateway. 

## 1. PIIFilterPlugin 

The PIIFilterPlugin detects personally identifiable information (PII). Examples of PII include Social Security numbers, email addresses, and payment card numbers. It finds PII in prompts, tool inputs, and tool outputs. The plugin masks this data to prevent exposure of sensitive information. Use this plugin to meet privacy and data protection obligations, such as GDPR and HIPAA. 

- Configuration: Configure this plugin in its editor within the Plugin Catalog . Run it in Transform mode to mask detected PII in place. Alternatively, run it in Block mode to reject requests that contain PII. 
- Runs: The plugin runs before and after tool calls. It also runs before and after prompt fetches. 
- Use it when: A Virtual Server exposes tools that may receive or return customer records. You must prevent PII from reaching the model or the client. 

## 2. RobotsLicenseGuard 

The RobotsLicenseGuard reads robots and no-AI directives. It also reads license metadata carried by HTML content that the gateway fetches. The plugin honors these directives and metadata. This ensures your policy respects sources that opt out of AI use or attach usage restrictions to their content. 

- Configuration: Configure this plugin in its editor within the Plugin Catalog . 
- Runs: The plugin runs before and after resource fetches. 
- Use it when: A Virtual Server exposes resources that fetch third-party web content. You must respect publishers' AI-use and licensing terms. 

## 3. PrivacyNoticeInjector 

The PrivacyNoticeInjector adds a configurable privacy notice to prompts after fetches. This ensures a standard disclosure accompanies the prompt content a Virtual Server serves. 

- Configuration: Configure the privacy notice text to inject in the plugin's editor within the Plugin Catalog . 
- Runs: The plugin runs after prompt fetches. 
- Use it when: Your organization requires a standard privacy or data-handling disclosure to accompany prompts served through a Virtual Server. 

## 4. LicenseHeaderInjector 

The LicenseHeaderInjector adds a license header to tool output and fetched content. It uses comment syntax appropriate to the detected language. This ensures generated code and documents carry the required licensing text. 

- Configuration: Configure the license header text to inject in the plugin's editor within the Plugin Catalog . 
- Runs: The plugin runs after tool calls and after resource fetches. 
- Use it when: Tools return source code or documents that must carry a standard license or copyright header.


## Validation Plugins

Validation plugins ensure that data flowing through a Virtual Server is well-formed and trustworthy. These plugins check arguments an MCP client sends to a tool, results a tool returns, and content fetched from a resource. They detect malformed, out-of-contract, or unverifiable data at a specific stage of the request pipeline. Depending on your chosen execution mode, they can block the request, transform it, or record it for audit. 

Use a validation plugin when you want to enforce that a tool call matches an expected shape before it reaches a backend. You can also use them to ensure a tool's output conforms to a contract before returning to the client, or that links and citations in a response resolve correctly. You attach and configure these plugins from the governance canvas of a Virtual Server, where they appear under the Validation category in the Plugin Catalog. 

Note: 
The MCP Gateway provides the Plugin Catalog. Therefore, the exact set of available validation plugins and their configuration options depend on your gateway version. Browse the Plugin Catalog in MCP Hub to see what your gateway supports. 

## 1. SchemaGuardPlugin 

This plugin validates a tool's arguments and results against a schema. This ensures that calls or responses not matching the expected shape are caught instead of being passed through. 

## Configuration 

You configure this plugin in its editor within the Plugin Catalog . 

## Runs 

This plugin runs before and after a tool call. 

## When to Use 

Use this plugin when a tool has a strict input or output contract. This allows you to reject calls with missing or wrongly typed fields before they reach the backend, or responses that do not conform before they are returned to the client. 

## 2. SPARCStaticValidator 

This plugin statically validates the arguments of a tool call before the tool runs. It checks types, required parameters, allowed values (enums), and other constraints. 

## Configuration 

You configure this plugin in its editor within the Plugin Catalog . 

## Runs 

This plugin runs before a tool call. 

## When to Use 

Use this plugin when an MCP client (or an LLM generating the call) might produce arguments that are the wrong type, omit required parameters, or use values outside the allowed set. This stops those calls before they execute. 

## 3. CitationValidator 

This plugin validates citations and links in fetched content or tool output. It checks that each one responds (by its HTTP status code) and contains the expected keywords. 

## Configuration 

You configure this plugin in its editor within the Plugin Catalog . 

## Runs 

This plugin runs after a resource fetch and after a tool call. 

## When to Use 

Use this plugin when responses include source links or citations. This allows you to catch broken, unreachable, or off-topic references before they reach the client.
