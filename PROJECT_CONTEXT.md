# PROJECT_CONTEXT.md

Keep this file under 80 lines. Agents read it after AGENTS.md.

## What it is
A public install kit for Claude Code. It adds a skill router, a tool registry, skills, subagents, prompts and project templates to a machine.
Installers run on macOS, Linux, WSL and Windows.

## Status
Version 1.0.0, released 2026-11-26. CI is green on main.
Triage: Maintain.

## Stack
- Bash and PowerShell installers.
- Python 3 standard library for repo checks and the hub model client.
- Markdown for skills, prompts and docs.
- GitHub Actions for CI on Linux, macOS and Windows.

## Commands
- Repo checks: `python3 scripts/check-repo.py`
- Installer tests: `bash tests/test_install_config.sh` and `./tests/test_install_config.ps1`
- Hub tests: `python3 -m unittest discover -s templates/automation-hub/execution -p "test_*.py"`
- Shell lint: `shellcheck install/*.sh tests/*.sh scripts/*.sh`
- Privacy scan: `bash scripts/privacy-scan.sh`
- Link check: `python3 scripts/check-links.py` (needs network)
- Dry run: `bash install/install.sh --profile full --dry-run`

## Layout
- `global/`: the product. Copied into the Claude config folder.
- `install/`: installers and verify scripts.
- `tests/`: installer tests with a temporary config folder.
- `scripts/`: checks.
- `prompts/`, `templates/`, `docs/`, `resources/`: content.

## Rules for this project
- Keep the bash and PowerShell scripts in step.
- Edit `resources/catalog.json`, then rebuild `resources/repos.md` with `python3 scripts/check-repo.py --write-repos`.
- No personal data in any file. The repo is public.
- Follow `docs/11-writing-style.md`. CI fails on dashes, semicolons and filler words.

## Next work
1. Pin the gitleaks Docker image to a version instead of `latest`.
2. Add a test that the router markers survive a second install with `--force`.
3. Recheck the catalog links before the next release.

## Do not read
- `dist/`, `graphify-out/`, `node_modules/`
