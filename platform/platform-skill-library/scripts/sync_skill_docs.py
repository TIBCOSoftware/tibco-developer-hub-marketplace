#!/usr/bin/env python3
"""Regenerate docs/skills/<skill>.md (TechDocs pages) from skills/<skill>/SKILL.md.

- drops the YAML front matter and adds a "source" note under the title
- [[skill-name]] and links to a sibling SKILL.md become links to that skill's docs page
- other relative links (scripts, references, ...) become links to the file on GitHub
- bare <placeholders> outside code are escaped so Markdown does not swallow them as HTML

Run from anywhere:  python3 scripts/sync_skill_docs.py
"""
import os
import re
from pathlib import Path

LIB = Path(__file__).resolve().parents[1]
GITHUB = "https://github.com/TIBCOSoftware/tibco-developer-hub-marketplace/{kind}/main/platform/platform-skill-library/"
HTML_TAGS = {"br", "details", "summary", "sup", "sub", "kbd", "img", "a", "b", "i", "code", "pre", "p", "div", "span"}
CALLOUT_TYPES = {"⚠️": "warning", "📖": "tip", "🧭": "tip"}


def gh(rel: str) -> str:
    return GITHUB.format(kind="tree" if (LIB / rel).is_dir() else "blob") + rel


FENCE = re.compile(r"^[ \t>]*(```|~~~)")
# a code span may wrap lines but never crosses a blank (or blank blockquote) line
CODE_SPAN = re.compile(r"(`+)(?:(?!\n[ \t>]*\n)[\s\S])*?(?<!`)\1(?!`)")


def escape_placeholders(text: str) -> str:
    def fix(m):
        tag = re.match(r"</?([a-zA-Z][\w-]*)", m.group(0))
        if m.group(0).startswith(("<http", "<mailto")) or (tag and tag.group(1).lower() in HTML_TAGS):
            return m.group(0)
        return m.group(0).replace("<", "&lt;").replace(">", "&gt;")

    def prose(segment: str) -> str:
        res, pos = [], 0
        for m in CODE_SPAN.finditer(segment):
            res += [re.sub(r"</?[a-zA-Z][^<>\n]*>", fix, segment[pos:m.start()]), m.group(0)]
            pos = m.end()
        res.append(re.sub(r"</?[a-zA-Z][^<>\n]*>", fix, segment[pos:]))
        return "".join(res)

    out, buf, fenced = [], [], False
    for line in text.split("\n"):
        if FENCE.match(line):
            if not fenced and buf:
                out.append(prose("\n".join(buf)))
                buf = []
            fenced = not fenced
            out.append(line)
        elif fenced:
            out.append(line)
        else:
            buf.append(line)
    if buf:
        out.append(prose("\n".join(buf)))
    return "\n".join(out)


def blockquotes_to_admonitions(text: str) -> str:
    """Turn top-level `> …` callouts into TechDocs admonitions (SKILL.md stays plain Markdown).

    A leading emoji picks the type (⚠️ warning, 📖/🧭 tip, otherwise note). A leading bold phrase
    becomes the title when it reads as one: it ends in punctuation, or is followed by a dash, a
    parenthetical, or nothing. Anything else keeps its bold text and gets a generic title.
    """
    out, lines, i, fenced = [], text.split("\n"), 0, False
    while i < len(lines):
        line = lines[i]
        if not line.startswith(">"):
            if FENCE.match(line):
                fenced = not fenced
            out.append(line)
            i += 1
            continue
        if fenced:
            out.append(line)
            i += 1
            continue
        block = []
        while i < len(lines) and lines[i].startswith(">"):
            block.append(re.sub(r"^> ?", "", lines[i]))
            i += 1
        out += admonition(block)
    return "\n".join(out)


def admonition(block: list) -> list:
    first, kind = block[0], "note"
    for icon, k in CALLOUT_TYPES.items():
        if first.startswith(icon):
            first, kind = first[len(icon):].lstrip(), k
            break
    title = None
    m = re.match(r"\*\*([^*]+?)\*\*(.*)$", first)
    if m:
        lead, rest = m.group(1).strip(), m.group(2)
        paren = re.match(r"\s*(\([^)]*\))\s*:?\s*$", rest)
        dash = re.match(r"\s*[—–]\s+(.*)$", rest)
        if lead.endswith((".", ":", "!", "?")) or paren or dash or not rest.strip():
            candidate = lead.rstrip(".:") + (" " + paren.group(1) if paren else "")
            inner = re.match(r"(?i)note\s*\((.+)\)$", candidate)
            if inner:
                candidate = inner.group(1)[:1].upper() + inner.group(1)[1:]
            if '"' not in candidate and "<" not in candidate:
                title = candidate
                rest = "" if paren else (dash.group(1) if dash else rest).strip()
                first = rest[:1].upper() + rest[1:] if rest[:1].islower() else rest
    body = ([first] if first.strip() else []) + block[1:]
    head = f'!!! {kind} "{title}"' if title else f"!!! {kind}"
    return [head] + [("    " + b) if b.strip() else "" for b in body]


def convert(skill_dir: Path) -> str:
    name = skill_dir.name
    text = (skill_dir / "SKILL.md").read_text()
    if text.startswith("---"):
        text = text.split("---", 2)[2].lstrip("\n")

    text = re.sub(r"\[\[([a-z0-9-]+)\]\]", lambda m: f"[{m.group(1)}]({m.group(1)}.md)"
                  if (LIB / "skills" / m.group(1)).is_dir() else m.group(0), text)

    def link(m):
        target = m.group(2)
        if re.match(r"^(https?:|mailto:|#|<)", target):
            return m.group(0)
        path, _, frag = target.partition("#")
        frag = "#" + frag if frag else ""
        rel = os.path.normpath(os.path.join("skills", name, path))
        parts = Path(rel).parts
        if len(parts) == 3 and parts[0] == "skills" and parts[2] == "SKILL.md":
            return f"{m.group(1)}({parts[1]}.md{frag})"
        if not (LIB / rel).exists():
            return m.group(0)  # e.g. a docs page produced by the [[skill]] rewrite above
        return f"{m.group(1)}({gh(rel)}{frag})"

    text = re.sub(r"(\[[^\]]*\])\(([^)\s]+)\)", link, text)
    text = blockquotes_to_admonitions(text)
    note = (f'!!! info "Source"\n    [`skills/{name}/SKILL.md`]({gh(f"skills/{name}/SKILL.md")}) — this page is a '
            f"copy for reading; your AI agent uses the installed skill (see [Getting started](../getting-started.md)).\n")
    lines = text.split("\n")
    for i, line in enumerate(lines):
        if line.startswith("# "):
            lines.insert(i + 1, "\n" + note)
            break
    return escape_placeholders("\n".join(lines))


def main():
    out = LIB / "docs" / "skills"
    out.mkdir(parents=True, exist_ok=True)
    for skill in sorted(p for p in (LIB / "skills").iterdir() if (p / "SKILL.md").exists()):
        (out / f"{skill.name}.md").write_text(convert(skill))
        print(f"docs/skills/{skill.name}.md")


if __name__ == "__main__":
    main()
