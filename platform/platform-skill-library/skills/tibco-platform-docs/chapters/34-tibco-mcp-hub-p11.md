# TIBCO MCP Hub (Part 11)

## Observability Plugins

Observability plugins provide visibility into an MCP Gateway's runtime activities. They operate without altering the tools, prompts, or resources it serves. You attach these plugins to a Virtual Server's governance policy. 

These plugins emit telemetry, trace data, and customized span attributes. They also notify external systems about events and policy violations. This enables you to measure traffic, track latency and errors, and integrate with existing monitoring, tracing, and alerting tools. 

Their primary role is observation, not blocking. Therefore, you typically run observability plugins in a non-blocking execution mode. Examples include Audit (observe and log only) or Async (a background side effect). 

These modes ensure the plugins do not modify a tool's result. This approach helps you monitor traffic before implementing stricter controls. The Observability only starter policy attaches a predefined set of these plugins; refer to Setting up plugins and governance policies for details. 

These plugins export, customize, and route observability data to your own tools. The per-gateway Dashboard builds from runtime data recorded by the gateway and does not require these plugins. For views that MCP Hub generates from that data, refer to Monitoring an MCP Gateway . 

Note: 
The Plugin Catalog comes from the MCP Gateway; therefore, the exact set of plugins and their configuration fields depend on your gateway version. Always check the Plugin Catalog in the UI to see what your gateway supports. To add and configure any of these, refer to Setting up plugins and governance policies . 

## 1. SpanAttributeCustomizer 

This plugin customizes the OpenTelemetry span attributes recorded by the gateway. This ensures that your traces comply with your organization's naming and compliance standards. 

- Configuration: Map the gateway's default span attribute names to your own preferred names (attribute renaming). Select which context values, such as tenant and user identifiers, are emitted as span attributes. You configure these fields in the plugin's editor within the Plugin Catalog . 
- Runs: Before a tool runs, and before and after a resource is fetched. 
- Use it when: You want the gateway's traces to use your organization's specific span attribute names (for example, for compliance). Alternatively, you might include selected tenant or user identifiers in your telemetry. 

## 2. WebhookNotification 

This plugin sends HTTP webhook notifications to an external endpoint. These notifications occur when events, policy violations, or state changes happen at the gateway. 

- Configuration: You define one or more webhook endpoints. For each, specify its URL, authentication, and its retry and timeout behavior. You also specify the events that trigger it, for example, a policy violation, a tool success or error, a rate-limit breach, or PII detection. Customize the notification payload template. You configure these fields in the plugin's editor within the Plugin Catalog . 
- Runs: Before and after a tool runs, after a prompt is fetched, and after a resource is fetched. 
- Use it when: You need an external system (such as a chat, incident, or security tool) to be alerted whenever a policy violation or tool error occurs. 

## 3. ToolsTelemetryExporter 

This plugin exports comprehensive tool-invocation telemetry to OpenTelemetry. 

- Configuration: Choose whether to include tool result content in the exported telemetry (off by default). Set the maximum exported payload size. You configure these fields in the plugin's editor within the Plugin Catalog . 
- Runs: Before and after a tool runs. 
- Use it when: You require per-tool invocation telemetry (call volume, latency, and error rates) to be sent to your existing OpenTelemetry backend.


## Encoding and Format Plugins

Encoding and format plugins reshape how a tool or resource output is encoded or formatted before it reaches the client, without changing the underlying meaning of the data. They run after an output is produced. Use them to make responses cleaner and more consistent to read, or more compact to pass to a language model. 

These plugins are a category within the built-in Plugin Catalog . You can browse this catalog when setting up governance for a Virtual Server. Filter by the Encoding & Format category to view the plugins described here. 

Note: 
The Plugin Catalog comes from the MCP Gateway, not MCP Hub. The exact set of available encoding and format plugins and their configuration options depend on your gateway version. Browse the Plugin Catalog in MCP Hub to see the plugins your gateway offers. 

## 1. CodeFormatter 

This plugin formats the code and text in a tool or resource output. It ensures consistent and readable presentation. For example, it normalizes indentation, trims trailing whitespace, fixes final newlines, and pretty-prints JSON. 

- Configuration: Controls the formatting applied to the output, including indentation, trailing-whitespace trimming, newline handling, and JSON pretty-printing. Set specific options in the plugin's editor in the Plugin Catalog. 
- Runs: After a tool runs and after a resource is fetched (the After Tool and After Resource stages). 
- Use it when: A tool or resource returns minified or inconsistently formatted JSON or code, and you want the client to receive tidy, consistently formatted output. 

## 2. ToonEncoder 

This plugin converts JSON tool results into TOON format. TOON is a more compact representation that can reduce the token count of a response by roughly 30–70%. 

- Configuration: Configure in the plugin's editor in the Plugin Catalog. 
- Runs: After a tool runs (the After Tool stage). 
- Use it when: A tool returns large JSON responses, and you want to reduce the number of tokens they consume. This lowers token cost and context usage before passing them to a language-model client.


## Auth and Request Plugins

Auth and request plugins act on an incoming request during request authentication . This occurs before the request reaches a tool. These plugins establish the caller's identity and determine if they are authorized to perform the requested action. They are the building blocks of per-user, role-based access control for a Virtual Server protected by OAuth. One plugin reads the caller's identity from their access token, while another enforces which tools that identity may call. 

Use these plugins when a Virtual Server exposes to end-users via OAuth. You need per-user authorization rather than a single shared credential. An example is reserving sensitive tools for specific groups. They function as a chain: identity is resolved first, and then the permission check decides access based on that identity. Because they run during authentication, they apply to Virtual Servers whose requests are authenticated. They do not affect an open, unauthenticated endpoint. 

Note: 
The Plugin Catalog comes from the MCP Gateway. The exact set of plugins and their configuration fields depend on your gateway version. Browse the Plugin Catalog in MCP Hub to see what your gateway offers. To add and configure any of these, see "Setting up plugins and governance policies." 

## 1. JwtClaimsExtractionPlugin 

This plugin extracts claims from the caller's JWT (JSON Web Token) access token into the request context. This allows downstream authorization plugins to act on the caller's identity. It resolves who is making the request. On its own, it neither allows nor denies anything. 

- Configuration: Configure in the plugin's editor in the Plugin Catalog. 
- Runs: At the Identity stage, during request authentication. 
- Use it when: A Virtual Server is protected by OAuth, and you want a later plugin (such as PermissionPlugin ) to make decisions based on the caller's identity and group membership. 

## 2. PermissionPlugin 

This plugin enforces per-user authorization for OAuth-protected inbound requests to a Virtual Server. It maps the caller's identity and group membership to the set of tools they can call. It denies anything not explicitly permitted (default-deny). 

- Configuration: Configure in the plugin's editor in the Plugin Catalog. 
- Runs: At the Permission stage, during request authentication, after the caller's identity has been resolved. 
- Use it when: You require least-privilege, role-based access to a Virtual Server's tools. For example, allowing one group to use read-only tools while reserving privileged tools for administrators.
