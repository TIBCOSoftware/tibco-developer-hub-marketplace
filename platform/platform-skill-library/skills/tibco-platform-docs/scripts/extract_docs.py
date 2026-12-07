#!/usr/bin/env python3
"""
extract_docs.py — turn the TIBCO Platform MadCap-Flare HTML help export into an
on-demand "book-to-skill" reference skill.

Reads:  the html/ folder of a TIBCO Platform help export   (--docs, required)
Writes: this skill folder: tibco-platform-docs/{SKILL.md, chapters/*.md,
        glossary.md, cheatsheet.md, index.json}

Design (see this skill's SKILL.md):
  - The Flare TOC is the authoritative structure. Each TOC entry maps an .htm
    page to a title; a separate `tree` gives the hierarchy by index.
  - Root TOC  -> one chapter per top-level tree node (topic + its descendants).
  - Each Subsystems/<cap>/ project -> one chapter (all its topics).
  - Page bodies are cleaned to markdown with stdlib only (no bs4/html2text):
    script/style/head stripped, block tags -> newlines, headings kept, then the
    MadCap chrome ("Open topic with navigation", version banner, "Did you find
    this helpful?" feedback footer) removed by text post-processing.

Re-runnable: just execute it again after a new doc drop.
"""
from __future__ import annotations
import argparse, html, json, os, re, sys
from html.parser import HTMLParser
from pathlib import Path

# ----------------------------------------------------------------------------- HTML -> markdown
SKIP = {"script", "style", "head", "noscript"}
BLOCK = {"p", "div", "tr", "table", "ul", "ol", "section", "dt", "dd", "blockquote"}
HEAD = re.compile(r"^h([1-6])$")


