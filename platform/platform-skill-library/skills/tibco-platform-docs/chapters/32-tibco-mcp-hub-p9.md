# TIBCO MCP Hub (Part 9)

## Security Plugins

Security plugins are policy controls that protect a Virtual Server from unsafe or malicious traffic. They screen prompts, tool arguments, tool outputs, and fetched resources for threats such as prohibited content, injection attacks, malware, and leaked secrets. They can block, redact, or audit what they find. You attach these plugins to a Virtual Server, or to an individual tool, when you need to enforce access control, guard against abuse, or keep sensitive data from leaving your environment. 

Note: 
The plugin catalog is provided by the MCP Gateway. The exact set of security plugins and their configuration options depend on your gateway version. Browse the Plugin Catalog in MCP Hub to see what is available on your gateway. 

## 1. UnifiedPDPPlugin 

The UnifiedPDPPlugin is a unified Policy Decision Point. It enforces access control over which tools and resources a request may use. It evaluates each call against your chosen policy engine before it runs. 

- Configuration: You configure the policy engine to evaluate against, such as native, MAC, OPA, or Cedar, and its policy source. You configure this in the plugin's editor within the Plugin Catalog . 
- Runs: Before Tool, Before Resource. 
- Use it when: You want a single, centrally managed access-control decision point that reuses an existing policy engine, for example, OPA or Cedar, to authorize tool and resource calls. 

## 2. DenyListPlugin 

The DenyListPlugin is a deny-list filter. It blocks requests whose prompt contains banned words or values you specify. 

- Configuration: You configure the banned words or values to block in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt. 
- Use it when: You want to stop prompts that contain specific forbidden terms from reaching a tool. 

## 3. SQLSanitizer 

SQLSanitizer detects risky SQL in prompts and tool arguments. It can strip SQL comments or block the request. 

- Configuration: You configure whether to strip SQL comments or block the request upon a match in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt, Before Tool. 
- Use it when: A Virtual Server exposes tools that run database queries and you want to guard against SQL injection. 

## 4. HarmfulContentDetector 

HarmfulContentDetector detects harmful content, such as self-harm, violence, and hate speech, in prompts and tool outputs. 

- Configuration: You configure the harmful-content categories to detect in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt, After Tool. 
- Use it when: You need to screen user prompts and tool responses for harmful content categories. 

## 5. ContentModeration 

ContentModeration runs AI-based content moderation on prompts and tool payloads. It uses an external moderation service. 

- Configuration: You configure the moderation provider, such as IBM Watson, IBM Granite Guardian, or OpenAI, and its connection settings in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt, Before Tool, After Tool. 
- Use it when: You want managed, AI-driven moderation of the content flowing through a Virtual Server. 

## 6. SecretsDetection 

SecretsDetection detects keys, tokens, and other secrets in inputs and outputs. It can redact or block them. 

- Configuration: You configure whether to redact or block when the system finds a secret in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt, After Tool, After Resource. 
- Use it when: You want to prevent credentials from leaking into prompts, tool results, or fetched resources. 

## 7. EncodedExfilDetector 

EncodedExfilDetector detects suspicious encoded data-exfiltration patterns in prompts, tool outputs, and fetched resources. 

- Configuration: You configure this in the plugin's editor within the Plugin Catalog . 
- Runs: Before Prompt, After Tool, After Resource. 
- Use it when: You want to catch attempts to smuggle data out through encoded payloads. 

## 8. URLReputationPlugin 

URLReputationPlugin checks URLs in fetched resources against a list of blocked domains and URL patterns. 

- Configuration: You configure the blocked domains and URL patterns to match in the plugin's editor within the Plugin Catalog . 
- Runs: Before Resource. 
- Use it when: You want to block resource fetches to known-bad or disallowed domains. 

## 9. VirusTotalURLCheckerPlugin 

VirusTotalURLCheckerPlugin checks URLs, domains, IP addresses, and local files against the VirusTotal v3 service. 

- Configuration: You set the service connection and check options for the VirusTotal v3 service in the plugin's editor within the Plugin Catalog . 
- Runs: Before Resource, After Resource, After Prompt, After Tool. 
- Use it when: You want reputation and malware checks on URLs and files backed by VirusTotal. 

## 9. FileTypeAllowlistPlugin 

FileTypeAllowlistPlugin allows only the file types you configure when a Virtual Server fetches resources. 

- Configuration: You configure the file types to allow in the plugin's editor within the Plugin Catalog . 
- Runs: Before Resource, After Resource. 
- Use it when: You want to restrict resource fetches to a known-safe set of file types. 

## 10. SafeHTMLSanitizer 

SafeHTMLSanitizer strips cross-site-scripting (XSS) vectors from fetched HTML. It offers optional conversion of the HTML to plain text. 

- Configuration: You configure the optional conversion of sanitized HTML to plain text in the plugin's editor within the Plugin Catalog . 
- Runs: After Resource. 
- Use it when: A Virtual Server fetches HTML resources and you want to remove unsafe markup before it is used. 

## 11. CodeSafetyLinterPlugin 

CodeSafetyLinterPlugin scans tool outputs for unsafe code patterns. 

- Configuration: You configure this in the plugin's editor within the Plugin Catalog . 
- Runs: After Tool. 
- Use it when: Tools can return code and you want to flag unsafe patterns in what they produce. 

## 12. VaultPlugin 

VaultPlugin generates OAuth2 bearer tokens from secrets stored in a vault. This is for tools that call protected downstream services. 

