#!/usr/bin/env bash
# claude-orchestrator-stack installer for macOS, Linux and WSL.
# Safe to run more than once. Run with --dry-run first to see the plan.
# On Windows, use install/install.ps1 instead.

set -o pipefail

STACK_VERSION="1.0.0"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
PROFILE="core"
DRY_RUN=0
FORCE=0
ONLY=""
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$CLAUDE_DIR/backups/stack-$STAMP"
LOG="$CLAUDE_DIR/stack-install.log"
REPORT="$CLAUDE_DIR/STACK-SETUP-REPORT.md"
APP_SKILLS_DIR="$REPO_DIR/dist/app-skills"
APP_SKILLS="prompt-builder ambition vibe-security-check cinematic-site-builder autoresearch-loop fable-playbook meeting-notes content-repurposer invoice-extractor"

RESULTS=()
MANUAL=()
FAILED=0
OS_NAME=""

usage() {
  cat <<'EOF'
Usage: install/install.sh [options]

Options:
  --profile core|full   core (default): router, own skills and agents, Superpowers,
                        Ponytail, Caveman, Graphify, find-skills, security-audit,
                        chrome-devtools MCP. full: core plus rtk, OmniRoute, anatomy,
                        humanizer, playwright MCP and the security scanners.
  --only <steps>        Run only these steps, comma separated:
                        config, plugins, skills, clis, mcp, app-skills
  --dry-run             Print what would happen. Change nothing.
  --force               Replace your copies of this stack's skills, agents and
                        TOOLKIT.md. Old copies go to ~/.claude/backups/ first.
  -h, --help            Show this help.

Environment:
  CLAUDE_CONFIG_DIR     Use this folder instead of ~/.claude (same as Claude Code).
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --profile=*) PROFILE="${1#*=}"; shift ;;
    --only) ONLY="${2:-}"; shift 2 ;;
    --only=*) ONLY="${1#*=}"; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$PROFILE" in
  core|full) ;;
  *) echo "Unknown profile: $PROFILE (use core or full)" >&2; exit 2 ;;
esac

if [ -n "$ONLY" ]; then
  for step in $(printf '%s' "$ONLY" | tr ',' ' '); do
    case "$step" in
      config|plugins|skills|clis|mcp|app-skills) ;;
      *) echo "Unknown step in --only: $step" >&2; exit 2 ;;
    esac
  done
fi

# ---------- helpers ----------
say() { printf '%s\n' "$*"; }
section() { printf '\n== %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
record() { # status item detail. Status: ok, skip, partial, failed, found, missing
  local status="$1"
  if [ "$DRY_RUN" -eq 1 ] && [ "$status" = "ok" ]; then status="plan"; fi
  RESULTS+=("$status|$2|$3")
  if [ "$status" = "failed" ]; then FAILED=$((FAILED + 1)); fi
  printf '  %-8s %s: %s\n' "$status" "$2" "$3"
}
manual() { MANUAL+=("$1"); }
want() { # is this step selected?
  [ -z "$ONLY" ] && return 0
  case ",$ONLY," in *",$1,"*) return 0 ;; esac
  return 1
}
full() { [ "$PROFILE" = "full" ]; }
run_logged() { # run a command with its output in the log, or print it in a dry run
  if [ "$DRY_RUN" -eq 1 ]; then say "  [dry-run] $*"; return 0; fi
  { printf '\n$ %s\n' "$*"; "$@" </dev/null; } >>"$LOG" 2>&1
}
ensure_dir() {
  if [ "$DRY_RUN" -eq 1 ]; then return 0; fi
  mkdir -p "$1"
}
backup() { # copy a file or folder into the backup folder, keeping its relative path
  local src="$1" rel
  [ -e "$src" ] || return 0
  if [ "$DRY_RUN" -eq 1 ]; then return 0; fi
  rel="${src#"$CLAUDE_DIR"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -R "$src" "$BACKUP_DIR/$rel"
}
node_ok_for_omniroute() { # needs >=22.22 <23, or >=24
  local v major rest minor
  v="$(node -v 2>/dev/null | sed 's/^v//')"
  [ -n "$v" ] || return 1
  major="${v%%.*}"; rest="${v#*.}"; minor="${rest%%.*}"
  case "$major" in ''|*[!0-9]*) return 1 ;; esac
  case "$minor" in ''|*[!0-9]*) minor=0 ;; esac
  if [ "$major" -ge 24 ]; then return 0; fi
  if [ "$major" -eq 22 ] && [ "$minor" -ge 22 ]; then return 0; fi
  return 1
}

