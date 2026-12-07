# TIBCO MCP Hub (Part 7)

## Testing MCP tools

When a tool is available on a gateway, you can run it from the console with the Try it sandbox. This sandbox is a small test harness in the tool's detail panel. You use it to confirm the tool works and inspect the result it returns, without writing any client code. 

You can test two kinds of tools. The Try it flow is the same for both. A federated tool comes from an MCP server that you register and push to the gateway. You test it from the gateway's MCP Servers tab. A Virtual Tool is a tool you author in MCP Hub from a REST endpoint or a specification. You test it from the gateway's Virtual Tools tab. 

Every test runs through the MCP Gateway. This is a real invocation of the tool, exactly as a client application calls it. MCP Hub never calls the tool's endpoint directly. The gateway must be online , and the call can have real side effects on the backend system. 

Before you begin 

- Ensure that the gateway hosting the tool is online. A test runs through the gateway, not from MCP Hub. The gateway must be reachable. An offline gateway cannot run a tool. 
- Ensure that the tool you want to test is available on the gateway: 

- For a federated tool, register the MCP server that provides it and push it to the gateway. This discovers its tools. 
- For a Virtual Tool, author the tool on the Virtual Tools tab. On a gateway that supports it, you can test a Virtual Tool before you push it. On an older gateway, push the tool first. 

- Ensure that you have access to the gateway in MCP Hub. The tools you can test are those already present on the gateway. This requires the Capability Manager permission to register or create. A test call then runs through the gateway under your Control Plane identity. 
- A test is a real call. The tool changes data in the backend system if it performs a POST or DELETE operation, for example. Running it from Try it performs that change. Prefer read-only operations, or safe test inputs , when you experiment. 

## Testing a Tool 

Use the Try it sandbox in a tool's detail panel to run the tool and inspect its result. The test runs through the MCP Gateway. MCP Hub never calls the endpoint directly, so the gateway must be online . 

Procedure 
- In TIBCO Control Plane, open MCP Hub. Then open the gateway that hosts the tool. 

- Open the detail panel for the kind of tool you want to test: 

- Federated tool : Select the MCP Servers tab. Find the server that provides the tool, and click Tools details . Then select the tool. Federated tools are read-only in MCP Hub. The gateway owns them. 

- Virtual Tool : Select the Virtual Tools tab. Then select the tool in the list. Its detail panel opens. 

- In the detail panel, locate the Try it section. A note indicates that the call is Executed through a gateway proxy. The Arguments editor is pre-filled with a JSON template derived from the tool's input schema . 

- In the Arguments editor, enter valid JSON for the call. If the JSON is not valid, MCP Hub reports the error. It does not send the call. 

- Click Execute . The status next to Result changes from idle to executing… . It then changes to done or error when the call completes. 

Result 
The Result pane shows the response the gateway returned from the tool. It also shows an error message if the call failed. The call runs through the gateway. A successful result confirms that the tool is reachable and callable end to end. This is the same path that a client application uses. 

Note: 
You can test a Virtual Tool before pushing it to the gateway. If the gateway is an older version that does not support testing an unpushed tool, MCP Hub prompts you to push the tool to the gateway first, or to upgrade the gateway. 

## Verifying and Next Steps 

Procedure 
- Confirm that the Result pane shows the expected response and that the status is done . 
- If the call returned an error, check the Arguments against the tool's Input schema . Confirm that the gateway is online . For a Virtual Tool , confirm that it has been pushed if the gateway requires it. Then run the test again. 
- Expose the tool to client applications by adding it to a Virtual Server . Issue an access token for the client to call it. See Composing Virtual Servers and Managing Gateway Access Tokens .


## Managing Prompts and Resources

Model Context Protocol (MCP) exposes three types of primitives: tools, prompts , and resources . A prompt is a user-controlled message template that a client selects and populates before sending it to a model. A resource is application-controlled content that a client reads by URI. Resources can be either static (a concrete URI) or templated (a URI with a slot the client fills in at read time). Along with tools, prompts and resources are the building blocks a gateway exposes to MCP clients. 

On a gateway's detail page in MCP Hub, the Prompts and Resources tabs serve as catalogs for these two primitives. Each tab lists what the gateway currently carries, including entries discovered from a registered MCP server and entries you author directly in MCP Hub. These tabs allow you to inspect an entry's details, author new Hub-owned entries, edit or delete them, and see which Virtual Servers expose each one. The tab label shows a live count, and stat cards at the top of each tab summarize the catalog. 

Prompts and resources are exposed to clients and governed by composing them into a Virtual Server. A plugin bound to that Virtual Server then governs its prompts and resources. 

Before you begin 

- You have a gateway that is deployed or connected. 
- You have the Capability Manager permission. Creating, editing, and deleting prompts and resources are write actions. Without this permission, these actions are disabled, and a tooltip explains that you do not have permission to perform the action. Browsing the catalog remains available. 

