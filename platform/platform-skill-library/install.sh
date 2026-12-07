#!/usr/bin/env bash
# install.sh — install the TIBCO Platform Skill Library for your AI tool(s).
#
#   ./install.sh                         # into the current folder (project install), for all tools
#   ./install.sh --project ~/my-project  # into another project
#   ./install.sh --user                  # into your user profile (available in every project)
#   ./install.sh --for claude            # only Claude Code's folder
#   ./install.sh --link                  # symlink instead of copy (update later with `git pull`)
#
# --for takes a comma-separated list:
#   agents   .agents/skills   GitHub Copilot, OpenAI Codex, Cursor, Gemini CLI (shared Agent Skills folder)
#   claude   .claude/skills   Claude Code (also read by GitHub Copilot)
#   copilot  .github/skills   GitHub Copilot (project) / ~/.copilot/skills (user)
#   all      agents,claude    (default)
#
# Nothing existing is overwritten unless you pass --force. Uses bash + coreutils only.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE=project
DEST="$PWD"
FOR=all
LINK=false
FORCE=false

usage() { sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --project) DEST="${2:?--project needs a folder}"; shift 2 ;;
    --user)    MODE=user; shift ;;
    --for)     FOR="${2:?--for needs a value}"; shift 2 ;;
    --link)    LINK=true; shift ;;
    --force)   FORCE=true; shift ;;
    -h|--help) usage 0 ;;
    *) echo "unknown option: $1" >&2; usage 2 ;;
  esac
done

[ -d "$SRC/skills/tibco-platform-connect" ] || { echo "run this from the platform-skill-library folder" >&2; exit 2; }
[ "$FOR" = all ] && FOR=agents,claude

if [ "$MODE" = user ]; then
  ROOT="$HOME"
else
  mkdir -p "$DEST"
  ROOT="$(cd "$DEST" && pwd)"
  [ "$ROOT" = "$SRC" ] && { echo "choose a project folder other than the library itself (--project <dir>)" >&2; exit 2; }
fi

TARGETS=()
IFS=',' read -r -a WANT <<< "$FOR"
for t in "${WANT[@]}"; do
  case "$t" in
    agents)  TARGETS+=(".agents/skills") ;;
    claude)  TARGETS+=(".claude/skills") ;;
    copilot) if [ "$MODE" = user ]; then TARGETS+=(".copilot/skills"); else TARGETS+=(".github/skills"); fi ;;
    *) echo "unknown --for value: $t (agents, claude, copilot, all)" >&2; exit 2 ;;
  esac
done

install_skills() {  # $1 = target folder relative to ROOT
  local dir="$ROOT/$1" s name
  mkdir -p "$dir"
  for s in "$SRC"/skills/*/; do
    name="$(basename "$s")"
    if [ -e "$dir/$name" ] || [ -L "$dir/$name" ]; then
      if [ "$FORCE" = true ]; then rm -rf "${dir:?}/$name"; else echo "  skip   $1/$name (exists; --force to replace)"; continue; fi
    fi
    if [ "$LINK" = true ]; then ln -s "${s%/}" "$dir/$name"; else cp -R "${s%/}" "$dir/$name"; fi
    find "$dir/$name" -name '__pycache__' -prune -exec rm -rf {} + 2>/dev/null || true
    echo "  added  $1/$name"
  done
}

copy_doc() {  # $1 = source file, $2 = destination name, $3 = skills folder to point at
  local out="$ROOT/$2"
  if [ -e "$out" ] && [ "$FORCE" != true ]; then
    out="$ROOT/${2%.md}.tibco-platform.md"
    echo "  note   $2 exists — wrote ${out##*/} instead; reference it from your $2"
  else
    echo "  added  $2"
  fi
  sed -e "s#\](skills/#](${3}/#g" -e "s#\`skills/#\`${3}/#g" "$SRC/$1" > "$out"
}

show() {  # $1 = path under ROOT ('' = ROOT itself), printed so that it can be pasted into a shell from any folder
  if [ "$MODE" = user ]; then printf '%s' "~${1:+/$1}"; return; fi
  local p="$ROOT${1:+/$1}"
  case "$p" in *[[:space:]]*) printf '"%s"' "$p" ;; *) printf '%s' "$p" ;; esac
}

echo "Installing TIBCO Platform Skill Library ($MODE) into $ROOT"
for t in "${TARGETS[@]}"; do install_skills "$t"; done

PRIMARY="${TARGETS[0]}"
HELPERS="$PRIMARY/tibco-platform-connect/scripts"
if [ "$MODE" = project ]; then
  copy_doc AGENTS.md AGENTS.md "$PRIMARY"
  CLAUDE_DIR="$PRIMARY"; for t in "${TARGETS[@]}"; do [ "$t" = .claude/skills ] && CLAUDE_DIR="$t"; done
  copy_doc CLAUDE.md CLAUDE.md "$CLAUDE_DIR"
  copy_doc GEMINI.md GEMINI.md "$PRIMARY"
  if [ -e "$ROOT/.mcp.json" ] && [ "$FORCE" != true ]; then
    echo "  note   .mcp.json exists — merge the servers with: python3 $PRIMARY/tibco-platform-connect/scripts/mcp_config.py --tool claude --write"
  else
    cp "$SRC/.mcp.json" "$ROOT/.mcp.json"; echo "  added  .mcp.json"
  fi
  cp "$SRC/tibco-platform.env.example" "$ROOT/tibco-platform.env.example"; echo "  added  tibco-platform.env.example"
  touch "$ROOT/.gitignore"
  for pat in tibco-platform.env tibco-rca-reports/; do
    grep -qxF "$pat" "$ROOT/.gitignore" || { echo "$pat" >> "$ROOT/.gitignore"; echo "  added  $pat to .gitignore"; }
  done
  ENV_HINT="cd $(show '') && cp tibco-platform.env.example tibco-platform.env   # then fill in PLATFORM_BASE_URL and PLATFORM_TOKEN"
  START_HINT="Start your AI tool in $ROOT"
else
  CFG="${XDG_CONFIG_HOME:-$HOME/.config}/tibco-platform"
  mkdir -p "$CFG"
  if [ ! -e "$CFG/tibco-platform.env" ]; then
    (umask 077; cp "$SRC/tibco-platform.env.example" "$CFG/tibco-platform.env")
    echo "  added  $CFG/tibco-platform.env (mode 600)"
  fi
  ENV_HINT="edit $CFG/tibco-platform.env   # fill in PLATFORM_BASE_URL and PLATFORM_TOKEN"
  START_HINT="Start your AI tool in any project"
fi

echo
echo "The skills are in these folders. Their names start with a dot, so ls and the Finder hide them"
echo "(use ls -a, or Cmd+Shift+. in the Finder):"
for t in "${TARGETS[@]}"; do echo "  $(show "$t")"; done

cat <<EOF

Next steps
  1. In TIBCO Control Plane: Settings > enable the MCP servers, then Settings > OAuth Token > Generate.
  2. $ENV_HINT
  3. Test:  source $(show "$HELPERS/preflight.sh") && tp_status
  4. Optional — native MCP tools:  python3 $(show "$HELPERS/mcp_config.py") --tool <your-tool>
  5. $START_HINT and ask: "Give me an overview of my TIBCO Platform".
EOF
