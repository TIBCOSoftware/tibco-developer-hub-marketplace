# Developer Hub: TIBCO Software Catalog (Part 7)

## Github Actions Plugin (CI/CD)

# GitHub Actions Plugin (CI/CD) 

The GitHub actions plugin is installed into the TIBCO Developer Hub by default. You can view the GitHub actions on the catalog detail page by integrating the GitHub actions plugin. Refer to Plugin Doc to learn more about GitHub actions plugin. 

In the Software Catalog table, if the entity type is a component, and the component type is service or website, then the CI/CD tab shows on the catalog detail page of that component. 

The tab shows a list of GitHub Actions and their respective data. 

To view the details regarding the GitHub Action, click the link in the messages column. 

## Configure Github Actions Plugin 

Follow the steps in the GitHub Oauth Apps section to add the GitHub authentication. 

In the entity YAML file of the component, add the below configuration under annotations. 
metadata:
name: 'car-analyzer-demo'
description: 'Car Analytical Report'
annotations:
github.com/project-slug: TIBCO-Hub-Backstage/github-actions-demo 
Note: Refer to GitHub Docs to learn about OAuth app access restrictions to Unrestrict OAuth apps.


## MCP Catalog

The MCP Catalog is a dedicated registry in TIBCO Developer Hub that lists the Model Context Protocol (MCP) servers available to your organization. You can browse registered servers, review their exposed tools, resources, and prompts, and register new servers. 

The MCP Catalog lists MCP servers that your teams register in the
software catalog. It is different from the MCP server that TIBCO Developer Hub
itself can expose to MCP-compatible clients. To enable and fine-tune the Developer
Hub MCP server, see Configuring TIBCO Developer Hub MCP Server . 

## Opening the MCP Catalog 

You see the MCP Catalog in the left side navigation only when you enable Advanced navigation mode. This mode is a per-user preference, and it is off by default. 

Use the following steps to open the MCP Catalog: 

- In the TIBCO Developer Hub, select Settings from the left side navigation. 

- Turn on the Advanced navigation mode toggle in the Appearance card. 

- In the left side navigation, select MCP Catalog . 

The MCP Catalog page opens and shows all MCP servers currently registered in the catalog. 

## MCP Catalog Page 

The MCP Catalog page presents the MCP Server Registry. This registry includes MCP definitions across your platforms, along with the resources, tools, and prompts each server offers. 

At the top of the page, a row of summary pills shows totals across all listed servers: 

Pill Description 

servers The number of MCP servers registered in the catalog. 

tools The total tools declared across all listed servers. 

resources The total resources declared across all listed servers. 

prompts The total prompts declared across all listed servers. 

Below the summary, the MCP Servers / Definitions table lists each server. You can narrow the list using the Owner, Lifecycle, and Tag filters on the left. The table includes the following columns: 

Column Description 

Name The MCP server entity name. This links to its detail page. 

System The system the server belongs to. 

Owner The group or user that owns the server. 

Lifecycle The lifecycle stage, for example, experimental, production, or deprecated. 

Connections The number of transport connections declared in spec.remotes. 

Tools The number of tools the server declares. 

Resources The number of resources the server declares. 

Prompts The number of prompts the server declares. 

Tags The catalog tags applied to the server. 

## Adding MCP Servers to the Catalog 

You can add MCP servers to the catalog in two ways from the MCP Catalog page. 

Import MCP Definition 

Use Import MCP Definition to connect to a running MCP server and automatically discover its capabilities. This registers the server without manual catalog entity creation. Selecting this action opens the Import MCP Definition template, which performs the following steps: 

- It connects to the MCP server URL you provide and introspects its tools, resources, and prompts. 

- It generates an API entity (spec.type: mcp-server) and a definition file capturing the discovered capabilities. 

- It commits both files to a new or an existing GitHub repository. 

- It registers the resulting catalog-info.yaml so the server appears in the MCP Catalog. 

Provide the following details in the template: 

- MCP server: The catalog Name, Display title, Description, MCP server URL, Transport, Lifecycle, Tags, and Owner. 

- Streamable HTTP (streamable-http): The default and current MCP specification transport. 

- Server-Sent Events (sse): For older servers that expose the legacy HTTP transport. 

