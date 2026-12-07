# CLAUDE.md

All guidance for this library lives in **[AGENTS.md](AGENTS.md)** — read it first. The skills are in
[`skills/`](skills/); install them into `.claude/skills/` (project) or `~/.claude/skills/` (user).

Two rules worth repeating:

1. **Connect through `tibco-platform-connect`.** `source <skills-dir>/tibco-platform-connect/scripts/preflight.sh`,
   then use native `mcp__<Server>__<tool>` tools if they are loaded, else `tp_mcp` / `tp_api`.
   [`.mcp.json`](.mcp.json) connects the four MCP servers when Claude Code is started from a shell
   where `PLATFORM_BASE_URL` and `PLATFORM_TOKEN` are exported.
2. **Read-only first, never print secrets.** Confirm the CP, data plane and kubectl context with the
   user before any change.