# ---------- preflight ----------
preflight() {
  section "Preflight"
  case "$(uname -s)" in
    Darwin) OS_NAME="macOS" ;;
    Linux)
      if grep -qi microsoft /proc/version 2>/dev/null; then OS_NAME="Linux (WSL)"; else OS_NAME="Linux"; fi ;;
    MINGW*|MSYS*|CYGWIN*)
      say "This shell runs on Windows. Use install/install.ps1 in PowerShell instead."
      exit 1 ;;
    *) OS_NAME="$(uname -s)" ;;
  esac
  say "  OS: $OS_NAME | profile: $PROFILE | stack: $STACK_VERSION | config folder: $CLAUDE_DIR"
  [ "$DRY_RUN" -eq 1 ] && say "  Dry run: nothing will change."

  if ! have git; then
    say "  git is required. Install it, then run this again."
    exit 1
  fi
  if have claude; then record found "claude" "$(claude --version 2>/dev/null | head -1)"
  else
    record missing "claude" "plugins and MCP servers will be skipped"
    manual "Install Claude Code: curl -fsSL https://claude.ai/install.sh | bash (or npm install -g @anthropic-ai/claude-code with Node 22+). Sign in by running claude once. Then run this installer again."
  fi
  if have node; then record found "node" "$(node -v)"
  else
    record missing "node" "skills CLI, MCP servers and OmniRoute need it"
    manual "Install Node.js 22 LTS or newer (nodejs.org, or brew install node). Then run this installer again."
  fi
  if have uv; then record found "uv" "$(uv --version 2>/dev/null)"
  else
    record missing "uv" "Graphify and the scanners need it"
    manual "Install uv: curl -LsSf https://astral.sh/uv/install.sh | sh. Then run this installer again."
  fi

  if [ "$DRY_RUN" -eq 0 ]; then
    mkdir -p "$CLAUDE_DIR"
    : >"$LOG"
  fi
}

# ---------- step: config ----------
merge_router() {
  local target="$CLAUDE_DIR/CLAUDE.md" block="$REPO_DIR/global/CLAUDE.md"
  local start_re='^<!-- *TOOLKIT-ROUTER[: ]*START' end_re='^<!-- *TOOLKIT-ROUTER[: ]*END'
  local tmp
  if [ ! -f "$target" ]; then
    if [ "$DRY_RUN" -eq 0 ]; then cp "$block" "$target"; fi
    record ok "router" "created $target"
    return
  fi
  local starts ends
  starts="$(grep -Ec "$start_re" "$target")"
  ends="$(grep -Ec "$end_re" "$target")"
  if [ "$starts" -eq 0 ] && [ "$ends" -eq 0 ]; then
    if [ "$DRY_RUN" -eq 0 ]; then
      backup "$target"
      { printf '\n'; cat "$block"; } >>"$target"
    fi
    record ok "router" "appended the router block to your CLAUDE.md (backup kept)"
    return
  fi
  if [ "$starts" -ne 1 ] || [ "$ends" -ne 1 ]; then
    record failed "router" "found $starts start and $ends end markers in $target. Fix them by hand, then run again"
    return
  fi
  local start_line end_line
  start_line="$(grep -En "$start_re" "$target" | head -1 | cut -d: -f1)"
  end_line="$(grep -En "$end_re" "$target" | head -1 | cut -d: -f1)"
  if [ "$start_line" -ge "$end_line" ]; then
    record failed "router" "the END marker comes before the START marker in $target. Fix it by hand"
    return
  fi
  tmp="$(mktemp "${TMPDIR:-/tmp}/stack-claude-md.XXXXXX")" || { record failed "router" "could not make a temp file"; return; }
  awk -v blockfile="$block" -v sre="$start_re" -v ere="$end_re" '
    BEGIN { while ((getline line < blockfile) > 0) blk = blk line "\n" }
    $0 ~ sre { printf "%s", blk; skip = 1; next }
    skip && $0 ~ ere { skip = 0; next }
    !skip { print }
  ' "$target" >"$tmp"
  if cmp -s "$tmp" "$target"; then
    rm -f "$tmp"
    record skip "router" "already current"
    return
  fi
  if [ "$DRY_RUN" -eq 1 ]; then
    rm -f "$tmp"
    record ok "router" "replace the block between the markers"
    return
  fi
  backup "$target"
  cat "$tmp" >"$target"
  rm -f "$tmp"
  record ok "router" "replaced the block between the markers (backup kept)"
}

