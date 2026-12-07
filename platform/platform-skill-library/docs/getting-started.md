# Getting started

Four steps: check the prerequisites, install the skills, connect them to your Control Plane, and run a
first prompt. Allow about ten minutes.

## 1. Prerequisites

| You need | For | Check |
|----------|-----|-------|
| An AI agent that can run shell commands | all skills | GitHub Copilot, Claude Code, Codex, Cursor, Gemini CLI, Windsurf, … |
| Python 3.8+ and bash or zsh | the connection helpers | `python3 --version` |
| A TIBCO Control Plane user with the permissions for what you want to do | all platform skills | you can sign in to the Control Plane UI |
| `tibcop` (TIBCO Platform CLI) | registering data planes, some provisioning and teardown steps | `tibcop --version` |
| `kubectl` and `helm` with access to the data-plane cluster | cluster steps of provision/upgrade/teardown, Kubernetes inspect, RCA | `kubectl get nodes` |

Only the first three are required. The skills ask before any step that needs the CLI or the
cluster, and offer an alternative (or a command for someone who has access) when you don't.

!!! info "Windows"
    Run the helpers in WSL or Git Bash.

## 2. Install the skills

!!! note "Download the library"
    ```bash
    git clone --depth 1 --filter=blob:none --sparse \
      https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace.git
    cd tibco-developer-hub-marketplace
    git sparse-checkout set platform/platform-skill-library
    cd platform/platform-skill-library
    ```

!!! tip "No git?"
    Download the repository ZIP from GitHub and open `platform/platform-skill-library`.

Then install. Pick **one** of the two scopes.

!!! note "Option A — into a project (recommended for teams)"
    ```bash
    ./install.sh --project /path/to/your/project
    ```

This adds the skills to `.agents/skills/` and `.claude/skills/`, plus `AGENTS.md`, `CLAUDE.md`,
`GEMINI.md`, `.mcp.json` and `tibco-platform.env.example`, and adds `tibco-platform.env` to
`.gitignore`. Existing files are never overwritten. If your project already has an `AGENTS.md`,
the library's version is written as `AGENTS.tibco-platform.md` for you to reference from yours.
Commit the skills to share them with your team; every engineer then only needs their own token.

!!! note "Option B — for your user (available in every project)"
    ```bash
    ./install.sh --user
    ```

This adds the skills to `~/.agents/skills/` and `~/.claude/skills/` and creates
`~/.config/tibco-platform/tibco-platform.env` (readable only by you).

!!! info "Where the files are"
    The connection helper `preflight.sh`, which every skill and the steps below use, is in the
    `tibco-platform-connect` skill:

    | Install | `preflight.sh` |
    |---------|----------------|
    | `--project <your-project>` | `<your-project>/.agents/skills/tibco-platform-connect/scripts/preflight.sh` |
    | `--user` | `~/.agents/skills/tibco-platform-connect/scripts/preflight.sh` |

    With `--for claude` it is under `.claude/skills/` instead, with `--for copilot` under
    `.github/skills/` (project) or `~/.copilot/skills/` (user). Folders whose name starts with a dot
    are hidden: list them with `ls -a`, or press **Cmd+Shift+.** in the macOS Finder. `install.sh`
    prints the full paths when it finishes.

Options:

| Option | Effect |
|--------|--------|
| `--for agents` | only `.agents/skills/` — GitHub Copilot, OpenAI Codex, Cursor, Gemini CLI |
| `--for claude` | only `.claude/skills/` — Claude Code (GitHub Copilot reads it too) |
| `--for copilot` | `.github/skills/` (project) or `~/.copilot/skills/` (user) |
| `--for agents,claude` | the default (`all`) |
| `--link` | symlink instead of copy, so `git pull` in the library updates your installation |
| `--force` | replace existing skill folders and files |

