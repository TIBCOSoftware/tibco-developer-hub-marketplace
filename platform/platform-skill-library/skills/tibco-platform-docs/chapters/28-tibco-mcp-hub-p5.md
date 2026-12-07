# TIBCO MCP Hub (Part 5)

## Browsing the MCP Registry and Installing an MCP Server

The MCP Server Registry is a built-in catalog of ready-to-use MCP servers. You can add these servers to a gateway without manually entering connection details. 

The registry organizes servers into two sections: 

- TIBCO Platform: These entries are curated and maintained by TIBCO. Examples include TIBCO Control Plane, Observability, Flogo, and BusinessWorks MCP servers. These entries are read-only. 
- Custom: These entries are MCP servers belonging to your subscription. You can add, edit, deprecate, or remove these entries. 

Each entry serves as a reusable template. It defines how to reach the server, including its endpoint, transport, and authentication style. When you add a server from the registry, you only supply the necessary credentials. This differs from manual registration, where you enter the endpoint and authentication details yourself. 

Adding a server from the registry stages it on your chosen gateway. The server does not begin serving its tools until you push the change to the gateway. This process offers a shortcut to a configured, pushable MCP server on your gateway, similar to manual registration. 

Before you begin 

- You have at least one MCP Gateway to add the server to. 
- You have the Capability Manager permission. 
- You have the credentials ready for any server that requires authentication, for example, a bearer token or an API key. Some servers do not require credentials (for example, open servers or servers using OAuth). The wizard skips the credentials step for these servers. 

The registry is accessed in context. Navigate to it from the Browse Registry action on the MCP Hub dashboard or from a gateway's MCP Servers tab. 

## Browsing the MCP Registry 

You can open the registry in two ways, depending on whether you want to browse the entire catalog or add a server to a specific gateway. 

Procedure 
- In TIBCO Control Plane, open MCP Hub . 
- Open the registry in one of these ways: 

- To browse the full catalog, in the Your Gateways section click Browse Registry . The MCP Server Registry page opens. 
- To add a server to a specific gateway, open that gateway, select the MCP Servers tab, and click Browse Registry . The Browse MCP Registry dialog opens with that gateway pre-selected for the add action. 

- Browse the TIBCO Platform and Custom sections. Each server displays a card with its name, provider, description, category, and authentication type. It also indicates if you have already added the server to any of your gateways. 
- (Full registry page only) Narrow the list: 

- Type in the Search by name, namespace, tag... box to filter by text. 
- Use the category filter to show a single category. 
- Use the authentication filter to show only servers with a given authentication type, for example, Bearer , OAuth 2.0 DCR , or None . 

Result 
The registry displays the servers that match your filters. Each card indicates whether the server is already added, for example, Added on 2 DPs , or Not added . It also provides an Add action to add the server to a gateway. 

## Adding a Server from the Registry to a Gateway 

Use the Add action on a registry card to add a pre-defined server to one or more gateways. 

Procedure 
- On the server's card, click Add . The Add wizard opens. It shows your progress as Step 1 of 2 or Step 1 of 3 . A credentials step appears only when the server requires credentials. 
- On the Select Gateway step, choose the gateway or gateways to add the server to. A gateway that already has this server is marked Already added and you cannot select it again. If you opened the wizard from a gateway's MCP Servers tab, that gateway is pre-selected. Click Change to select a different gateway or to add more. Click Next . 
- On the Configure Credentials step, enter the variables required to connect to the server. Required fields are marked with an asterisk. Secret values are masked. If you want to supply the credentials later, click Configure later . Otherwise, click Next . 

- This step appears only for servers that require credentials. When you add to more than one gateway, the credentials you enter apply to all selected gateways. 

- On the Review and Add step, review the summary. This includes the server Name , Version , Transport , Auth , and the target Data planes . The server is added to the gateway's configuration but does not become live until you push the change. 
- Click Add to the selected gateways. 

Result 
MCP Hub adds the server configuration to each selected gateway. 

The server is now staged on the gateway but is not yet live. To make its tools callable, open the gateway and push the change. 

Note: If a registry entry is marked as deprecated, the wizard displays a warning. You must click Continue anyway before you can proceed. Deprecated entries are still installable but are no longer recommended.


## Creating Tools from OpenAPI and WSDL Specifications

MCP Hub turns an existing web service into Model Context Protocol (MCP) tools. You do not need to write an MCP server for this process. From a REST service's OpenAPI (Swagger) specification, or a SOAP service's WSDL document, MCP Hub generates ready-to-use tools. A gateway exposes these tools to client applications. 

These generated tools are virtual tools . MCP Hub creates and manages these tools directly. This differs from tools a gateway auto-discovers from an upstream MCP server. You create and manage virtual tools on the Virtual Tools tab of a gateway. Tools imported from an OpenAPI specification are REST tools that MCP Hub owns and pushes to the gateway when you sync. Tools imported from a WSDL document are SOAP tools created on the gateway itself, then shown back in MCP Hub. Once on the gateway, both kinds federate, and you govern and call them like any other tool. 

Before you begin 

- You have a gateway that is online . You create tools on a specific gateway, so it must already be deployed or connected. 
- You have the Capability Manager permission. 
- You have your specification ready in one of the supported forms: 

- OpenAPI : a URL to an OpenAPI 2.0 or 3.x document (for example, a swagger.json URL), or the specification's JSON to paste directly. 
- WSDL : a WSDL URL, the WSDL XML to paste, or a .zip bundle containing the WSDL and its relative schema imports. 

