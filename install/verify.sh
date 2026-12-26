#!/usr/bin/env bash
# Checks that claude-orchestrator-stack is installed. Changes nothing.
# Usage: install/verify.sh [--profile core|full]
# Exit code 0 when every required item is present, 1 otherwise.

PROFILE="core"
case "${1:-}" in
  --profile) PROFILE="${2:-core}" ;;
  --profile=*) PROFILE="${1#*=}" ;;
  -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
esac

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
MISSING=0
PLUGINS_JSON=""

have() { command -v "$1" >/dev/null 2>&1; }
line() { printf '  %-8s %s\n' "$1" "$2"; }
need() { # label test...
  local label="$1"; shift
  if "$@" >/dev/null 2>&1; then line OK "$label"
  else line MISSING "$label"; MISSING=$((MISSING + 1)); fi
}
want() { # optional item: report only
  local label="$1"; shift
  if "$@" >/dev/null 2>&1; then line OK "$label"; else line INFO "$label (not installed)"; fi
}
full_need() { if [ "$PROFILE" = "full" ]; then need "$@"; else want "$@"; fi; }
# The check functions below run through need/want/full_need ("$@"), which shellcheck cannot see.
# shellcheck disable=SC2317,SC2329
has_plugin() { printf '%s' "$PLUGINS_JSON" | grep -Eq "\"id\": *\"$1@"; }
# shellcheck disable=SC2317,SC2329
mcp_has() { printf '%s' "$MCP_LIST" | grep -q "$1"; }
# shellcheck disable=SC2317,SC2329
router_ok() {
  grep -Eq '^<!-- *TOOLKIT-ROUTER[: ]*START' "$CLAUDE_DIR/CLAUDE.md" &&
    grep -Eq '^<!-- *TOOLKIT-ROUTER[: ]*END' "$CLAUDE_DIR/CLAUDE.md"
}

echo "claude-orchestrator-stack verify (profile: $PROFILE, config folder: $CLAUDE_DIR)"

echo "Config"
need "router block in CLAUDE.md" router_ok
need "TOOLKIT.md" test -f "$CLAUDE_DIR/TOOLKIT.md"
for f in "$REPO_DIR"/global/agents/*.md; do
  need "agent $(basename "$f" .md)" test -f "$CLAUDE_DIR/agents/$(basename "$f")"
done
for d in "$REPO_DIR"/global/skills/*/; do
  d="$(basename "$d")"
  need "skill $d" test -f "$CLAUDE_DIR/skills/$d/SKILL.md"
done

echo "Plugins"
if have claude; then
  PLUGINS_JSON="$(claude plugin list --json 2>/dev/null)"
  need "superpowers" has_plugin superpowers
  need "ponytail" has_plugin ponytail
  need "caveman" has_plugin caveman
else
  line MISSING "Claude Code (claude) is not on PATH"
  MISSING=$((MISSING + 1))
fi

echo "Skills from other repos"
need "find-skills" test -f "$CLAUDE_DIR/skills/find-skills/SKILL.md"
need "security-audit" test -f "$CLAUDE_DIR/skills/security-audit/SKILL.md"
full_need "anatomy" test -f "$CLAUDE_DIR/skills/anatomy/SKILL.md"
full_need "humanizer" test -f "$CLAUDE_DIR/skills/humanizer/SKILL.md"

echo "Command-line tools"
need "graphify" have graphify
full_need "rtk" have rtk
full_need "omniroute" have omniroute
full_need "semgrep" have semgrep
full_need "skill-scanner" have skill-scanner
full_need "mcp-scanner" have mcp-scanner
want "gitleaks" have gitleaks
want "osv-scanner" have osv-scanner

echo "MCP servers"
if have claude; then
  MCP_LIST="$(claude mcp list 2>/dev/null)"
  need "chrome-devtools" mcp_has chrome-devtools
  full_need "playwright" mcp_has playwright
fi

if [ "$MISSING" -eq 0 ]; then
  echo "All required items are present."
  exit 0
fi
echo "$MISSING required item(s) missing. Run install/install.sh --profile $PROFILE, then check again."
exit 1