!!! tip "Prefer to do it by hand?"
    Copy the folders under `skills/` into the skills folder of your tool (see the
    [table](ai-tools.md#at-a-glance)), and copy `AGENTS.md` next to them.

## 3. Connect to your Control Plane

1. **Enable the MCP servers.** In the Control Plane, open **Settings** and enable the MCP servers you
   want — at least the **Control Plane MCP server**, which the Observability, Flogo and BusinessWorks
   MCP servers depend on.
2. **Generate a token.** **Settings › OAuth Token › Generate OAuth token**. Choose a name and a
   validity, and copy the value.

  !!! warning "The token is shown only once"
      Copy it before you close the dialog. Generate a new token whenever you enable or disable an
      MCP server.

3. **Fill in the env file.**

  !!! note "Create the env file"
      ```bash
      cd /path/to/your/project                             # project install: the project, not the library
      cp tibco-platform.env.example tibco-platform.env
      # user install: edit ~/.config/tibco-platform/tibco-platform.env instead
      ```

  !!! note "tibco-platform.env"
      ```bash
      PLATFORM_BASE_URL=https://<subscription>.<region>.my.tibco.com
      PLATFORM_TOKEN=<the token from step 2>
      TP_CLI_PROFILE=          # optional: your tibcop profile
      TP_KUBECONFIG=           # optional: kubeconfig of the data-plane cluster
      TP_KUBE_CONTEXT=         # optional: expected kubectl context
      ```

    `PLATFORM_BASE_URL` is the address of your Control Plane subscription as shown in the browser,
    without a path or trailing slash. Variables already exported in your shell take precedence over
    the file. Details: [Connecting](connecting.md).

4. **Test it** in a terminal, in your project folder:

  !!! note "Test the connection"
      ```bash
      source .agents/skills/tibco-platform-connect/scripts/preflight.sh     # project install
      # user install:  source ~/.agents/skills/tibco-platform-connect/scripts/preflight.sh
      tp_status
      tp_mcp cp listDataplanes '{}'
      ```

    Source the script (do not run it): it defines the `tp_*` commands in your current shell.
    `tp_status` shows what is configured (never the token itself); the last command should list your
    data planes. If it fails, see [Troubleshooting](connecting.md#troubleshooting).

5. **Optional — connect the MCP servers natively** to your AI tool, so the agent can call them as
   tools without a shell:

  !!! note "Write the MCP configuration for your tool"
      ```bash
      python3 .agents/skills/tibco-platform-connect/scripts/mcp_config.py --tool <your-tool> --write
      # user install:  python3 ~/.agents/skills/tibco-platform-connect/scripts/mcp_config.py …
      ```

    See [Using with your AI tool](ai-tools.md) for the value of `--tool` and how to start your tool so
    it sees the token.

## 4. First prompts

Start your AI tool in your project folder. If you connected the MCP servers natively (step 3.5),
start it from a terminal in which you sourced `preflight.sh`, so that it sees the token:

!!! note "Start your AI tool with the token"
    ```bash
    source .agents/skills/tibco-platform-connect/scripts/preflight.sh && copilot   # or claude, codex, gemini, …
    ```

Then try:

!!! note "Prompt 1 — see what you have"
    ```
    Give me an overview of my TIBCO Platform.
    ```

!!! note "Prompt 2 — plan a capability"
    ```
    Which capabilities can I provision on data plane <name>, and what would I need?
    ```

!!! note "Prompt 3 — ask the documentation"
    ```
    What does the TIBCO documentation say about Activation Server for EMS?
    ```

More in [Example prompts](example-prompts.md).

## Updating

- Installed with `--link`: `git pull` in the library folder.
- Installed as a copy: `git pull`, then `./install.sh … --force` with the same options. Re-apply any
  changes you made to `AGENTS.md`.

## Removing

Delete the `tibco-*` folders from your skills folder(s), the four servers (`ControlPlaneMcp`,
`ObservabilityMcp`, `FlogoCapabilityMcp`, `BWCapabilityMcp`) from your MCP configuration, and
`tibco-platform.env`. Revoke the token in **Settings › OAuth Token** when you no longer need it.