copy_item() { # kind source destination: install a file or a folder with skip/force logic
  local kind="$1" src="$2" dest="$3" name
  name="$(basename "$dest")"
  if [ ! -e "$dest" ]; then
    if [ "$DRY_RUN" -eq 0 ]; then cp -R "$src" "$dest"; fi
    record ok "$kind $name" "installed"
    return
  fi
  if diff -rq "$src" "$dest" >/dev/null 2>&1; then
    record skip "$kind $name" "already current"
    return
  fi
  if [ "$FORCE" -eq 1 ]; then
    if [ "$DRY_RUN" -eq 0 ]; then
      backup "$dest"
      rm -rf "$dest"
      cp -R "$src" "$dest"
    fi
    record ok "$kind $name" "replaced (backup kept)"
  else
    record skip "$kind $name" "yours differs, kept it (use --force to replace)"
  fi
}

step_config() {
  section "Config: router, registry, skills, agents"
  ensure_dir "$CLAUDE_DIR/agents"
  ensure_dir "$CLAUDE_DIR/skills"
  merge_router

  local toolkit="$CLAUDE_DIR/TOOLKIT.md"
  if [ ! -f "$toolkit" ]; then
    if [ "$DRY_RUN" -eq 0 ]; then cp "$REPO_DIR/global/TOOLKIT.md" "$toolkit"; fi
    record ok "TOOLKIT.md" "installed"
  elif cmp -s "$REPO_DIR/global/TOOLKIT.md" "$toolkit"; then
    record skip "TOOLKIT.md" "already current"
  elif [ "$FORCE" -eq 1 ]; then
    if [ "$DRY_RUN" -eq 0 ]; then backup "$toolkit"; cp "$REPO_DIR/global/TOOLKIT.md" "$toolkit"; fi
    record ok "TOOLKIT.md" "replaced (backup kept)"
  else
    if [ "$DRY_RUN" -eq 0 ]; then cp "$REPO_DIR/global/TOOLKIT.md" "$toolkit.new"; fi
    record skip "TOOLKIT.md" "yours has local changes, wrote TOOLKIT.md.new to compare"
  fi

  local f d
  for f in "$REPO_DIR"/global/agents/*.md; do
    copy_item "agent" "$f" "$CLAUDE_DIR/agents/$(basename "$f")"
  done
  for d in "$REPO_DIR"/global/skills/*/; do
    d="${d%/}"
    copy_item "skill" "$d" "$CLAUDE_DIR/skills/$(basename "$d")"
  done

  if [ "$DRY_RUN" -eq 0 ]; then
    printf 'claude-orchestrator-stack %s installed %s from %s\n' "$STACK_VERSION" "$STAMP" "$REPO_DIR" >"$CLAUDE_DIR/.claude-orchestrator-stack"
  fi
}

# ---------- step: plugins ----------
plugin_installed() {
  claude plugin list --json 2>/dev/null | grep -Eq "\"id\": *\"$1@"
}

install_plugin() { # name spec [marketplace-repo]
  local name="$1" spec="$2" mkt="${3:-}"
  if plugin_installed "$name"; then record skip "plugin $name" "already installed"; return; fi
  if [ -n "$mkt" ] && ! run_logged claude plugin marketplace add "$mkt"; then
    record failed "plugin $name" "could not add marketplace $mkt (see $LOG)"
    return
  fi
  if run_logged claude plugin install "$spec" -y; then
    record ok "plugin $name" "$spec"
  else
    record failed "plugin $name" "install failed (see $LOG)"
  fi
}