Note: 
A prompt or resource can be discovered (advertised by a registered MCP server and pulled into the catalog) or authored in MCP Hub . Use Refresh on either tab to reload the catalog from the gateway and retrieve the latest discovered entries. 

Note: 
An entry's Active / Inactive state is controlled by the gateway, so it is displayed as read-only in the detail pane and cannot be set from the author form. 

## Managing Prompts 

The Prompts tab lists the message templates the gateway exposes. Use it to browse the prompt catalog, inspect a prompt's template and arguments, and author, edit, or delete Hub-owned prompts. 

Procedure 
- On the gateway's detail page, click the Prompts tab. The catalog opens with stat cards for Prompts (the total) and Active . 

- Browse the catalog. Type in the Filter prompts box to search by name. Use the All and Active filter chips to narrow the list. Each row displays the prompt's name and description, the number of arguments it accepts, and an inactive badge when the gateway reports the prompt as not active. 

- Select a prompt to view its details in the right pane: 

- The MCP protocol name is the exact name an MCP client uses to select the prompt. Use the copy button to copy it. 
- The Template , and an Arguments table listing each argument's name, description, and whether it is required. 
- Used by lists the Virtual Servers that expose this prompt. 

Note: 
Arguments round-trip as a flat name / description / required list. Richer JSON-Schema constraints (types, enumerations, defaults) are not synchronized. 

- To author a new prompt, click New prompt and complete the form in the drawer: 

- Enter a Name (letters, numbers, hyphen, and underscore only). This is the stable identifier a Virtual Server references. 
- Optionally enter a Description . 
- Enter the Template . Use {{variable}} placeholders for each argument. If the template references a variable that you have not declared as an argument, an inline warning appears, and you cannot save until you add the argument or remove the placeholder. 
- Under Arguments , click Add argument for each argument, and set its name, description, and whether it is required . 
- Click Create prompt . 

- To change a prompt, select it and click Edit . Update the template, arguments, or description, and then click Save changes . 

- To remove a prompt, select it and click Delete , then confirm. The confirmation notes any Virtual Servers that currently expose the prompt, as deleting it detaches it from them. 

- Click Refresh at any time to reload the catalog from the gateway. 

Result 
The prompt appears in the list (or is updated or removed), and the count on the Prompts tab reflects the change. To make a prompt available to clients, compose it into a Virtual Server. Catalog changes become effective on the running gateway after the gateway is next synchronized. 

## Managing Resources 

The Resources tab lists the addressable content that the gateway exposes. Use it to browse the resource catalog, inspect a resource's URI and metadata, and author, edit, or delete Hub-owned resources. 

Procedure 
- On the gateway's detail page, click the Resources tab. The catalog opens with stat cards for Resources (the total), Static , Templated , and Active . 

- Browse the catalog. Type in the Filter resources box to search by name. Use the All , Static , and Templated filter chips to narrow the list. Each row displays the resource's name, its address (a URI, or the URI template for a templated resource), and a static or templated badge. 

- Select a resource to view its details in the right pane: 

- The URI is the canonical identifier that a client reads by. Use the copy button to copy it. 
- For a templated resource, the URI template (an RFC 6570 template whose {slot} the client expands to a concrete URI before reading). 
- Metadata : the MIME type , Size , and State . 
- A Content preview (or Shape preview for a templated resource). 
- Used by lists the Virtual Servers that expose this resource. 

- To author a new resource, click New resource and complete the form in the drawer: 

- Enter a Name . 
- Enter a URI . A URI is required even for a templated resource. 
- Optionally enter a URI template for a templated resource. 
- Optionally set the MIME type . Pick a common gateway-accepted type from the list or type your own. 
- Optionally enter a Description and Content . 
- Click Create Resource . 

- To change a resource, select it and click Edit . Update its metadata or content, and then click Save changes . 

- To remove a resource, select it and click Delete , then confirm. The confirmation notes any Virtual Servers that currently expose the resource, as deleting it detaches it from them. 

- Click Refresh at any time to reload the catalog from the gateway. 

Result 
The resource appears in the list (or is updated or removed), and the count on the Resources tab reflects the change. To make a resource available to clients, compose it into a Virtual Server. Catalog changes become effective on the running gateway after the gateway is next synchronized. 

## Optional: Exposing and Governing Prompts and Resources 

A prompt or resource in the catalog is not exposed to clients on its own. You expose it by adding it to a Virtual Server. The Used by section in each detail pane shows which Virtual Servers currently expose the selected entry. When the gateway is not yet in sync, an entry's associations may not yet be effective on the gateway; push the gateway's staged changes to apply them. 

Governance is applied at the Virtual Server level: a plugin bound to a Virtual Server governs the prompts and resources that Virtual Server exposes. Governance is not configured per individual prompt or resource. For more information, see "Composing Virtual Servers" and "Setting up plugins and governance policies."


## Plugins and Governance

Subtopics
