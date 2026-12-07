# TIBCO Platform Skill Library

A library of **skills for AI agents** that work with **TIBCO Platform**. Install the skills into your
project (or your user profile), point them at your Control Plane, and your AI agent — GitHub Copilot,
Claude Code, OpenAI Codex, Cursor, Gemini CLI, Windsurf or any other — can inspect, provision,
upgrade, observe, troubleshoot and tear down data planes and capabilities. It can also answer
product questions from the official TIBCO Platform documentation, with citations.

The skills reach the platform through all three of its programmatic interfaces:

- the **TIBCO Platform MCP servers** — Control Plane, Observability, Flogo and BusinessWorks,
- the **TIBCO Platform REST API** — for operations no MCP tool covers (upgrades, EMS/ActiveSpaces
  provisioning, licences, cleanup commands),
- the **`tibcop` CLI** — for registering data planes and scripted flows,

plus `kubectl`/`helm` for the data-plane cluster when you have access to it.

## What is a skill?

A **skill** is a folder with a `SKILL.md` runbook (and any scripts or references it needs) that
follows the open [Agent Skills](https://agentskills.io) format. The `SKILL.md` front matter says
*when* the skill applies; the body gives the agent the key facts, the step-by-step workflow, the
safety checks and the known failure modes. Agents that support Agent Skills load a skill
automatically when your request matches its description; with other agents you point them at the
file (see [Using with your AI tool](ai-tools.md)).

Instead of every engineer re-explaining TIBCO Platform's API shapes, ordering rules and gotchas to
their agent, the knowledge is written once, reviewed, and reused.

## Skills in this library

| Skill | What it does | Changes things? | Needs |
|-------|--------------|:---:|-------|
| [Connect](skills/tibco-platform-connect.md) `tibco-platform-connect` | Sets up and tests access: MCP servers, REST API, `tibcop` CLI, kubectl. Ships the helpers every other skill uses, and writes the MCP configuration for your AI tool. | no | token |
| [Platform overview](skills/tibco-platform-overview.md) `tibco-platform-overview` | **Start here.** Read-only snapshot of data planes, capabilities, health, resource instances and available versions; routes you to the right skill. | no | token |
| [Platform documentation](skills/tibco-platform-docs.md) `tibco-platform-docs` | Answers concept, configuration and CLI questions from the TIBCO Control Plane 1.22.0 documentation (161 chapters, loaded on demand), with links to docs.tibco.com. | no | — |
| [Provision](skills/tibco-provision.md) `tibco-provision` | Registers a Kubernetes data plane, creates storage/ingress resource instances, provisions Flogo, BW6, BW5, TIBCO Developer Hub, EMS and ActiveSpaces capabilities. | **yes** | token, CLI*, cluster* |
| [Upgrade](skills/tibco-upgrade.md) `tibco-upgrade` | Upgrades data-plane infrastructure and capability instances in the required order and verifies the result. | **yes** | token, cluster* |
| [Teardown](skills/tibco-teardown.md) `tibco-teardown` | Removes one confirmed data plane: apps, builds, capabilities, unregistration and cluster cleanup. | **yes** | token, CLI, cluster* |
| [Observability](skills/tibco-observability.md) `tibco-observability` | Application health, metrics, threshold violations, charts and dashboards through the Observability MCP server. | no | token |
| [Kubernetes inspect](skills/tibco-kubernetes-inspect.md) `tibco-kubernetes-inspect` | Shows what really runs in the data-plane cluster — pods, events, PVCs, nodes, ingress. | no | cluster |
| [Root cause analysis](skills/tibco-root-cause-analysis.md) `tibco-root-cause-analysis` | Finds the root cause of a failure (404/502/503, red data plane, crash loop, DNS/TLS, stuck provisioning), proves it and writes an RCA report. Includes a catalogue of known failure patterns. | no | token, cluster* |
| [Deploy on-prem](skills/tibco-deploy-on-prem.md) `tibco-deploy-on-prem` | Installs a self-hosted TIBCO Platform (Control Plane + data plane) on a Kubernetes cluster you own, using the public TIBCO platform provisioner. | **yes** | cluster, licence |

\* only for some steps — the skill asks whether you have that access and adapts.
**token** = a Control Plane OAuth access token; **CLI** = a logged-in `tibcop` profile;
**cluster** = `kubectl` access to the data-plane cluster. See [Connecting](connecting.md).

## Works with any AI tool

Nothing in the library is tied to one vendor:

- **Skills** use the open Agent Skills format, read natively by GitHub Copilot, Claude Code, OpenAI
  Codex, Cursor and Gemini CLI. `install.sh` puts them in the folders each tool scans.
- **`AGENTS.md`** carries the library-wide rules for agents that read it (Copilot, Codex, Cursor,
  Windsurf, …); `CLAUDE.md` and `GEMINI.md` point to it.
- **MCP is optional.** If your tool can connect to remote MCP servers, one command writes the
  configuration for it. If it cannot, the skills call the same MCP tools through a small
  dependency-free helper (`tp_mcp`), so they behave the same either way.
- **Helpers need only Python 3 and bash/zsh** — macOS, Linux, or WSL/Git Bash on Windows.

## Safety model

- **Read-only first.** Every mutating skill confirms the exact target — Control Plane host, data
  plane, kubectl context — before it changes anything, and touches only what you confirmed.
- **Secrets never reach the chat.** The token lives in an env file or your shell; the helpers never
  print it, and the skills never ask you to paste it. Commands returned by the Control Plane that
  embed registry credentials are executed, not echoed.
- **Destructive operations are explicit.** Teardown handles one data plane at a time, fetches the
  cleanup commands read-only first, and verifies the result instead of trusting exit codes.
- **Least privilege.** The token has your Control Plane permissions; use a token with only the
  roles you need (for example, a read-only user for overview, observability and RCA).

## Get started

1. [Install the skills](getting-started.md#2-install-the-skills) — one command.
2. [Connect them to your Control Plane](getting-started.md#3-connect-to-your-control-plane) — enable
   the MCP servers, generate a token, fill in `tibco-platform.env`.
3. Ask your agent for an overview. More in [Example prompts](example-prompts.md).

  !!! note "Prompt"
      ```
      Give me an overview of my TIBCO Platform.
      ```

## Source code

The skills, `AGENTS.md`, `install.sh` and the configuration templates are on GitHub:

**[TIBCOSoftware/tibco-developer-hub-marketplace › platform/platform-skill-library](https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/platform-skill-library)**

!!! info "Supported releases"
    The skills target **TIBCO Control Plane 1.22**. Most of them work with earlier releases; where an
    API changed, the skill says so. The API specifications for each release are in the
    [Platform APIs](https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis)
    marketplace entry.
