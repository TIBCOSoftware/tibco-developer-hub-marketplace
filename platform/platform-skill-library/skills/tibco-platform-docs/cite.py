#!/usr/bin/env python3
"""Emit the live docs.tibco.com URL(s) for one or more chapters.

Source of truth is index.json (chapter -> source_pages). NEVER hand-build these
URLs from memory — the path segments do not follow a guessable pattern and a
wrong fragment yields a blank page. Always run this and copy what it prints.

Usage:
    python3 cite.py 13-upgrades-p1.md 91-ems-provisioning-the-tibco-enterprise-message-serv.md
    python3 cite.py mcp-hub                   # substring match on filename/slug/title

Each matched chapter prints its title followed by one full URL per source_page.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


def load_index():
    with open(os.path.join(HERE, "index.json")) as f:
        return json.load(f)


def base_url(version):
    # The release is pinned by the path segment, so it must follow the extracted doc set.
    return f"https://docs.tibco.com/pub/platform-cp/{version}/doc/html/Default.htm#"


def match(chapters, query):
    q = query.lower().removesuffix(".md")
    hits = []
    for c in chapters:
        hay = f"{c['filename']} {c['slug']} {c['title']}".lower()
        if q == c["filename"].lower() or q in hay:
            hits.append(c)
    return hits


def main(argv):
    if not argv:
        print(__doc__)
        return 1
    index = load_index()
    chapters = index["chapters"]
    base = base_url(index["product_version"])
    seen = set()
    any_hit = False
    for query in argv:
        for c in match(chapters, query):
            if c["filename"] in seen:
                continue
            seen.add(c["filename"])
            any_hit = True
            print(f"# {c['title']}  ({c['filename']})")
            for sp in c["source_pages"]:
                print(base + sp)
            print()
    if not any_hit:
        print(f"No chapter matched: {argv!r}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
