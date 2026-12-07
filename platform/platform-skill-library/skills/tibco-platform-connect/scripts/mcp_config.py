#!/usr/bin/env python3
"""
mcp_config.py — generate the MCP server configuration for YOUR AI tool.

The TIBCO Platform exposes four Streamable-HTTP MCP servers under your Control Plane URL, all
authenticated with the same Platform API token:

    ControlPlaneMcp      /cp/mcp      data planes, resources, capabilities, users
    ObservabilityMcp     /o11y/mcp    metrics, logs, traces
    FlogoCapabilityMcp   /flogo/mcp   Flogo apps, builds, deployments
    BWCapabilityMcp      /bw/mcp      BW6 / BW5 apps, builds, deployments

Every AI tool spells that configuration slightly differently. This script prints (or merges into the
right file) the correct snippet for the chosen tool. The base URL is written literally; the token is
ALWAYS written as an environment-variable reference in the tool's own syntax — never as a literal.

Usage:
    python3 mcp_config.py --tool <tool> [--servers cp,o11y,flogo,bw] [--base-url URL]
                          [--write] [--global] [--path FILE]

    --tool      claude | copilot | vscode | cursor | windsurf | gemini | codex | stdio
    --servers   subset of cp,o11y,flogo,bw (default: all four)
    --base-url  defaults to $PLATFORM_BASE_URL
    --write     merge into the tool's config file (a .bak copy is made first) instead of printing
    --global    with --write: use the tool's user-level file instead of the project file
    --path      with --write: explicit file to merge into

Tools and their files (project / --global):
    claude    Claude Code                   ./.mcp.json                / (use `claude mcp add -s user`)
    copilot   GitHub Copilot (CLI, VS Code)  ./.mcp.json                / ~/.copilot/mcp-config.json
    vscode    VS Code legacy editor format   ./.vscode/mcp.json         / (user mcp.json via the UI)
    cursor    Cursor                         ./.cursor/mcp.json         / ~/.cursor/mcp.json
    windsurf  Windsurf                       ~/.codeium/windsurf/mcp_config.json
    gemini    Gemini CLI                     ./.gemini/settings.json    / ~/.gemini/settings.json
    codex     OpenAI Codex (CLI / IDE)       ~/.codex/config.toml
    stdio     any tool that only supports stdio MCP servers (bridges via `npx mcp-remote`) — print only

The token must be available as PLATFORM_TOKEN in the environment of the AI tool (start the tool from
a shell where it is exported, e.g. after `source preflight.sh`), except for `vscode` which prompts for
it once and stores it in VS Code's secret storage, and `stdio`, where you paste it into your client's
own config (keep that file private).
"""
import argparse
import json
import os
import shutil
import sys

SERVERS = {
    "cp": ("ControlPlaneMcp", "/cp/mcp"),
    "o11y": ("ObservabilityMcp", "/o11y/mcp"),
    "flogo": ("FlogoCapabilityMcp", "/flogo/mcp"),
    "bw": ("BWCapabilityMcp", "/bw/mcp"),
}

PROJECT_PATHS = {
    "claude": ".mcp.json",
    "copilot": ".mcp.json",
    "vscode": os.path.join(".vscode", "mcp.json"),
    "cursor": os.path.join(".cursor", "mcp.json"),
    "windsurf": os.path.expanduser("~/.codeium/windsurf/mcp_config.json"),
    "gemini": os.path.join(".gemini", "settings.json"),
    "codex": os.path.expanduser("~/.codex/config.toml"),
}
GLOBAL_PATHS = {
    "copilot": os.path.join(os.environ.get("COPILOT_HOME", os.path.expanduser("~/.copilot")), "mcp-config.json"),
    "cursor": os.path.expanduser("~/.cursor/mcp.json"),
    "windsurf": os.path.expanduser("~/.codeium/windsurf/mcp_config.json"),
    "gemini": os.path.expanduser("~/.gemini/settings.json"),
    "codex": os.path.expanduser("~/.codex/config.toml"),
}


def entry(tool, url):
    if tool == "claude":
        return {"type": "http", "url": url, "headers": {"Authorization": "Bearer ${PLATFORM_TOKEN}"}}
    if tool == "copilot":
        return {"type": "http", "url": url, "headers": {"Authorization": "Bearer ${PLATFORM_TOKEN}"},
                "tools": ["*"]}
    if tool == "vscode":
        return {"type": "http", "url": url, "headers": {"Authorization": "Bearer ${input:tibco-platform-token}"}}
    if tool == "cursor":
        return {"url": url, "headers": {"Authorization": "Bearer ${env:PLATFORM_TOKEN}"}}
    if tool == "windsurf":
        return {"serverUrl": url, "headers": {"Authorization": "Bearer ${env:PLATFORM_TOKEN}"}}
    if tool == "gemini":
        return {"httpUrl": url, "headers": {"Authorization": "Bearer ${PLATFORM_TOKEN}"}}
    if tool == "stdio":
        return {"command": "npx",
                "args": ["-y", "mcp-remote", url, "--header", "Authorization:${AUTH_HEADER}"],
                "env": {"AUTH_HEADER": "Bearer <paste-your-platform-api-token>"}}
    raise ValueError(tool)


