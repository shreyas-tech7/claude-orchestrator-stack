# RUNBOOK.md

This repo is an install kit. Nothing runs as a server.

## Start
- Any agent, one project: `python3 scripts/adopt.py <project> --agent <tool> --skills --dry-run`, then again without `--dry-run`
- Claude Code, preview: `bash install/install.sh --profile full --dry-run`
- Claude Code, install: `bash install/install.sh --profile full`
- Windows: `powershell -ExecutionPolicy Bypass -File install\install.ps1 -Profile full`

## Stop
Nothing keeps running after the installer ends.

## Check health
- Machine: `bash install/verify.sh --profile full` or `install\verify.ps1 -Profile full`
- Repo: run the commands under "Commands" in AGENTS.md. CI runs the same ones.

## Release
1. Add a line to `CHANGELOG.md`.
2. Run every check in AGENTS.md Part C.
3. Merge to main. CI must be green.
4. Make a GitHub release by hand if you want a version tag.

## Roll back
- Repo: revert the merge commit on main.
- Project: `adopt.py` only adds text and files. Undo it with git.
- Machine: the installer saves a backup before every change in the `backups` folder inside the Claude config folder. Copy the file you want back from there. See `docs/12-troubleshooting.md`.

## Rotate a key
This repo holds no keys. The automation hub template reads keys from its own `.env`. To rotate one, make a new key in the provider dashboard, put it in `.env`, then revoke the old key. The owner does these steps.

## Common errors
- A tool is not on PATH after install: open a new terminal, then run the verify script again.
- The link check warns on a URL: the site may block bots. Open it in a browser before you change the catalog.
- Style check fails: remove the dash, semicolon or filler word it names. See `docs/11-writing-style.md`.
