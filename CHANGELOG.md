# Changelog

## Unreleased
- README: add real dry-run output to both Quick Start sections, and say that the project folder must exist.
- README and SECURITY: state the installer backup rule in exact words.
- `install/verify.sh`: silence the shellcheck SC2317 false positive so the documented shell lint command passes.

## 1.1.0 (2026-12-24)
- Add `framework/`: principles, roles, decision tree, working rules, quality bar, automation ladder, memory and seven templates. It works with any agent.
- Add `scripts/adopt.py` with tests. It adds the framework to a project for Codex, Cursor, Copilot, Gemini CLI, OpenCode, Devin Desktop, Cline, Aider, Claude Code and others.
- Add `docs/14-any-agent.md` and a setup prompt for any agent.
- Prompts and skills no longer assume Claude. `project-init` writes its pointer to `AGENTS.md`.
- The hub model client also speaks the OpenAI-compatible API, so it works with OpenAI, local servers and most gateways. Existing settings keep working.
- Fix `scripts/privacy-scan.sh`: on Windows the denylist search could crash and still report "Nothing found". It now works there, and a failed search counts as a finding.
- The repo check now finds broken links between files.
- Add the shared agent rules block to AGENTS.md, plus commands and a folder map.
- Add PROJECT_CONTEXT.md, DECISIONS.md, RUNBOOK.md, .env.example and .gitattributes.
- CI checks that the required files exist and that no .env file is committed.

## 1.0.0 (2026-11-26)
- First public release.
- Router block, TOOLKIT.md registry, 12 skills and 3 subagents.
- Installers for macOS, Linux, WSL (`install.sh`) and Windows (`install.ps1`) with core and full profiles, dry run, backups and marker-safe merging.
- Verify scripts and installer tests for bash and PowerShell.
- Setup, cycle and by-hand prompts.
- Automation hub template with a free-first model client and tests.
- Docs for the workflow cycle, router, toolkit, skills, hub, always-on server, agent fleet, security, free-first rules, writing style, troubleshooting and customizing.
- Catalog of vetted repos with licenses, checked on 2026-11-26.
