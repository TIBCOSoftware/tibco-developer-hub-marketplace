#!/usr/bin/env bash
# preflight.sh — shared connection setup for the TIBCO Platform Skill Library.
#
# SOURCE it (do not execute it) before a skill talks to the platform:
#     source <skills-dir>/tibco-platform-connect/scripts/preflight.sh
#
# Works in bash and zsh, from any working directory.
#
# Configuration is read from environment variables. Variables that are already exported win;
# anything missing is loaded from the first env file found:
#   1. $TP_ENV_FILE                                        (explicit override)
#   2. ./tibco-platform.env, then each parent directory up to /
#   3. ${XDG_CONFIG_HOME:-$HOME/.config}/tibco-platform/tibco-platform.env
#
#   PLATFORM_BASE_URL   Control Plane subscription URL, e.g. https://<subscription>.<region>.my.tibco.com
#   PLATFORM_TOKEN      TIBCO Platform API access token (sent as "Authorization: Bearer ...")
#   TP_CLI_PROFILE      tibcop CLI profile name                  (optional — CLI flows)
#   TP_KUBECONFIG       kubeconfig for the data-plane cluster    (optional — kubectl flows)
#   TP_KUBE_CONTEXT     expected kubectl context name            (optional — mismatch warning)
#
# Defines:
#   tp_mcp <cp|o11y|flogo|bw> <tool> ['<json>']   call a TIBCO Platform MCP tool (also --list, --schema <tool>)
#   tp_api <METHOD> <path> ['<json>'|@file]       call the TIBCO Platform REST API
#   tp_cli_check [profile]                        verify the tibcop CLI + profile login
#   tp_kube_check                                 show the active kubectl context and verify it answers
#   tp_status                                     one-line summary of what is configured
#
# Secrets are never printed.

TP_SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]:-${(%):-%x}}")" 2>/dev/null && pwd)"
TP_SKILLS_DIR="$(cd "$TP_SCRIPTS/../.." 2>/dev/null && pwd)"
export TP_SCRIPTS TP_SKILLS_DIR

_tp_find_env_file() {
  if [ -n "${TP_ENV_FILE:-}" ]; then
    [ -f "$TP_ENV_FILE" ] && { printf '%s\n' "$TP_ENV_FILE"; return 0; }
    echo "ERROR: TP_ENV_FILE=$TP_ENV_FILE does not exist." >&2
    return 1
  fi
  local d="$PWD"
  while :; do
    [ -f "$d/tibco-platform.env" ] && { printf '%s\n' "$d/tibco-platform.env"; return 0; }
    [ "$d" = "/" ] && break
    d="$(dirname "$d")"
  done
  local user_cfg="${XDG_CONFIG_HOME:-$HOME/.config}/tibco-platform/tibco-platform.env"
  [ -f "$user_cfg" ] && { printf '%s\n' "$user_cfg"; return 0; }
  return 1
}

# Load the env file without overriding variables the user already exported.
_tp_load_env_file() {
  local f="$1" line key val
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line#"${line%%[![:space:]]*}"}"
    case "$line" in ''|'#'*) continue ;; esac
    line="${line#export }"
    key="${line%%=*}"
    val="${line#*=}"
    case "$key" in *[!A-Za-z0-9_]*|'') continue ;; esac
    val="${val%$'\r'}"
    case "$val" in
      \"*\") val="${val#\"}"; val="${val%\"}" ;;
      \'*\') val="${val#\'}"; val="${val%\'}" ;;
    esac
    if [ -z "$(eval "printf '%s' \"\${$key:-}\"")" ]; then
      export "$key=$val"
    fi
  done < "$f"
}

TP_ENV_LOADED=""
if _tp_env="$(_tp_find_env_file)"; then
  _tp_load_env_file "$_tp_env"
  TP_ENV_LOADED="$_tp_env"
fi
unset _tp_env
export TP_ENV_LOADED

if [ -z "${PLATFORM_BASE_URL:-}" ] || [ -z "${PLATFORM_TOKEN:-}" ]; then
  echo "WARN: PLATFORM_BASE_URL and/or PLATFORM_TOKEN are not set." >&2
  echo "      Copy tibco-platform.env.example to tibco-platform.env and fill it in, or export them." >&2
  echo "      See the tibco-platform-connect skill." >&2