class _Extract(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.out: list[str] = []
        self.skipdepth = 0

    def handle_starttag(self, tag, attrs):
        if tag in SKIP:
            self.skipdepth += 1
            return
        if self.skipdepth:
            return
        m = HEAD.match(tag)
        if m:
            self.out.append("\n\n%s " % ("#" * int(m.group(1))))
        elif tag == "li":
            self.out.append("\n- ")
        elif tag in BLOCK:
            self.out.append("\n")

    def handle_startendtag(self, tag, attrs):
        if tag == "br" and not self.skipdepth:
            self.out.append("\n")

    def handle_endtag(self, tag):
        if tag in SKIP and self.skipdepth:
            self.skipdepth -= 1
            return
        if self.skipdepth:
            return
        if HEAD.match(tag) or tag in BLOCK:
            self.out.append("\n")

    def handle_data(self, d):
        if self.skipdepth:
            return
        if d.strip():
            self.out.append(d.strip() + " ")


_DROP = re.compile(
    r"^(Open topic with navigation|TIBCO® Control Plane [\d.]+|YesNo|Yes No|Print"
    r"|Skip to main content|Remove Highlights|Copy URL|Previous topic|Next topic)\s*$",
    re.I,
)
_VERSION = re.compile(r"TIBCO® Control Plane ([\d.]+)")
_PRODUCT_VAR = re.compile(r'productvar\.productVersion variable">([\d.]+)<')


def page_to_markdown(path: Path) -> tuple[str, str]:
    """Return (title, cleaned_markdown_body) for one .htm topic."""
    raw = path.read_text(encoding="utf-8", errors="replace")
    tm = re.search(r"<title>(.*?)</title>", raw, re.S | re.I)
    title = html.unescape(tm.group(1)).strip() if tm else path.stem
    p = _Extract()
    p.feed(raw)
    t = "".join(p.out)
    t = re.sub(r"[ \t]+", " ", t)
    t = re.sub(r"\n[ \t]+", "\n", t)
    t = re.sub(r"(^|\n)- *\n+", r"\1- ", t)   # join "- \n<text>" bullets onto one line
    t = re.sub(r"\n{3,}", "\n\n", t).strip()
    # cut the MadCap feedback footer and everything after it
    t = re.split(r"Did you find this helpful\??", t)[0]
    # drop nav / banner boilerplate lines, and the page's own duplicate H1 of the title
    lines = []
    for ln in t.splitlines():
        s = ln.strip()
        if _DROP.match(s):
            continue
        if re.match(r"^#+\s+" + re.escape(title) + r"\s*$", s):
            continue
        lines.append(ln)
    return title, "\n".join(lines).strip()


def detect_version(html_root: Path) -> str:
    # Subsystem pages carry their own (stale) productVersion values, e.g. BWCE 1.0.0 or
    # Control Tower 1.3.0, so read the CP version from the root title page, falling back
    # to the most common value outside Subsystems/.
    title = html_root / "_globalpages" / "title.htm"
    if title.exists():
        m = _PRODUCT_VAR.search(title.read_text(encoding="utf-8", errors="replace"))
        if m:
            return m.group(1)
    counts: dict[str, int] = {}
    for p in html_root.rglob("*.htm"):
        if "Subsystems" in p.parts:
            continue
        for v in _PRODUCT_VAR.findall(p.read_text(encoding="utf-8", errors="replace")):
            counts[v] = counts.get(v, 0) + 1
    if counts:
        return max(counts, key=counts.get)
    for p in html_root.rglob("*.htm"):
        m = _VERSION.search(p.read_text(encoding="utf-8", errors="replace"))
        if m:
            return m.group(1)
    return "unknown"


# ----------------------------------------------------------------------------- TOC parsing
def parse_chunk(chunk_text: str) -> dict[int, tuple[str, str]]:
    """index -> (href, title) from a Flare *_Chunk0.js define({...}) blob."""
    idx: dict[int, tuple[str, str]] = {}
    for m in re.finditer(r"'((?:[^'\\]|\\.)*)':\{i:\[(\d+)\],t:\['((?:[^'\\]|\\.)*)'\]", chunk_text):
        href, i, title = m.group(1), int(m.group(2)), m.group(3)
        idx[i] = (href, html.unescape(title.replace("\\'", "'")))
    return idx


def parse_tree(tree_text: str):
    """Return the list of top-level tree nodes (each {i, n:[...]}) from a TOC .js."""
    m = re.search(r"tree:\{n:(\[.*\])\}", tree_text, re.S)
    if not m:
        return []
    js = m.group(1)
    js = re.sub(r"([{,])([a-zA-Z]+):", r'\1"\2":', js)  # quote bare keys
    return json.loads(js)


def descend(node) -> list[int]:
    """Indices for a node and all its descendants, in document order."""
    out = [node["i"]]
    for ch in node.get("n", []):
        out.extend(descend(ch))
    return out


# ----------------------------------------------------------------------------- build chapters
SLUG_RE = re.compile(r"[^a-z0-9]+")


def slugify(s: str) -> str:
    return SLUG_RE.sub("-", s.lower()).strip("-")[:50]


def est_tokens(text: str) -> int:
    return round(len(text) / 4)


def first_sentence(body: str) -> str:
    body = re.sub(r"^#+\s.*$", "", body, flags=re.M).strip()
    body = re.sub(r"\s+", " ", body)
    m = re.match(r"(.{20,160}?[.!?])(\s|$)", body)
    s = m.group(1) if m else body[:140]
    return s.strip()


BUDGET = 4000  # max approx tokens per chapter file (a single oversized topic becomes its own part)


def gather_topics(title, indices, idx_map, resolve) -> tuple[str, list[dict]]:
    """Collect cleaned topics for an ordered list of TOC indices."""
    topics, lead = [], ""
    for i in indices:
        if i not in idx_map:
            continue
        href, topic_title = idx_map[i]
        if href.endswith(".flprj") or not href.endswith(".htm"):
            continue  # project pointer -> covered as its own subsystem section
        path = resolve(href)
        if not path or not path.exists():
            continue
        _, body = page_to_markdown(path)
        if not body:
            continue
        if not lead:
            lead = first_sentence(body)
        topics.append({
            "title": topic_title,
            "body": body,
            "source": str(path).split("/html/", 1)[-1],
            "tokens": est_tokens(body),
        })
    return lead, topics


def pack(title, summary, topics, seq) -> list[dict]:
    """Pack topics into one or more chapter files, each <= BUDGET (topic-atomic)."""
    groups, cur, cur_tok = [], [], 0
    for t in topics:
        if cur and cur_tok + t["tokens"] > BUDGET:
            groups.append(cur); cur, cur_tok = [], 0
        cur.append(t); cur_tok += t["tokens"]
    if cur:
        groups.append(cur)
    multi = len(groups) > 1
    base = slugify(title)
    out = []
    for n, grp in enumerate(groups, 1):
        ctitle = f"{title} (Part {n})" if multi else title
        slug = f"{base}-p{n}" if multi else base
        head = f"# {ctitle}\n"
        body_parts = []
        for t in grp:
            h = "" if (not multi and t["title"].strip() == title.strip()) else f"\n## {t['title']}\n\n"
            body_parts.append(h + t["body"] + "\n")
        md = head + "\n" + "\n".join(body_parts).strip() + "\n"
        out.append({
            "seq": seq, "slug": slug, "title": ctitle,
            "summary": summary if (n == 1 or not multi) else f"{title} — continued (part {n}).",
            "source_pages": [t["source"] for t in grp],
            "approx_tokens": est_tokens(md), "_md": md,
            "filename": f"{seq:02d}-{slug}.md",
        })
        seq += 1
    return out


def main():
    skill_dir = Path(__file__).resolve().parents[1]
    ap = argparse.ArgumentParser(description="Rebuild this skill from a TIBCO Platform HTML help export.")
    ap.add_argument("--docs", required=True, help="path to the export's html/ folder")
    ap.add_argument("--out", default=str(skill_dir), help="skill folder to write (default: this skill)")
    args = ap.parse_args()

    html_root = Path(args.docs)
    out = Path(args.out)
    if not html_root.exists():
        sys.exit(f"docs root not found: {html_root}")

    version = detect_version(html_root)
    print(f"Detected product version: {version}")

    chapters: list[dict] = []
    seq = 1

    def add_section(title, indices, idx_map, resolve):
        nonlocal seq
        lead, topics = gather_topics(title, indices, idx_map, resolve)
        for ch in pack(title, lead, topics, seq):
            chapters.append(ch)
            seq = ch["seq"] + 1

    # --- root TOC: one section per top-level tree node -----------------------
    root_toc = html_root / "Data" / "Tocs"
    chunk = next(root_toc.glob("*_Chunk0.js"))
    tree = next(p for p in root_toc.glob("*.js") if "_Chunk" not in p.name)
    idx_map = parse_chunk(chunk.read_text(encoding="utf-8", errors="replace"))
    resolve_root = lambda href: html_root / href.lstrip("/")
    for node in parse_tree(tree.read_text(encoding="utf-8", errors="replace")):
        title = idx_map.get(node["i"], (None, f"Section {node['i']}"))[1]
        add_section(title, descend(node), idx_map, resolve_root)

    # --- each Subsystems/<cap>: one section per its top-level TOC node --------
    CAP = {"bwce-capability": "BW6", "bw5ce-capability": "BW5CE",
           "flogo-capability": "Flogo", "ems-capability": "EMS",
           "platform-devhub": "Developer Hub", "platform-ct": "Control Tower"}
    subs_root = html_root / "Subsystems"
    if subs_root.exists():
        for sub in sorted(p for p in subs_root.iterdir() if p.is_dir() and p.name != "Default"):
            toc_dir = sub / "Data" / "Tocs"
            chunks = list(toc_dir.glob("*_Chunk0.js")) if toc_dir.exists() else []
            if not chunks:
                continue
            sidx = parse_chunk(chunks[0].read_text(encoding="utf-8", errors="replace"))
            stree = next((p for p in toc_dir.glob("*.js") if "_Chunk" not in p.name), None)
            cap = CAP.get(sub.name, sub.name)
            resolve_sub = lambda href, base=sub: base / href.lstrip("/")
            if stree:
                for node in parse_tree(stree.read_text(encoding="utf-8", errors="replace")):
                    sub_title = sidx.get(node["i"], (None, sub.name))[1]
                    add_section(f"{cap}: {sub_title}", descend(node), sidx, resolve_sub)
            else:
                add_section(f"{cap}", sorted(sidx), sidx, resolve_sub)

    # --- write chapters ------------------------------------------------------
    ch_dir = out / "chapters"
    ch_dir.mkdir(parents=True, exist_ok=True)
    for ch in chapters:
        (ch_dir / ch["filename"]).write_text(ch["_md"], encoding="utf-8")

    # --- glossary (terminology pages) ---------------------------------------
    gloss = ["# Glossary\n", f"_Source: TIBCO Platform docs (CP {version})._\n"]
    for p in sorted(html_root.rglob("*.htm")):
        if re.search(r"terminolog|glossar", p.name, re.I):
            t, body = page_to_markdown(p)
            if body:
                gloss.append(f"\n## {t}\n\n{body}\n")
    (out / "glossary.md").write_text("\n".join(gloss), encoding="utf-8")

    # --- cheatsheet (curated quick-reference; deterministic) -----------------
    (out / "cheatsheet.md").write_text(CHEATSHEET.format(version=version), encoding="utf-8")

    # --- index.json ----------------------------------------------------------
    index = {
        "product_version": version,
        "generated_from": str(html_root).split("/")[-2],
        "chapters": [
            {k: ch[k] for k in ("seq", "slug", "title", "summary", "filename",
                                "approx_tokens", "source_pages")}
            for ch in chapters
        ],
    }
    (out / "index.json").write_text(json.dumps(index, indent=2), encoding="utf-8")

    # --- SKILL.md ------------------------------------------------------------
    (out / "SKILL.md").write_text(render_skill(version, chapters), encoding="utf-8")

    # --- report --------------------------------------------------------------
    total = sum(c["approx_tokens"] for c in chapters)
    print(f"\nChapters: {len(chapters)}   total ~{total} tokens")
    for c in chapters:
        flag = "  <-- large" if c["approx_tokens"] > 3000 else ""
        print(f"  {c['filename']:<42} ~{c['approx_tokens']:>5} tok  ({len(c['source_pages'])} pages){flag}")
    print(f"\nSKILL.md ~{est_tokens((out / 'SKILL.md').read_text())} tokens")
    print(f"Wrote to {out}")


# ----------------------------------------------------------------------------- templates
CHEATSHEET = """# TIBCO Platform — Cheat Sheet (CP {version})

_Curated quick-reference. For detail, load the relevant `chapters/<slug>.md`._
_Facts below are from the CP 1.22.0 docs + the Platform APIs 1.22 specs; re-check them
on the next doc drop (this block is hand-maintained in `scripts/extract_docs.py`)._

## Capability IDs
| ID | Capability |
|----|------------|
| `FLOGO` | Integration — Flogo |
| `BWCE` | BusinessWorks 6 (Containers) |
| `BW5CE` | BusinessWorks 5 (Containers) |
| `TIBCOHUB` | TIBCO Developer Hub |
| `EMS` | Enterprise Message Service (needs an **activation URL** on the DP before provisioning) |
| `AS` | ActiveSpaces (provisionable since 1.19; ActiveSpaces 5.2.0) |
| `HAWKCONSOLE`, `BWADAPTER` | Control Tower INFRA components, installed on demand (1.22) |

Also in 1.22: the **EMS MCP** capability (needs an EMS capability ≥ 1.21), **TESSA™** (the
TIBCO Enterprise Smart System Agent; OpenAI or Amazon Bedrock) and **MCP Hub** (Preview).

## Data-plane provisioning order
1. Register the data plane (helm: `dp-configure-namespace` + `dp-core-infrastructure`).
2. Create resource instances: a **storage class** and an **ingress controller**
   (EMS also needs the DP's activation server URL configured first).
3. Provision the capability (infra components deploy into the cluster).

## Version compatibility (1.22 migration notes)
- Upgrade the **Control Plane first**, then the data plane (infrastructure components), then
  each capability.
- From 1.18 on, capability version X.Y needs data plane infra ≥ X.Y **and** CP ≥ X.Y
  (Flogo, BW5CE, BW6, Developer Hub, EMS, ActiveSpaces).
- EMS capability upgrades are limited to n-2 versions (e.g. 1.10.0 → 1.12.0).

## Ingress (1.22)
NGINX Ingress Controller support was **removed from TIBCO Operated Control Plane**, and TIBCO
no longer officially supports or recommends it for CP / data planes. It is still selectable as
an ingress-controller type for self-managed setups. Traefik, HAProxy and the Traefik Gateway
API implementation remain supported.

## tibcop CLI essentials
| Action | Command |
|--------|---------|
| Initialize / authenticate a profile | `tibcop initialize` (alias `tibcop init`) |
| Log in (existing profile) | `tibcop login --profile <name>` |
| Register a k8s data plane (print scripts) | `tibcop tplatform:register-k8s-dataplane --onlyPrintScripts` |
| Register a Control Tower data plane | `tibcop tplatform:register-control-tower-dataplane` |

## New in CP 1.22 (vs 1.21)
- Infrastructure-component **recipe customization** (CPU/memory/storage YAML editor per DP).
- On-demand install of Control Tower infra components (Hawk Console, BW Adapter).
- **Application Operator** permission: start/stop/restart/scale apps and edit env vars, but not
  delete them; can be namespace-scoped.
- Download application logs (History as text/CSV, real-time as text) from the UI.
- BW5 on-prem via Control Tower: REST under `/cp/bw5/v1/ct` + read-only BW MCP tools.
- BW5CE/BW6: *Instance Count* and *App Status* alert categories. BW5CE gets Hawk method API.
- Flogo: `password` type for engine variables; connector supplements in `build-tp-deployment` ZIPs.
"""


def render_skill(version: str, chapters: list[dict]) -> str:
    def cap(s, n=95):
        s = re.sub(r"\s+", " ", s or "").strip()
        return s if len(s) <= n else s[:n - 1].rstrip() + "…"
    rows = "\n".join(
        f"| `{c['filename']}` | {cap(c['summary'] or c['title'])} |"
        for c in chapters
    )
    return f"""---
name: tibco-platform-docs
description: >-
  Read-only reference for the TIBCO Platform (Control Plane {version}) product
  documentation. Use when the user asks what a platform concept means, how
  something is configured, terminology, CLI flags/commands, prerequisites, or
  "where in the docs". On-demand: only the relevant chapter is loaded. Makes no
  changes and needs no platform/Kubernetes access.
---

# TIBCO Platform Documentation (reference)

Generated by `scripts/extract_docs.py` from the TIBCO Platform MadCap-Flare HTML help export
(the export itself is not shipped). **Product version: CP {version}.**

⚠️ **Docs vs. live CP.** This doc set can be *newer* (or older) than the user's Control Plane.
When it matters, ask the user which CP version they run (shown in the Control Plane UI). If a
documented feature is newer than their CP, say so instead of presenting it as available. For
per-release API changes and the MCP server tool inventory, see the marketplace *Platform APIs*
entry: <https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/tree/main/platform/apis>.

This is a **book-to-skill** reference: this file stays resident and holds only the
chapter index below. The full prose lives in `chapters/<slug>.md` and is loaded
**on demand** — do not read every chapter.

## How to answer a question
1. Match the question to the **chapter index** below (and `glossary.md` /
   `cheatsheet.md` for terms / quick facts).
2. Read **only** the one or two relevant `chapters/<file>.md` files (the index's
   left column is the exact filename).
3. Answer from that content. **Always cite the live online page(s)** — generate
   them with `cite.py` (see "Online URLs" below). Cite every page you actually
   drew from.
4. If nothing matches, say so rather than guessing. This skill is read-only.

## Online URLs (always include these)
**Never hand-build these URLs.** The `source_pages` fragments do NOT follow a
guessable pattern (mixed case, underscores vs. dashes, `__`, etc.), so a path
typed from memory produces a blank docs page. Always generate the links with the
helper, which reads them straight from `index.json`:

```
python3 cite.py 13-upgrades-p1.md 91-ems-provisioning-the-tibco-enterprise-message-serv.md
python3 cite.py mcp-hub          # substring of the filename / slug / title also works
```

Pass the exact chapter filename(s) you read. It prints the full
`https://docs.tibco.com/pub/platform-cp/{version}/doc/html/Default.htm#…` URL for every
`source_page` of each matched chapter — copy the ones for pages you actually used into your
answer. The URL scheme is the standard MadCap-Flare `Default.htm#<source_page>` convention;
the base's version segment comes from `index.json` `product_version`, so it always matches
this doc set.

Rules:
- A chapter may list **several** `source_pages` — cite only the page(s) you relied
  on, not every line the helper prints.
- These are built from the export's stored paths and are **not fetch-verified**.
  If the user needs certainty, offer to verify live (your agent's sandbox or network
  policy may need to allow docs.tibco.com).
- **To verify live:** fetching the `Default.htm#<fragment>` form returns the SPA
  shell (the fragment loads via JS), so strip `Default.htm#` and fetch the **direct
  page URL** instead — e.g. `…/doc/html/Subsystems/bwce-capability/bwce-user-guide/
  deploying-app-build.htm`. That returns the real topic content and confirms the
  page exists. (Subsystem pages self-report their own doc-set version — e.g. BW6 (`bwce-capability`)
  "1.0.0", Flogo "1.12.0", Control Tower "1.3.0", Developer Hub "1.4.0". That is an
  internal doc-variable label; the release is pinned by the `{version}` path segment.)

## Backs the operational skills
When a `tibco-*` action skill needs the "why" or exact options, consult the
matching chapter here (e.g. provisioning, registering a data plane, upgrades,
observability, security). Action skills cross-link as `[[tibco-platform-docs]]` plus a
**topic title** (e.g. *Upgrades*, *Managing Data Planes*) — match it against the chapter
names in the index below (exact titles are in `index.json`). Never hard-code the
seq-numbered filenames elsewhere: they shift on re-extraction.

## Chapter index
Load `chapters/<file>` for the matching row.

| file (`chapters/…`) | what it covers |
|---------------------|----------------|
{rows}

_Also: `glossary.md` (terminology), `cheatsheet.md` (quick reference),
`index.json` (chapter → source-page map), `cite.py` (prints live doc URLs for a
chapter — the only sanctioned way to produce citation links)._
"""

if __name__ == "__main__":
    main()