- Transport: The endpoint transport. Two options are supported: 

The local stdio transport is not offered because the import flow is built around a reachable endpoint URL. 

- Authentication (optional): Leave this blank for public servers. You can provide a Bearer token (sent as Authorization: Bearer <token>) or Custom headers for non-bearer authentication, such as an API key. 

- Destination: Choose to Create a new GitHub repository or Use an existing GitHub repository. Set the target folder and file names for the catalog entity and definition files. 

When the flow completes, it links to the newly registered server in the catalog and its repository. 

Register MCP Server 

If an MCP server is already described by a catalog-info.yaml in a Git repository, use Register MCP Server . This action registers that existing file directly. It opens the standard Register an existing component flow. Point it at the URL of a catalog-info.yaml that defines an API entity with spec.type: mcp-server. This adds the server to the MCP Catalog. 

CP MCP Hub 

When a CP MCP Hub is configured for your environment, an additional CP MCP Hub button appears on the MCP Catalog page. It opens the configured Control Plane MCP Hub in a new tab. 

Viewing an MCP Server 

Select a server in the table to open its detail page. MCP server entities render a dedicated layout with two tabs: 

- Overview: The standard entity overview. This includes an MCP connections card that lists the transport connections declared in spec.remotes. 

- MCP Details: The tools, resources, and prompts the server offers. 

On the MCP Details tab, you see the capabilities declared in the entity YAML (under spec.definition) by default. This view does not require a network call. To see the server's real-time capabilities, perform the following steps: 

- Select Fetch live . The Developer Hub introspects the server's remotes through the MCP introspection backend. 

- If the server requires authentication, paste the token into the Authorization token field. Then, select Authorize. The system sends the token to the MCP server for the request, and it does not store it. 

- Select Show declared to return to the capabilities declared in the YAML. 

If the server cannot be reached, the tab shows an "Unable to reach the MCP server" state. The declared capabilities remain visible. 

Modeling an MCP Server Entity 

An MCP server is a Backstage API entity (Backstage 1.51.0+). It has the structured subtype spec.type: mcp-server. Its transport connections appear under spec.remotes, and the tools, resources, and prompts it offers are declared under spec.definition. For example: 
apiVersion: backstage.io/v1alpha1
kind: API
metadata:
name: example-mcp-server
title: Example MCP Server
description: A working sample MCP server.
tags:
- mcp
- ai
spec:
type: mcp-server
lifecycle: production
owner: group:default/mcp-admins
remotes:
- type: streamable-http
url: https://host/mcp
definition:
tools:
- name: echo
description: Echoes back the message you send.
resources:
- uri: docs://readme
name: Demo README
mimeType: text/markdown
description: A static document exposed by the server.
prompts:
- name: summarize
description: Produces a prompt that asks the model to summarize text. 
The declared capabilities under spec.definition are the default, always-available source of truth. The MCP Details tab shows them without a network call. The MCP Catalog list page counts them in the summary pills and table columns. 

You can supply spec.definition in one of three ways: 

- Inline: An object directly under spec.definition , as shown in the example. 

- From a YAML file: $text: ./definition.yaml . 

- From a JSON file: $text: ./definition.json . 

The catalog $text placeholder inlines the referenced file's raw content. The MCP Details tab parses this content as YAML or JSON. 

Note: The $text placeholder resolves its target through the catalog UrlReader. The UrlReader cannot read local files. Reference an external definition file with $text only when the entity is loaded from a type: url location, for example, from GitHub. For entities loaded from a local type: file location, use an inline spec.definition object instead. The Import MCP Definition flow handles this automatically by committing both files to Git and registering from the resulting URL. 

## Configuring the CP MCP Hub Button 

The optional CP MCP Hub button on the MCP Catalog page is controlled by the tibco.mcpHub block in the app configuration. When tibco.mcpHub is configured and not disabled, the button links to baseUrl + path. If baseUrl is not set, it falls back to the configured cpLink. The button is hidden if tibco.mcpHub is not configured, or if enabled is set to false. 
tibco:
mcpHub:
enabled: true
baseUrl: 'https://control-plane.domain.com'
path: '/mcp-hub'