else
  PLATFORM_BASE_URL="${PLATFORM_BASE_URL%/}"   # avoid //cp/mcp
  export PLATFORM_BASE_URL PLATFORM_TOKEN
fi

# Point kubectl/helm at the data-plane cluster only if the file really exists: exporting a missing
# KUBECONFIG makes kubectl silently fall back to another cluster and return plausible-but-wrong data.
if [ -n "${TP_KUBECONFIG:-}" ]; then
  if [ -f "$TP_KUBECONFIG" ]; then
    export KUBECONFIG="$TP_KUBECONFIG"
  else
    echo "ERROR: TP_KUBECONFIG=$TP_KUBECONFIG does not exist — KUBECONFIG left unchanged." >&2
  fi
fi

tp_mcp() {
  python3 "$TP_SCRIPTS/tp_mcp.py" "$@"
}

tp_api() {
  python3 "$TP_SCRIPTS/tp_api.py" "$@"
}

# tp_cli_check [profile] — non-zero (with guidance) if tibcop is missing or the profile needs a login.
tp_cli_check() {
  local profile="${1:-${TP_CLI_PROFILE:-}}"
  if ! command -v tibcop >/dev/null 2>&1; then
    echo "ERROR: tibcop CLI not found on PATH. Install it from the Control Plane UI (Help > Download CLI)." >&2
    return 2
  fi
  if [ -z "$profile" ]; then
    echo "ERROR: no CLI profile given. Pass one or set TP_CLI_PROFILE (list them with: tibcop list-profiles)." >&2
    return 2
  fi
  if ! tibcop list-profiles 2>/dev/null | grep -qE "Profile Name: ${profile}([[:space:]]|\$)"; then
    echo "WARN: tibcop profile '$profile' is not configured. Run: tibcop initialize" >&2
    return 1
  fi
  # A cheap read that forces a token refresh; fails clearly when the refresh token has expired.
  if ! tibcop tplatform:list-dataplanes --profile "$profile" >/dev/null 2>&1; then
    echo "WARN: tibcop profile '$profile' token is invalid/expired. Run: tibcop login --profile \"$profile\"" >&2
    return 1
  fi
  echo "OK: tibcop profile '$profile' is logged in."
}

# tp_kube_check — show which cluster kubectl talks to, and make sure it answers.
tp_kube_check() {
  if ! command -v kubectl >/dev/null 2>&1; then
    echo "ERROR: kubectl not found on PATH." >&2
    return 2
  fi
  local ctx
  ctx="$(kubectl config current-context 2>/dev/null)" || {
    echo "ERROR: no current kubectl context. Set TP_KUBECONFIG or see the tibco-platform-connect skill." >&2
    return 1
  }
  echo "kubectl context: $ctx${KUBECONFIG:+  (KUBECONFIG=$KUBECONFIG)}"
  if [ -n "${TP_KUBE_CONTEXT:-}" ] && [ "$ctx" != "$TP_KUBE_CONTEXT" ]; then
    echo "WARN: expected context '$TP_KUBE_CONTEXT' but the active one is '$ctx'." >&2
    return 1
  fi
  if ! kubectl get --raw /readyz >/dev/null 2>&1 && ! kubectl get ns >/dev/null 2>&1; then
    echo "ERROR: the cluster behind '$ctx' does not answer (expired credentials, VPN, or sandboxed shell?)." >&2
    return 1
  fi
  echo "OK: cluster reachable."
}

tp_status() {
  local host="${PLATFORM_BASE_URL#*://}"
  echo "env file:        ${TP_ENV_LOADED:-(none found — using exported variables only)}"
  echo "Control Plane:   ${host:-(PLATFORM_BASE_URL not set)}"
  echo "API token:       $([ -n "${PLATFORM_TOKEN:-}" ] && echo "set (${#PLATFORM_TOKEN} chars)" || echo 'NOT set')"
  echo "CLI profile:     ${TP_CLI_PROFILE:-(not set)}"
  echo "kubeconfig:      ${TP_KUBECONFIG:-(current kubectl context)}"
  echo "skills dir:      $TP_SKILLS_DIR"
}
