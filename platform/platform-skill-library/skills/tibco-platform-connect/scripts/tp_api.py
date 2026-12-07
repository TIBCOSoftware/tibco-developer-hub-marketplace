#!/usr/bin/env python3
"""
tp_api.py — minimal, dependency-free REST client for the TIBCO Platform API.

Some operations (data-plane / capability upgrades, Activation Server provisioning, licence
management, command retrieval, ...) are only available through the REST API, not through the
MCP servers. This helper calls them with the same bearer token the MCP servers use.

Requires PLATFORM_BASE_URL and PLATFORM_TOKEN in the environment (source preflight.sh first).
Uses only the Python 3 standard library.

Usage:
    python3 tp_api.py <METHOD> <path> ['<json-body>' | @body.json] [--raw] [--quiet]

    <METHOD>  GET | POST | PUT | PATCH | DELETE
    <path>    path under PLATFORM_BASE_URL, e.g. /cp/api/v1/data-planes
              (a query string is allowed: /cp/api/v1/capabilities/instances?capabilityId=TIBCOHUB)
    --raw     print the body exactly as received (default: pretty-print JSON)
    --quiet   print nothing on success (exit code only)

Examples:
    tp_api GET  "/cp/api/v1/data-planes/<data-plane-id>/commands/upgrade"
    tp_api PUT  "/cp/api/v1/data-planes/<data-plane-id>/upgrade" '{"version":"<target-version>"}'
    tp_api POST "/cp/api/v1/data-planes/<data-plane-id>/capabilities/AS" @as-request.json

Exit codes: 0 = 2xx, 1 = HTTP error (status + body excerpt on stderr), 2 = usage/config error.
The token is never printed. The API specs live in the marketplace "Platform APIs" entry:
https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis/version-122
"""
import json
import os
import sys
import urllib.error
import urllib.request

METHODS = {"GET", "POST", "PUT", "PATCH", "DELETE"}


def _fail(msg, code=2):
    print(f"ERROR: {msg}", file=sys.stderr)
    sys.exit(code)


def main(argv):
    flags = {a for a in argv[1:] if a in ("--raw", "--quiet")}
    args = [a for a in argv[1:] if a not in flags]
    if len(args) < 2 or args[0].upper() not in METHODS:
        print(__doc__)
        sys.exit(2)
    method, path = args[0].upper(), args[1]
    body_arg = args[2] if len(args) >= 3 else None

    base = os.environ.get("PLATFORM_BASE_URL", "").rstrip("/")
    token = os.environ.get("PLATFORM_TOKEN", "")
    if not base or not token:
        _fail("PLATFORM_BASE_URL / PLATFORM_TOKEN not set. "
              "Run: source <skills-dir>/tibco-platform-connect/scripts/preflight.sh")
    if not path.startswith("/"):
        path = "/" + path

    data = None
    if body_arg is not None:
        if body_arg.startswith("@"):
            try:
                with open(body_arg[1:], encoding="utf-8") as f:
                    body_arg = f.read()
            except OSError as e:
                _fail(f"cannot read body file: {e}")
        try:
            json.loads(body_arg)
        except json.JSONDecodeError as e:
            _fail(f"request body is not valid JSON: {e}")
        data = body_arg.encode("utf-8")

    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/json",
    }
    if data is not None:
        headers["Content-Type"] = "application/json"

    req = urllib.request.Request(base + path, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            status, text = r.status, r.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        text = e.read().decode("utf-8", errors="replace")
        print(f"ERROR: HTTP {e.code} {method} {path}", file=sys.stderr)
        if text.strip():
            print(text[:2000], file=sys.stderr)
        sys.exit(1)
    except urllib.error.URLError as e:
        _fail(f"cannot reach {base}: {e.reason}", 1)

    if "--quiet" in flags:
        return
    if not text.strip():
        print(f"HTTP {status} (empty body)")
        return
    if "--raw" in flags:
        print(text)
        return
    try:
        print(json.dumps(json.loads(text), indent=2))
    except json.JSONDecodeError:
        print(text)


if __name__ == "__main__":
    main(sys.argv)
