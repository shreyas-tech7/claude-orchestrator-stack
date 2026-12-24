# PROJECT_CONTEXT.md

Keep this file under 80 lines. Agents read it after AGENTS.md.

## What it is
A public framework for directing AI agents, plus an install kit for Claude Code.
`scripts/adopt.py` adds the framework to any project, for any agent. The installers add a router, a tool registry, skills, subagents and plugins to a Claude Code machine.
Both run on macOS, Linux, WSL and Windows.

## Status
Version 1.1.0, 2026-12-24.
Triage: Maintain.

## Stack
- Bash and PowerShell installers.
- Python 3 standard library for the adopt script, repo checks and the hub model client.
- Markdown for skills, prompts and docs.
- GitHub Actions for CI on Linux, macOS and Windows.

## Commands
- Repo checks: `python3 scripts/check-repo.py`
- Adopt script tests: `python3 -m unittest discover -s tests -p "test_*.py"`
- Installer tests: `bash tests/test_install_config.sh` and `./tests/test_install_config.ps1`
- Hub tests: `python3 -m unittest discover -s templates/automation-hub/execution -p "test_*.py"`
- Shell lint: `shellcheck install/*.sh tests/*.sh scripts/*.sh`
- Privacy scan: `bash scripts/privacy-scan.sh`
- Link check: `python3 scripts/check-links.py` (needs network)
- Dry run: `bash install/install.sh --profile full --dry-run`

## Layout
- `framework/`: the framework for any agent. Copied into projects by `scripts/adopt.py`.
- `global/`: skills for any agent, and the Claude Code router, registry and subagents.
- `install/`: installers and verify scripts.
- `tests/`: adopt script and installer tests with temporary folders.
- `scripts/`: adopt script and checks.
- `prompts/`, `templates/`, `docs/`, `resources/`: content.

## Rules for this project
- Keep the bash and PowerShell scripts in step.
- Edit `resources/catalog.json`, then rebuild `resources/repos.md` with `python3 scripts/check-repo.py --write-repos`.
- Keep `framework/` free of vendor names. Tool details go in `docs/14-any-agent.md`.
- No personal data in any file. The repo is public.
- Follow `docs/11-writing-style.md`. CI fails on dashes, semicolons and filler words.

## Next work
1. Pin the gitleaks Docker image to a version instead of `latest`.
2. Add a test that the router markers survive a second install with `--force`.
3. Recheck the catalog links before the next release.

## Do not read
- `dist/`, `graphify-out/`, `node_modules/`