install_superpowers() {
  if plugin_installed superpowers; then record skip "plugin superpowers" "already installed"; return; fi
  if [ "$DRY_RUN" -eq 1 ]; then
    say "  [dry-run] claude plugin install superpowers@anthropic-plugin-directory -y"
    say "  [dry-run]   fallback: superpowers@claude-plugins-official, then obra/superpowers-marketplace"
    record ok "plugin superpowers" "would install"
    return
  fi
  local spec
  for spec in superpowers@anthropic-plugin-directory superpowers@claude-plugins-official; do
    if run_logged claude plugin install "$spec" -y; then record ok "plugin superpowers" "$spec"; return; fi
  done
  if run_logged claude plugin marketplace add obra/superpowers-marketplace &&
     run_logged claude plugin install superpowers@superpowers-marketplace -y; then
    record ok "plugin superpowers" "superpowers@superpowers-marketplace"
    return
  fi
  record failed "plugin superpowers" "all three sources failed (see $LOG)"
}

step_plugins() {
  section "Plugins"
  if ! have claude; then record skip "plugins" "Claude Code is not installed"; return; fi
  install_superpowers
  install_plugin ponytail ponytail@ponytail DietrichGebert/ponytail
  install_plugin caveman caveman@caveman JuliusBrussee/caveman
}

# ---------- step: skills from other repos ----------
install_skill_cli() { # folder-name source [skill-name]
  local name="$1" src="$2" sk="${3:-}"
  if [ -d "$CLAUDE_DIR/skills/$name" ] && [ "$FORCE" -eq 0 ]; then
    record skip "skill $name" "already installed"
    return
  fi
  local args
  args=(npx -y skills add "$src")
  if [ -n "$sk" ]; then args+=(--skill "$sk"); fi
  args+=(-g -a claude-code -y)
  if run_logged "${args[@]}"; then record ok "skill $name" "from $src"
  else record failed "skill $name" "skills CLI failed (see $LOG)"; fi
}

step_skills() {
  section "Skills from other repos"
  if ! have npx; then record skip "skills" "npx (Node.js) is not installed"; return; fi
  install_skill_cli find-skills vercel-labs/skills find-skills
  install_skill_cli security-audit https://github.com/cloudflare/security-audit-skill security-audit
  if full; then
    install_skill_cli anatomy wheresryan22/anatomy
    install_skill_cli humanizer blader/humanizer
  fi
}

# ---------- step: command-line tools ----------
uv_install() { # command package [extra uv args...]
  local cmd="$1" pkg="$2"; shift 2
  if have "$cmd"; then record skip "$cmd" "already installed"; return 0; fi
  if ! have uv; then record skip "$cmd" "uv is not installed"; return 1; fi
  if run_logged uv tool install "$@" "$pkg"; then record ok "$cmd" "uv tool install $pkg"; return 0; fi
  record failed "$cmd" "uv tool install $pkg failed (see $LOG)"
  return 1
}

