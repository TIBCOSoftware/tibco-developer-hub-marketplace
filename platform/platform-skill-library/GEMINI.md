# GEMINI.md

All guidance for this library lives in **[AGENTS.md](AGENTS.md)** — read it first. The skills are in
[`skills/`](skills/); install them into `.agents/skills/` or `.gemini/skills/` (workspace) or
`~/.agents/skills/` (user) and check them with `/skills list`.

Connect through the `tibco-platform-connect` skill
(`source <skills-dir>/tibco-platform-connect/scripts/preflight.sh`). To add the MCP servers to Gemini
CLI, run `python3 <skills-dir>/tibco-platform-connect/scripts/mcp_config.py --tool gemini --write`.
Read-only first; never print secrets.