- You have any credentials that the source requires. If the specification or the backend service is protected, you supply the credentials during import. 

Note: 
MCP Hub fetches the specification through the gateway. You must ensure that the provided URL is accessible from the gateway's data Plane network, not your browser. For SOAP services, this accessibility allows you to re-base non-routable host addresses embedded in the WSDL. Refer to the WSDL configuration procedure for details. 

## Creating Tools from an OpenAPI Specification 

Use the Import OpenAPI action to generate one REST tool per operation in an OpenAPI 2.0 or 3.x specification. 

Procedure 
- In MCP Hub, open the gateway you want to add tools to. Then, select the Virtual Tools tab. 

- Click Import OpenAPI . The Import from Swagger drawer opens at the Spec step. 

- Provide the specification in one of two ways: 

- In Swagger/OpenAPI URL , enter the URL of the OpenAPI document. 
- Paste the document into Spec JSON . 

- (Optional) If the specification or the API requires authentication, under Auth (for target API) select Bearer , Basic , or API key . Then, enter the credential. MCP Hub uses this credential to fetch the specification and applies it to each tool it creates, so the tools call the API. 

- (Optional) In Tool name prefix , enter a prefix. Generated tool names take the form {prefix}-{operationId} , which keeps tool names from different services distinct. 

- Click Parse and Preview . MCP Hub fetches and parses the specification through the gateway. It moves to the Endpoints step, listing the operations it found. 

- Choose which endpoints to import. Use Select all or Clear , or toggle individual rows. Each row shows the HTTP method, the path, and the tool name that will be created. 

- Click Import (the button shows the number of selected tools, for example, Import 8 tools ). 

Result 
MCP Hub creates one REST virtual tool for each selected endpoint. The new tools appear in the Virtual Tools list, where you can filter by Swagger to see them. 

MCP Hub manages these tools. To make them live on the gateway so client applications call them, push them to the gateway. 

Note: If every selected endpoint exists as a tool, MCP Hub reports that no new tools were imported. If none could be created, the drawer stays open and shows the errors. You can correct the specification or endpoints and try again. 

## Creating Tools from a WSDL Specification 

Use the Import WSDL action to generate one SOAP tool per operation in a WSDL document. 

Procedure 
- In MCP Hub, open the gateway. Select the Virtual Tools tab. Then, click Import WSDL . The Import from WSDL drawer opens at the Source step. 

- Choose where the WSDL comes from: 

- Fetch from URL : enter the WSDL URL . The gateway fetches this URL from inside the Data Plane network. 
- Paste XML : paste the WSDL document into the WSDL body (XML) . 
- Upload .zip : select a .zip bundle containing the entry WSDL and its relative schema imports. The gateway resolves the imports from the extracted files. 

- (Optional) If the WSDL or the SOAP service requires authentication, set Auth (for the WSDL fetch & SOAP backend) to Basic . Then, enter the Username and Password . 

- Click Scan addresses . MCP Hub fetches the WSDL through the gateway. It lists the host addresses embedded into it, including the schema imports and the SOAP endpoints. 

- If any address is flagged as non-routable, override it before you continue. Some SOAP services, especially those generated by TIBCO BusinessWorks, embed non-routable hosts (such as 0.0.0.0 or localhost ) into the document. The gateway cannot reach these. Choose an override mode: 

- Single host : replace the host on every address while keeping the baked ports. Select a Scheme and enter the Host . Use this when you reach the service through a single in-cluster address. 
- Per-address : give each baked address its own full base URL. Use this when you reach the service through a public ingress that routes each address to a different path. 

- Click Parse and Preview . MCP Hub applies your overrides and parses the WSDL through the gateway. It moves to the Configure step. 

- On the Configure step: 

- Enter a Service name (lowercase letters and hyphens). This identifies the service on the gateway. 
- Select the SOAP version , either SOAP 1.1 or SOAP 1.2 . 
- (Optional) If the WSDL's SOAP endpoint is not reachable and no address override already covers it, enter an Endpoint override . This is the real service URL, so you can invoke the resulting tools. 

- Under Discovered operations , select the operations to create tools from. Use Select all or Clear , or toggle individual operations. 

- Click Register WSDL Service (the button shows the number of selected operations). 

Result 
MCP Hub registers the service on the gateway. It creates one SOAP tool per selected operation and confirms with a notification ( WSDL service registered ). The tools appear in the Virtual Tools list grouped under the service name. Filter by WSDL to see them. 

Unlike REST tools imported from OpenAPI, WSDL tools are created on the gateway itself. They are already present on the gateway. A sync refreshes the MCP Hub view of them. 

## (Optional) Verifying and Next Steps 

Follow these steps to verify and complete the setup: 

Procedure 
- On the Virtual Tools tab, confirm that the new tools appear. Filter by Swagger or WSDL to narrow the list to the tools you created. Then, select a tool to review its details. 
- For tools imported from an OpenAPI specification, push them to the gateway so they federate and are callable. See Registering an MCP Server and Pushing to a Gateway . 
- Expose a curated set of these tools to client applications by adding them to a Virtual Server. See Composing Virtual Servers . 
- Apply governance to the tools, for example, rate limiting or content filtering, by setting up plugins and policies. See Setting Up Plugins and Governance Policies .