step_clis() {
  section "Command-line tools"
  # Graphify
  if have graphify; then
    record skip "graphify" "already installed"
  elif have uv; then
    if run_logged uv tool install graphifyy; then
      local gbin="graphify"
      if [ "$DRY_RUN" -eq 0 ] && ! have graphify; then gbin="$(uv tool dir --bin 2>/dev/null)/graphify"; fi
      if run_logged "$gbin" install; then record ok "graphify" "installed and registered with Claude Code"
      else record failed "graphify" "installed, but 'graphify install' failed (see $LOG)"; fi
      if [ "$DRY_RUN" -eq 0 ] && ! have graphify; then
        manual "Add uv's tool folder to PATH so 'graphify' runs: uv tool update-shell, then open a new terminal."
      fi
    else
      record failed "graphify" "uv tool install graphifyy failed (see $LOG)"
    fi
  else
    record skip "graphify" "uv is not installed"
    manual "Install Graphify after uv: uv tool install graphifyy, then graphify install."
  fi

  if ! full; then return; fi

  # rtk
  if have rtk; then
    record skip "rtk" "already installed (check that 'rtk gain' works)"
  else
    local rtk_ok=1
    if have brew; then run_logged brew install rtk || rtk_ok=0
    else
      if [ "$DRY_RUN" -eq 1 ]; then
        say "  [dry-run] curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh"
      else
        { printf '\n$ rtk install script\n'; curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh; } >>"$LOG" 2>&1 </dev/null || rtk_ok=0
      fi
    fi
    if [ "$rtk_ok" -eq 1 ]; then
      if [ "$DRY_RUN" -eq 1 ] || have rtk; then
        if run_logged rtk init -g; then record ok "rtk" "installed and hooked into Claude Code"
        else record failed "rtk" "installed, but 'rtk init -g' failed (see $LOG)"; manual "Run: rtk init -g"; fi
      else
        record partial "rtk" "installed, but not on PATH yet"
        manual "Open a new terminal, then run: rtk init -g"
      fi
    else
      record failed "rtk" "install failed (see $LOG)"
    fi
  fi

  # OmniRoute
  if have omniroute; then
    record skip "omniroute" "already installed"
  elif ! have npm; then
    record skip "omniroute" "npm is not installed"
  elif ! node_ok_for_omniroute; then
    record skip "omniroute" "needs Node 22.22+ or 24+ (found $(node -v 2>/dev/null))"
    manual "Upgrade Node.js, then run: npm install -g omniroute"
  elif run_logged npm install -g omniroute; then
    record ok "omniroute" "installed. Start it with: omniroute"
  else
    record failed "omniroute" "npm install -g omniroute failed (see $LOG)"
    manual "If npm needs admin rights for global installs, fix npm's global folder (npm docs: resolving EACCES errors), then run: npm install -g omniroute"
  fi
  manual "Start OmniRoute (omniroute), open http://localhost:20128 and connect free-tier providers with their own API keys. Never run 'omniroute configure claude'."

  # Scanners
  uv_install semgrep semgrep
  uv_install skill-scanner cisco-ai-skill-scanner
  uv_install mcp-scanner cisco-ai-mcp-scanner --python 3.13
  local tool
  for tool in gitleaks osv-scanner; do
    if have "$tool"; then record skip "$tool" "already installed"
    elif have brew; then
      if run_logged brew install "$tool"; then record ok "$tool" "brew install $tool"
      else record failed "$tool" "brew install failed (see $LOG)"; fi
    else
      record skip "$tool" "no Homebrew"
      manual "Install $tool from its GitHub releases page (see TOOLKIT.md, Security scanners)."
    fi
  done
}

# ---------- step: MCP servers ----------
add_mcp() { # name package
  local name="$1" pkg="$2" out
  if [ "$DRY_RUN" -eq 1 ]; then
    say "  [dry-run] claude mcp add $name --scope user -- npx -y $pkg"
    record ok "mcp $name" "would add"
    return
  fi
  out="$(claude mcp add "$name" --scope user -- npx -y "$pkg" 2>&1 </dev/null)"
  local code=$?
  printf '\n$ claude mcp add %s\n%s\n' "$name" "$out" >>"$LOG"
  if [ $code -eq 0 ]; then record ok "mcp $name" "added for all projects"
  elif printf '%s' "$out" | grep -qi "already exists"; then record skip "mcp $name" "already configured"
  else record failed "mcp $name" "claude mcp add failed (see $LOG)"; fi
}

step_mcp() {
  section "MCP servers"
  if ! have claude; then record skip "mcp" "Claude Code is not installed"; return; fi
  add_mcp chrome-devtools chrome-devtools-mcp@latest
  if full; then add_mcp playwright @playwright/mcp@latest; fi
}

