#!/usr/bin/env bash
# Scans a folder for personal data and secrets before you publish it. Changes nothing.
# Usage: scripts/privacy-scan.sh [folder]   (default: this repo)
#
# Optional: list personal words, one per line, in .privacy-denylist at the root of the
# scanned folder: your name, your handle, your city, private project or client names.
# That file is git-ignored, so the words never get published.

set -o pipefail

ROOT="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
DENY="$ROOT/.privacy-denylist"
FOUND=0

search() { # regex, then optional grep -v filter
  grep -rInE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist \
    --exclude=.privacy-denylist --exclude=privacy-scan.sh "$1" "$ROOT" 2>/dev/null |
    { if [ -n "${2:-}" ]; then grep -vE "$2"; else cat; fi; } | head -20
}
report() { # title, results
  if [ -n "$2" ]; then
    printf '%s:\n' "$1"
    printf '%s\n' "$2" | sed 's/^/  /'
    FOUND=$((FOUND + 1))
  fi
}

echo "Privacy scan of $ROOT"

report "Email addresses" "$(search '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' 'noreply@|@example\.(com|org)|git@github\.com')"
report "Home folder paths with a user name" "$(search '/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+|[A-Za-z]:\\\\Users\\\\[A-Za-z0-9._-]+' '/home/node')"
report "Key or token shapes" "$(search 'sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|AKIA[0-9A-Z]{16}|xox[abprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{35}')"
report "Private key blocks" "$(search '-----BEGIN [A-Z ]*PRIVATE KEY-----')"
report "IP addresses" "$(search '([0-9]{1,3}\.){3}[0-9]{1,3}' '127\.0\.0\.1|0\.0\.0\.0')"

if [ -f "$DENY" ]; then
  words="$(grep -vE '^\s*(#|$)' "$DENY")"
  if [ -n "$words" ]; then
    # One joined regex: the grep in Git for Windows crashes on -i with several patterns.
    pattern="$(printf '%s\n' "$words" | tr -d '\r' | sed 's/[][\\.*^$+?(){}|]/\\&/g' | paste -sd '|' -)"
    hits="$(grep -rIniE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist --exclude=.privacy-denylist "$pattern" "$ROOT" 2>/dev/null)"
    if [ $? -gt 1 ]; then
      echo "The denylist search failed, so this scan is not complete."
      FOUND=$((FOUND + 1))
    fi
    report "Words from .privacy-denylist" "$(printf '%s' "$hits" | head -40)"
  fi
else
  echo "Tip: add personal words to $DENY (git-ignored) for a deeper scan."
fi

if command -v gitleaks >/dev/null 2>&1; then
  if ! gitleaks dir "$ROOT" --no-banner --redact >/dev/null 2>&1; then
    echo "gitleaks found possible secrets. Run: gitleaks dir \"$ROOT\" --redact"
    FOUND=$((FOUND + 1))
  fi
else
  echo "Tip: install gitleaks for a stronger secret scan."
fi

if [ "$FOUND" -eq 0 ]; then
  echo "Nothing found."
  exit 0
fi
echo "$FOUND kind(s) of finding. Review each line before you publish."
exit 1
