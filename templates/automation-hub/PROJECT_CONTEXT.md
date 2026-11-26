# PROJECT_CONTEXT

## What it is
A workspace for business automations. Each automation is a skill in `.claude/skills/`. Shared scripts live in `execution/`.

## Status
New. No skills yet beyond the template. Fill the slots in `docs/SKILL_SLOTS.md` one at a time.

## Stack
Python 3.11+ for scripts (standard library first), Claude Code skills, `.env` for config. Optional: n8n and Cloudflare Tunnel on an always-on machine for webhooks.

## Commands
- Test the shared scripts: `python3 -m unittest discover -s execution -p "test_*.py"`
- Dry-run a model call: `python3 execution/llm.py --dry-run "hello"`

## Layout
- `.claude/skills/`: one folder per automation skill
- `execution/`: shared scripts used by more than one skill
- `docs/`: conventions, free paths, skill slots, changelog
- `config/`: OAuth token files (git-ignored)
- `outputs/`: generated files (git-ignored)

## Rules
- Follow AGENTS.md: no questions, drafts before sends, nothing paid by default, bounded self-annealing.

## Skills that fit
- `qa` subagent for scripts with no tests. `code-reviewer` after each change. `research` for vendor limits and prices.

## Do not read
outputs/, config/, .env, .venv/, __pycache__/