# ---------- step: zip skills for the Claude app ----------
step_app_skills() {
  section "Skills for the Claude app (chat)"
  if [ "$DRY_RUN" -eq 1 ]; then
    say "  [dry-run] zip $APP_SKILLS into $APP_SKILLS_DIR"
    record ok "app skills" "would package"
    return
  fi
  mkdir -p "$APP_SKILLS_DIR"
  local s made=0
  for s in $APP_SKILLS; do
    if have python3; then
      python3 -I - "$REPO_DIR/global/skills" "$s" "$APP_SKILLS_DIR/$s.zip" <<'PY' || continue
import os, sys, zipfile
root, name, out = sys.argv[1], sys.argv[2], sys.argv[3]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for folder, _, files in os.walk(os.path.join(root, name)):
        for f in sorted(files):
            full = os.path.join(folder, f)
            z.write(full, os.path.relpath(full, root))
PY
    elif have zip; then
      (cd "$REPO_DIR/global/skills" && zip -qr "$APP_SKILLS_DIR/$s.zip" "$s") || continue
    else
      record skip "app skills" "needs python3 or zip"
      return
    fi
    made=$((made + 1))
  done
  record ok "app skills" "$made zip files in $APP_SKILLS_DIR"
  manual "Upload the zip files in $APP_SKILLS_DIR as skills in the Claude app, so Claude chat follows the same prompt rules. Optional: upload the SENTINEL audit skill from https://github.com/shreyas-tech7/sentinel (skill/ folder) for deep audits in chat."
}

# ---------- report ----------
write_report() {
  if [ "$DRY_RUN" -eq 1 ]; then
    section "Dry run finished"
    say "  Nothing changed. Run again without --dry-run to install."
    return
  fi
  local installed="" failed_items="" r status item detail i=1
  {
    printf '# Stack setup report\n\n'
    printf -- '- Stack: claude-orchestrator-stack %s\n' "$STACK_VERSION"
    printf -- '- Date: %s\n' "$STAMP"
    printf -- '- OS: %s\n' "$OS_NAME"
    printf -- '- Profile: %s\n' "$PROFILE"
    printf -- '- Config folder: %s\n' "$CLAUDE_DIR"
    printf -- '- Repo: %s\n' "$REPO_DIR"
    printf -- '- Log: %s\n\n' "$LOG"
    printf '## Results\n\n| Status | Item | Detail |\n|---|---|---|\n'
    for r in "${RESULTS[@]}"; do
      status="${r%%|*}"; r="${r#*|}"; item="${r%%|*}"; detail="${r#*|}"
      printf '| %s | %s | %s |\n' "$status" "$item" "$detail"
      case "$status" in
        ok) installed="$installed $item," ;;
        failed) failed_items="$failed_items $item," ;;
      esac
    done
    printf '\n## Manual steps\n\n'
    if [ "${#MANUAL[@]}" -eq 0 ]; then printf 'None.\n'; fi
    for r in "${MANUAL[@]}"; do printf '%s. %s\n' "$i" "$r"; i=$((i + 1)); done
    printf '\n## Next steps\n\n'
    printf -- '- Run the checks: bash %s/install/verify.sh --profile %s\n' "$REPO_DIR" "$PROFILE"
    printf -- '- Open Claude Code in a project and run /project-init.\n'
    printf -- '- Read %s/docs/02-workflow-cycle.md for the daily loop.\n' "$REPO_DIR"
    installed="${installed%,}"
    failed_items="${failed_items%,}"
    printf '\n## Handover prompt for Claude chat\n\n```text\n'
    printf 'I installed claude-orchestrator-stack %s on %s with the %s profile.\n' "$STACK_VERSION" "$OS_NAME" "$PROFILE"
    printf 'Installed or updated:%s\n' "${installed:- nothing new}"
    printf 'Failed:%s\n' "${failed_items:- none}"
    printf 'Walk me through the manual steps one at a time, then help me plan my first project with the prompt-builder rules. Do not ask me questions you can answer from this message.\n'
    printf '```\n'
  } >"$REPORT"
  section "Done"
  say "  Report: $REPORT"
  if [ "$FAILED" -gt 0 ]; then say "  $FAILED item(s) failed. See the report and $LOG."; fi
}

# ---------- main ----------
preflight
want config && step_config
want plugins && step_plugins
want skills && step_skills
want clis && step_clis
want mcp && step_mcp
want app-skills && step_app_skills
write_report

if [ "$FAILED" -gt 0 ]; then exit 1; fi
exit 0
