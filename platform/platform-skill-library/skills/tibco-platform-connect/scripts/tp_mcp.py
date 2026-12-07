#!/usr/bin/env python3
"""
tp_mcp.py — minimal, dependency-free MCP client for the TIBCO Platform MCP servers.

Skills prefer the agent's NATIVE MCP tools when the user has connected the servers in their AI
tool (see mcp_config.py). When they are not connected — or the agent has no MCP support at all —
this script talks to the same Streamable-HTTP MCP endpoints directly from a shell.

Requires PLATFORM_BASE_URL and PLATFORM_TOKEN in the environment (source preflight.sh first).
Uses only the Python 3 standard library.

Usage:
    python3 tp_mcp.py <server> <toolName> ['<json-args>']
    python3 tp_mcp.py <server> --list            # list tools (name + first line of description)
    python3 tp_mcp.py <server> --schema <tool>   # print a tool's full input schema

  <server> is one of:  cp | o11y | flogo | bw
           (ControlPlaneMcp, ObservabilityMcp, FlogoCapabilityMcp, BWCapabilityMcp)
  <json-args> defaults to '{}'.

Examples:
    tp_mcp cp listDataplanes '{}'
    tp_mcp cp listCapabilityInstances '{"dataPlaneName":["<data-plane-name>"]}'
    tp_mcp o11y --list
    tp_mcp flogo --schema <toolName>

Prints the tool result's text content to stdout. The token is never printed.
"""
import json
import os
import sys
import urllib.error
import urllib.request

PATHS = {
    "cp": "/cp/mcp",
    "o11y": "/o11y/mcp",
    "flogo": "/flogo/mcp",
    "bw": "/bw/mcp",
}

HINTS = {
    401: "token rejected — create a new Platform API token and update PLATFORM_TOKEN.",
    403: "token valid but not allowed — check the user's Control Plane permissions for this data plane/capability.",
    404: "endpoint not found — check PLATFORM_BASE_URL (subscription URL, no path) and that this MCP server is enabled on your Control Plane.",
}


def _endpoint(server):
    base = os.environ.get("PLATFORM_BASE_URL", "").rstrip("/")
    tok = os.environ.get("PLATFORM_TOKEN", "")
    if not base or not tok:
        sys.exit("ERROR: PLATFORM_BASE_URL / PLATFORM_TOKEN not set. "
                 "Run: source <skills-dir>/tibco-platform-connect/scripts/preflight.sh")
    if server not in PATHS:
        sys.exit(f"ERROR: unknown server '{server}'. Use one of: {', '.join(PATHS)}")
    return base + PATHS[server], tok


def _post(ep, tok, payload, sid=None):
    headers = {
        "Authorization": f"Bearer {tok}",
        "Content-Type": "application/json",
        "Accept": "application/json, text/event-stream",
    }
    if sid:
        headers["mcp-session-id"] = sid
    req = urllib.request.Request(ep, data=json.dumps(payload).encode(), headers=headers)
    try:
        r = urllib.request.urlopen(req, timeout=120)
    except urllib.error.HTTPError as e:
        hint = HINTS.get(e.code, "")
        sys.exit(f"ERROR: HTTP {e.code} from MCP endpoint{': ' + hint if hint else ''}\n"
                 f"{e.read().decode(errors='replace')[:500]}")
    except urllib.error.URLError as e:
        sys.exit(f"ERROR: cannot reach MCP endpoint {ep}: {e.reason}")
    body = r.read().decode(errors="replace")
    data = None
    # Streamable HTTP may answer with Server-Sent Events; keep the last JSON `data:` line.
    for line in body.splitlines():
        if line.startswith("data:"):
            try:
                data = json.loads(line[5:].strip())
            except json.JSONDecodeError:
                pass
    if data is None and body.strip():
        try:
            data = json.loads(body)
        except json.JSONDecodeError:
            pass
    return r, data


def _session(ep, tok):
    r, _ = _post(ep, tok, {
        "jsonrpc": "2.0", "id": 1, "method": "initialize",
        "params": {"protocolVersion": "2025-06-18", "capabilities": {},
                   "clientInfo": {"name": "tp_mcp", "version": "1.0"}},
    })
    sid = r.headers.get("mcp-session-id")
    _post(ep, tok, {"jsonrpc": "2.0", "method": "notifications/initialized"}, sid)
    return sid


def _list_tools(ep, tok, sid):
    tools, cursor = [], None
    while True:
        params = {"cursor": cursor} if cursor else {}
        _, data = _post(ep, tok, {"jsonrpc": "2.0", "id": 2, "method": "tools/list", "params": params}, sid)
        result = (data or {}).get("result", {})
        tools.extend(result.get("tools", []))
        cursor = result.get("nextCursor")
        if not cursor:
            return tools


def main(argv):
    if len(argv) < 2:
        sys.exit(__doc__)
    server = argv[1]
    ep, tok = _endpoint(server)
    sid = _session(ep, tok)

    if len(argv) >= 3 and argv[2] == "--list":
        for t in _list_tools(ep, tok, sid):
            desc = (t.get("description") or "").strip().splitlines()
            print(f"{t['name']}: {desc[0][:120] if desc else ''}")
        return
    if len(argv) >= 3 and argv[2] == "--schema":
        if len(argv) < 4:
            sys.exit("ERROR: --schema needs a tool name.")
        for t in _list_tools(ep, tok, sid):
            if t["name"] == argv[3]:
                print(json.dumps(t.get("inputSchema", {}), indent=2))
                return
        sys.exit(f"ERROR: tool '{argv[3]}' not found on server '{server}'. Try --list.")

    if len(argv) < 3:
        sys.exit("ERROR: missing <toolName>. See --list.")
    tool = argv[2]
    try:
        args = json.loads(argv[3]) if len(argv) >= 4 and argv[3].strip() else {}
    except json.JSONDecodeError as e:
        sys.exit(f"ERROR: arguments are not valid JSON: {e}")

    _, data = _post(ep, tok, {
        "jsonrpc": "2.0", "id": 3, "method": "tools/call",
        "params": {"name": tool, "arguments": args},
    }, sid)
    if data is None:
        sys.exit("ERROR: empty response from MCP server.")
    if "error" in data:
        sys.exit("ERROR: " + json.dumps(data["error"]))
    result = data.get("result", {})
    texts = [c["text"] for c in result.get("content", []) if c.get("type") == "text"]
    print("\n".join(texts) if texts else json.dumps(result, indent=2))
    if result.get("isError"):
        sys.exit(1)


if __name__ == "__main__":
    main(sys.argv)
