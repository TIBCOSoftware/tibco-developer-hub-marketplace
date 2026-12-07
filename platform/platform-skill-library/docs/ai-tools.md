# Using with your AI tool

The library works with any AI agent that can read files and run shell commands. Tools that support
[Agent Skills](https://agentskills.io) load the right skill automatically; tools that can connect to
MCP servers can call the TIBCO Platform MCP servers natively. Neither is required — the skills fall
back to plain files and the `tp_mcp` / `tp_api` helpers.

## At a glance

| AI tool | Skills folder (project · user) | Reads | MCP config (`mcp_config.py --tool …`) |
|---------|--------------------------------|-------|-------------------------------------|
| GitHub Copilot CLI | `.github/skills`, `.agents/skills`, `.claude/skills` · `~/.copilot/skills`, `~/.agents/skills` | `AGENTS.md` | `copilot` → `.mcp.json` (`--global`: `~/.copilot/mcp-config.json`) |
| VS Code (GitHub Copilot) | same project folders as Copilot CLI | `AGENTS.md` | `copilot` → `.mcp.json`; `vscode` → `.vscode/mcp.json` (prompts for the token) |
| Claude Code | `.claude/skills` · `~/.claude/skills` | `CLAUDE.md` | `claude` → `.mcp.json` (shipped) |
| OpenAI Codex (CLI, IDE) | `.agents/skills` · `~/.agents/skills` | `AGENTS.md` | `codex` → `~/.codex/config.toml` |
| Cursor | `.agents/skills` · `~/.agents/skills` | `AGENTS.md` | `cursor` → `.cursor/mcp.json` (`--global`: `~/.cursor/mcp.json`) |
| Gemini CLI | `.agents/skills` or `.gemini/skills` · `~/.agents/skills` | `GEMINI.md` | `gemini` → `.gemini/settings.json` (`--global`: `~/.gemini/settings.json`) |
| Windsurf | see [Windsurf](#windsurf) | `AGENTS.md` | `windsurf` → `~/.codeium/windsurf/mcp_config.json` |
| Any stdio-only MCP client | — | — | `stdio` (bridge via `npx mcp-remote`) |
| Chat-only assistants | — | attached files | — |

`install.sh` with the default `--for agents,claude` covers every row with a skills folder.

!!! info "The token and your AI tool"
    The generated MCP configurations reference the token as the environment variable
    `PLATFORM_TOKEN`; they never contain it. Start the tool from an environment where the variable is
    exported:

    ```bash
    source .agents/skills/tibco-platform-connect/scripts/preflight.sh   # exports PLATFORM_BASE_URL and PLATFORM_TOKEN
    copilot        # or: claude, codex, gemini, cursor ., code .
    ```

    Alternatively export both variables in your shell profile. Restart the tool after changing its
    MCP configuration. If the native tools are not available, the skills still work through `tp_mcp`.

!!! tip "Installed somewhere else?"
    In the commands below, replace `.agents/skills` with the folder you installed into.

## GitHub Copilot CLI

1. Install into a project (`./install.sh --project …`) or for your user (`./install.sh --user`).
   Copilot discovers skills in `.github/skills/`, `.agents/skills/` and `.claude/skills/`, and in
   `~/.copilot/skills/` and `~/.agents/skills/`. Check with `/skills`.
2. Connect the MCP servers (optional):

  !!! note "Connect the MCP servers"
      ```bash
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool copilot --write            # this project
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool copilot --write --global   # every project
      ```

3. Start with `source .agents/skills/tibco-platform-connect/scripts/preflight.sh && copilot` and check the servers with `/mcp`.

!!! info "Instructions and MCP configuration"
    `AGENTS.md` in the project is loaded as custom instructions. Copilot CLI does not read
    `.vscode/mcp.json`.

## VS Code with GitHub Copilot

The project skill folders are the same as for Copilot CLI. For MCP, use either:

- `--tool copilot` → workspace-root `.mcp.json`, shared with Copilot CLI. Start VS Code from a
  terminal after `source .agents/skills/tibco-platform-connect/scripts/preflight.sh` (`code .`) so it sees `PLATFORM_TOKEN`.
- `--tool vscode` → `.vscode/mcp.json`. VS Code prompts for the token once and keeps it in its
  secret storage, so no environment variable is needed — convenient when VS Code is started from the
  dock or start menu.

Then open **Chat: Open Customizations › MCP Servers** to start and trust the servers.

## Claude Code

1. Install with `--for claude` (or the default). Skills go to `.claude/skills/` or
   `~/.claude/skills/`; Claude Code picks them up automatically, or run one directly, e.g.
   `/tibco-platform-overview`.
2. The installer copies `.mcp.json`, which defines all four servers using `${PLATFORM_BASE_URL}` and
   `${PLATFORM_TOKEN}`. If your project already had an `.mcp.json`, merge the servers in with
   `mcp_config.py --tool claude --write`.
3. Start with `source .claude/skills/tibco-platform-connect/scripts/preflight.sh && claude`, approve
   the project MCP servers when asked, and check them with `/mcp`.

`CLAUDE.md` points Claude Code at `AGENTS.md`.

## OpenAI Codex

1. Install with `--for agents` (or the default). Codex discovers skills in `.agents/skills/` from the
   current folder up to the repository root, and in `~/.agents/skills/`. It reads `AGENTS.md`
   natively.
2. Connect the MCP servers (written to your user configuration `~/.codex/config.toml`, using
   `bearer_token_env_var = "PLATFORM_TOKEN"`):

  !!! note "Connect the MCP servers"
      ```bash
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool codex --write
      ```

3. Start with `source .agents/skills/tibco-platform-connect/scripts/preflight.sh && codex`.

!!! warning "Codex runs commands in a sandbox"
    It does so by default. Network access to the Control Plane, the cluster and docs.tibco.com may
    need to be allowed — approve the command when asked, or adjust your sandbox settings.

## Cursor

1. Install with `--for agents` (or the default) — Cursor reads skills from `.agents/skills/` and
   instructions from `AGENTS.md`.
2. Connect the MCP servers:

  !!! note "Connect the MCP servers"
      ```bash
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool cursor --write            # .cursor/mcp.json
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool cursor --write --global   # ~/.cursor/mcp.json
      ```

3. The configuration uses `${env:PLATFORM_TOKEN}`. Start Cursor from a terminal after
   `source .agents/skills/tibco-platform-connect/scripts/preflight.sh` (`cursor .`), or export the variable in your shell profile. Enable the
   servers under **Settings › MCP**.

## Gemini CLI

1. Install with `--for agents` (or the default). Gemini CLI discovers skills in `.agents/skills/`
   (or `.gemini/skills/`) and `~/.agents/skills/`; check with `/skills list`. The shipped `GEMINI.md`
   points it at `AGENTS.md`.
2. Connect the MCP servers:

  !!! note "Connect the MCP servers"
      ```bash
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool gemini --write            # .gemini/settings.json
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool gemini --write --global   # ~/.gemini/settings.json
      ```

3. Start with `source .agents/skills/tibco-platform-connect/scripts/preflight.sh && gemini` and check the servers with `/mcp`.

## Windsurf

Windsurf's agent reads `AGENTS.md`, which lists every skill with the path of its `SKILL.md`, so the
agent can open the right runbook from `.agents/skills/`. If your Windsurf version supports Agent
Skills in its own folder, copy (or symlink) the `tibco-*` skill folders there as well.

Connect the MCP servers (user-level, `serverUrl` + `${env:PLATFORM_TOKEN}`), then refresh the MCP
servers in Windsurf's settings:

!!! note "Connect the MCP servers"
    ```bash
    python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool windsurf --write
    ```

## Other agents

Most agentic coding tools support at least one of the open conventions the library uses:

- **Agent Skills** — install into `.agents/skills/` (the shared location) or the folder your tool
  documents. Each skill is a self-contained folder; nothing else is needed.
- **`AGENTS.md`** — if your tool reads it, nothing else is needed. Otherwise add a line to your tool's
  rules or instructions file: *"For TIBCO Platform work, follow AGENTS.md and the skills in
  .agents/skills/."*
- **Remote MCP servers** — configure four Streamable HTTP servers at
  `$PLATFORM_BASE_URL/cp/mcp`, `/o11y/mcp`, `/flogo/mcp` and `/bw/mcp`, each with the header
  `Authorization: Bearer <token>`. Prefer your tool's environment-variable syntax over a literal
  token. Tools that only run local (stdio) servers can use the bridge printed by
  `mcp_config.py --tool stdio` (needs Node.js).

Without any of these, ask the agent to read `AGENTS.md` and the relevant `SKILL.md` at the start of
the task. The helpers do the rest.

## Chat-only assistants (no shell)

An assistant that cannot run commands can still follow the skills: attach `AGENTS.md` and the
relevant `SKILL.md` (for documentation questions, the `tibco-platform-docs` `SKILL.md` and the
chapter files it points to). It will tell you which commands to run; run them in your terminal
after `source .agents/skills/tibco-platform-connect/scripts/preflight.sh` and paste back the **output**.

!!! warning "Never paste the token"
    Paste command output only — never the token or the env file.