def build_json(tool, base, keys):
    servers = {SERVERS[k][0]: entry(tool, base + SERVERS[k][1]) for k in keys}
    if tool == "vscode":
        return {
            "inputs": [{"type": "promptString", "id": "tibco-platform-token",
                        "description": "TIBCO Platform API token", "password": True}],
            "servers": servers,
        }
    return {"mcpServers": servers}


def build_toml(base, keys):
    out = []
    for k in keys:
        name, path = SERVERS[k]
        out.append(f'[mcp_servers.{name}]\nurl = "{base}{path}"\nbearer_token_env_var = "PLATFORM_TOKEN"\n')
    return "\n".join(out)


def backup(path):
    if os.path.exists(path):
        shutil.copy2(path, path + ".bak")


def write_json(path, doc):
    current = {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            text = f.read().strip()
        if text:
            try:
                current = json.loads(text)
            except json.JSONDecodeError:
                sys.exit(f"ERROR: {path} is not plain JSON (comments?). Merge this snippet by hand:\n"
                         + json.dumps(doc, indent=2))
    for section, value in doc.items():
        if isinstance(value, dict):
            current.setdefault(section, {}).update(value)
        elif isinstance(value, list):
            existing = current.setdefault(section, [])
            ids = {i.get("id") for i in existing if isinstance(i, dict)}
            existing.extend(i for i in value if i.get("id") not in ids)
    backup(path)
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(current, f, indent=2)
        f.write("\n")


def write_toml(path, snippet, keys):
    text = ""
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            text = f.read()
    present = [SERVERS[k][0] for k in keys if f"[mcp_servers.{SERVERS[k][0]}]" in text]
    if present:
        sys.exit(f"ERROR: {path} already defines {', '.join(present)}. Edit it by hand:\n\n{snippet}")
    backup(path)
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    with open(path, "a", encoding="utf-8") as f:
        f.write(("\n" if text and not text.endswith("\n\n") else "") + snippet)


def main():
    ap = argparse.ArgumentParser(description="Generate TIBCO Platform MCP config for your AI tool.",
                                 epilog="Run with -h for the list of tools and files.")
    ap.add_argument("--tool", required=True,
                    choices=["claude", "copilot", "vscode", "cursor", "windsurf", "gemini", "codex", "stdio"])
    ap.add_argument("--servers", default="cp,o11y,flogo,bw")
    ap.add_argument("--base-url", default=os.environ.get("PLATFORM_BASE_URL", ""))
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--global", dest="global_", action="store_true")
    ap.add_argument("--path")
    a = ap.parse_args()

    base = a.base_url.rstrip("/")
    if not base.startswith("https://") and not base.startswith("http://"):
        sys.exit("ERROR: no base URL. Set PLATFORM_BASE_URL (source preflight.sh) or pass --base-url.")
    keys = [k.strip() for k in a.servers.split(",") if k.strip()]
    bad = [k for k in keys if k not in SERVERS]
    if bad:
        sys.exit(f"ERROR: unknown server(s) {bad}. Use any of: {','.join(SERVERS)}")

    if a.tool == "codex":
        snippet = build_toml(base, keys)
    else:
        snippet = json.dumps(build_json(a.tool, base, keys), indent=2)

    if not a.write:
        print(snippet)
        return
    if a.tool == "stdio":
        sys.exit("ERROR: --write is not supported for stdio (the file contains your token). Copy the printed snippet.")
    path = a.path or (GLOBAL_PATHS.get(a.tool) if a.global_ else PROJECT_PATHS.get(a.tool))
    if not path:
        sys.exit(f"ERROR: no {'user-level' if a.global_ else 'project'} file known for {a.tool}; use --path.")
    if a.tool == "codex":
        write_toml(path, snippet + ("\n" if not snippet.endswith("\n") else ""), keys)
    else:
        write_json(path, json.loads(snippet))
    print(f"Wrote {len(keys)} TIBCO Platform MCP server(s) to {path}")
    if a.tool not in ("vscode",):
        print("Make sure PLATFORM_TOKEN is exported in the environment your AI tool starts from, then restart it.")


if __name__ == "__main__":
    main()
