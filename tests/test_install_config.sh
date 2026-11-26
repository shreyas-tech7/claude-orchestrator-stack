#!/usr/bin/env bash
# Tests for the config step of install/install.sh. Uses a temp CLAUDE_CONFIG_DIR, so your real ~/.claude is never touched.
# Run: bash tests/test_install_config.sh

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INSTALL="$REPO_DIR/install/install.sh"
PASS=0
FAIL=0
WORK="$(mktemp -d "${TMPDIR:-/tmp}/stack-test.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

check() { # description command...
  local desc="$1"; shift
  if "$@"; then PASS=$((PASS + 1)); printf '  ok    %s\n' "$desc"
  else FAIL=$((FAIL + 1)); printf '  FAIL  %s\n' "$desc"; fi
}
fresh() { # new empty config folder
  CFG="$WORK/$1"
  rm -rf "$CFG"
  mkdir -p "$CFG"
  export CLAUDE_CONFIG_DIR="$CFG"
}
run_config() { "$BASH" "$INSTALL" --only config "$@" >"$WORK/out.txt" 2>&1; }
count() { grep -Ec "$1" "$2"; }

echo "1. fresh install"
fresh fresh
run_config
check "exit code 0" test $? -eq 0
check "CLAUDE.md has one start marker" test "$(count '^<!-- *TOOLKIT-ROUTER[: ]*START' "$CFG/CLAUDE.md")" -eq 1
check "TOOLKIT.md installed" test -f "$CFG/TOOLKIT.md"
check "three agents installed" test "$(find "$CFG/agents" -name '*.md' | wc -l | tr -d ' ')" -eq 3
check "prompt-builder skill installed" test -f "$CFG/skills/prompt-builder/SKILL.md"
check "version stamp written" test -f "$CFG/.claude-orchestrator-stack"

echo "2. second run changes nothing"
before="$(cd "$CFG" && find . -type f -not -path './backups/*' -not -name 'stack-install.log' -not -name 'STACK-SETUP-REPORT.md' -not -name '.claude-orchestrator-stack' -exec cksum {} + | sort)"
run_config
after="$(cd "$CFG" && find . -type f -not -path './backups/*' -not -name 'stack-install.log' -not -name 'STACK-SETUP-REPORT.md' -not -name '.claude-orchestrator-stack' -exec cksum {} + | sort)"
check "files are identical" test "$before" = "$after"
check "router reported as current" grep -q "router: already current" "$WORK/out.txt"
check "no backup folder made" test ! -d "$CFG/backups"

echo "3. existing CLAUDE.md without markers keeps the user's text"
fresh nomarkers
printf '# My rules\n- Always use tabs.\n' >"$CFG/CLAUDE.md"
run_config
check "user text still first" test "$(head -1 "$CFG/CLAUDE.md")" = "# My rules"
check "user rule kept" grep -q "Always use tabs" "$CFG/CLAUDE.md"
check "router block appended" grep -q "TOOLKIT-ROUTER:END" "$CFG/CLAUDE.md"
check "backup made" test -n "$(find "$CFG/backups" -name CLAUDE.md 2>/dev/null)"

echo "4. old router block is replaced, text around it is kept"
fresh oldblock
printf 'TOP LINE\n<!-- TOOLKIT-ROUTER START -->\nold router text\n<!-- TOOLKIT-ROUTER END -->\nBOTTOM LINE\n' >"$CFG/CLAUDE.md"
run_config
check "old text removed" test "$(count 'old router text' "$CFG/CLAUDE.md")" -eq 0
check "top line kept" test "$(head -1 "$CFG/CLAUDE.md")" = "TOP LINE"
check "bottom line kept" test "$(tail -1 "$CFG/CLAUDE.md")" = "BOTTOM LINE"
check "new block present once" test "$(count '^<!-- *TOOLKIT-ROUTER[: ]*START' "$CFG/CLAUDE.md")" -eq 1

echo "5. broken markers leave the file alone"
fresh broken
printf 'keep me\n<!-- TOOLKIT-ROUTER:START -->\nno end marker here\n' >"$CFG/CLAUDE.md"
cp "$CFG/CLAUDE.md" "$WORK/broken-before"
run_config
check "exit code 1" test $? -eq 1
check "file unchanged" cmp -s "$CFG/CLAUDE.md" "$WORK/broken-before"

echo "6. a changed skill is kept, unless --force"
fresh force
run_config
printf '\nmy local edit\n' >>"$CFG/skills/notes/SKILL.md"
printf '\n- my registry line\n' >>"$CFG/TOOLKIT.md"
run_config
check "local skill edit kept" grep -q "my local edit" "$CFG/skills/notes/SKILL.md"
check "TOOLKIT.md.new written" test -f "$CFG/TOOLKIT.md.new"
check "local registry line kept" grep -q "my registry line" "$CFG/TOOLKIT.md"
run_config --force
check "skill replaced with --force" test "$(count 'my local edit' "$CFG/skills/notes/SKILL.md")" -eq 0
check "old skill backed up" test -n "$(grep -rl 'my local edit' "$CFG/backups" 2>/dev/null)"

echo "7. dry run changes nothing"
fresh dry
"$BASH" "$INSTALL" --only config --dry-run >"$WORK/out.txt" 2>&1
check "exit code 0" test $? -eq 0
check "no files written" test -z "$(find "$CFG" -mindepth 1 -not -name '.claude.json*' -not -path "$CFG/backups*" | head -1)"

echo "8. bad options are rejected"
"$BASH" "$INSTALL" --profile huge >/dev/null 2>&1
check "unknown profile exits 2" test $? -eq 2
"$BASH" "$INSTALL" --only nothing >/dev/null 2>&1
check "unknown step exits 2" test $? -eq 2

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