- Configuration: You configure the vault-stored secret and OAuth2 settings, which the system uses to generate the token, in the plugin's editor within the Plugin Catalog . 
- Runs: Before Tool. 
- Use it when: A tool needs a bearer token minted from a securely stored secret before it calls a protected backend. 

## 13. ResourceFilterExample 

ResourceFilterExample is an example resource filter. It validates fetched content, for example, content-size and protocol checks, across the resource, prompt, and tool stages. 

- Configuration: You configure content-size and protocol check options in the plugin's editor within the Plugin Catalog . 
- Runs: Before Resource, After Resource, After Prompt, After Tool. 
- Use it when: You want a starting point for filtering and validating fetched resource content, or a reference for authoring your own resource filter.


## Data Transform Plugins

Data transform plugins reshape the content flowing through a Virtual Server's request pipeline. Rather than allowing or denying a request, they clean, convert, or rewrite the payload. This includes normalizing arguments, converting HTML to Markdown, repairing malformed JSON, summarizing long content, adjusting timestamps, or injecting request headers. This ensures that tools receive consistent input and clients receive well-formed, efficient output. 

Use a transform plugin when the goal is data quality or format over security or access control. This improves consistency of tool inputs, adapts content for downstream consumers, or reduces the amount of text (and tokens) a model processes. Because these plugins change content rather than block a request, they typically run in Transform mode. They modify the payload and never stop the request. Each plugin runs at one or more pipeline stages, such as before a tool invocation or after a resource fetch. 

Note: 
The Plugin Catalog is provided by the MCP Gateway, not by MCP Hub. The exact set of available plugins and their configuration fields depend on your gateway version. Browse the Plugin Catalog in the UI to see what your gateway offers. 

## 1. ArgumentNormalizer 

This plugin normalizes the arguments passed to tools and prompts. It handles Unicode form, whitespace, casing, dates, and numbers. Tools receive clean, consistent input regardless of how a client formats it. 

- Configuration: Enable each normalization group independently: Unicode (normalization form, control-character removal), whitespace (trim, collapse internal spaces, normalize newlines), casing (lower, upper, or title), dates (day-first / year-first parsing), and numbers (decimal detection). You can also add per-field overrides to target specific argument keys. 
- Runs: Before Prompt and Before Tool. 
- Use it when: Tools receive inconsistent input (mixed casing, smart quotes, or varied date and number formats), and you want it normalized before the tool runs. 

## 2. ReplaceBadWordsPlugin 

This plugin performs configurable find-and-replace operations over prompt and tool payloads. It matches each search term (as a regular expression) and substitutes your replacement text. 

- Configuration: A list of find-and-replace rules, each with a search term and its replacement, applied to prompts and tool payloads. 
- Runs: Before Prompt, After Prompt, Before Tool, and After Tool. 
- Use it when: You need to scrub or rewrite specific terms in prompts or tool payloads (e.g., masking an internal codename or correcting known typos). 

## 3. HTMLToMarkdownPlugin 

This plugin converts HTML resource content into Markdown. Fetched web content reaches the model as clean, readable text rather than raw markup. 

- Configuration: No settings to configure. 
- Runs: After Resource. 
- Use it when: A resource returns raw HTML, and you want clean Markdown for the model to consume. 

## 4. MarkdownCleanerPlugin 

This plugin tidies Markdown formatting in prompt and resource content, removing inconsistencies before the content is used. 

- Configuration: No settings to configure. 
- Runs: After Prompt and After Resource. 
- Use it when: Prompt or resource content contains messy Markdown that you want cleaned up before it reaches the model. 

## 5. JSONRepairPlugin 

This plugin repairs nearly-valid JSON in tool outputs, transforming slightly malformed responses into valid JSON. 

- Configuration: No settings to configure. 
- Runs: After Tool. 
- Use it when: A tool occasionally returns slightly malformed JSON, and you want it corrected automatically instead of failing downstream parsing. 

## 6. Summarizer 

This plugin summarizes long text content using an LLM. It replaces lengthy tool or resource output with a concise summary. 

- Configuration: The LLM provider and model (and the environment variable holding its API key), generation settings (temperature, maximum tokens, prompt template), the content-length threshold above which summarization runs, and which tools and resource URL prefixes it applies to. 
- Runs: After Resource and After Tool. 
- Use it when: A tool or resource returns long content, and you want a short summary to save context and reduce token usage. 

## 7. TimezoneTranslator 

This plugin converts ISO-like timestamps in tool arguments and results between the server time zone and the user's time zone. 

- Configuration: The server and user time zones, the conversion direction, and the list of timestamp fields to convert. 
- Runs: Before Tool and After Tool. 
- Use it when: A tool works in UTC, but you want timestamps presented in the user's local time zone (or the reverse). 

## 8. ALTKJsonProcessor 

This plugin uses the ALTK JSON Processor to extract relevant data from long JSON tool responses, reducing large payloads to what matters. 

- Configuration: The extraction query, the LLM provider (watsonx, Ollama, OpenAI, or Anthropic) with its credentials and model, and the response-length threshold above which processing runs. 
- Runs: After Tool. 
- Use it when: A tool returns a very large JSON response, and you want to extract only the relevant data before it reaches the model. 

## 9. HeaderInjector 

This plugin injects configured HTTP headers into resource-fetch requests. Outbound resource calls carry the headers your backend expects. 

- Configuration: A map of HTTP header names to values to inject, and an optional list of URL prefixes to restrict which resource fetches receive them. 
- Runs: Before Resource. 
- Use it when: Resource fetches require specific HTTP headers, such as a custom User-Agent or another required header, added to outbound requests.
