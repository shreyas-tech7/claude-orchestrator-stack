# Automation hub router

This folder is a workspace for business automations: leads, outreach, inbox, content, reports. Each automation is a skill in `.claude/skills/`. Shared scripts live in `execution/`. Any agent that works here follows this file. If your tool does not load skills from `.claude/skills/`, open the skill's `SKILL.md` and follow it. Claude Code reads this file through `CLAUDE.md`.

## Read order
1. This file.
2. `PROJECT_CONTEXT.md` for the current state of the hub.
3. `docs/SKILL_CONVENTIONS.md` before you write or change a skill.
4. `docs/FREE_PATHS.md` when a skill would need a paid service.
5. The skill's own `SKILL.md` when you run it.

## Rules
- No skill asks questions. Each one runs a preflight, picks the free path or a dry run when a key is missing, and lists Manual steps at the end.
- Drafts before sends. A skill sends email, posts or messages only when its send flag is set (for example `FOLLOWUP_SEND=1`) and the user said yes in this session.
- Nothing paid runs by default. A paid path runs only when `ALLOW_PAID=1` is set and the user said yes. State the cost estimate first.
- Never buy, book, pay or delete anything without an explicit yes for that one action.
- Secrets live in `.env` and `config/`. Both are git-ignored. Never print a key. Never commit a token file.
- Respect each platform's terms. Monitoring skills for community platforms run read-only by default, because automated actions can get an account banned.
- Scripts read the model from `LLM_MODEL_SMART`, `LLM_MODEL_BALANCED` and `LLM_MODEL_FAST`. They call models through `execution/llm.py`, which refuses a metered endpoint unless `ALLOW_PAID=1`. It works with the Anthropic API and any OpenAI-compatible API (`LLM_API=openai`).
- Free model route for unattended runs: a local model server or OmniRoute, set in this folder's `.env` only. Never set `ANTHROPIC_BASE_URL` globally.

## Self-annealing (bounded)
When a script fails: find the cause, fix it, run its test, add one line to `docs/CHANGELOG.md`, and commit. After two failed fixes in a row, stop and report. Never weaken a gate, never remove a dry-run default, and never edit a test to make it pass.

## Webhooks
Run webhook receivers on an always-on machine. Bind the server to `127.0.0.1`, require a shared-secret header (`X-Webhook-Secret`), and put Cloudflare Tunnel or n8n in front. Never expose a raw port to the internet.

## Adding a skill
Copy `.claude/skills/_template/` to `.claude/skills/<name>/`, fill every section, add a row to `docs/SKILL_SLOTS.md`, and add a line to `docs/CHANGELOG.md`.
