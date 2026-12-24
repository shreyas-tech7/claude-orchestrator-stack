# The automation hub

A folder for business automations: leads, outreach, inbox, content, reports. Each automation is a skill. Shared code sits in one place. Every skill runs with no questions, starts on a free path, and never sends, spends or deletes without a gate.

Create it with the [setup prompt](../prompts/setup/automation-hub.md), or copy [templates/automation-hub](../templates/automation-hub) to `~/automation-hub` by hand.

## Layout

```text
automation-hub/
  AGENTS.md              the router for any agent working here
  CLAUDE.md              imports AGENTS.md for Claude Code
  PROJECT_CONTEXT.md     current state of the hub
  .env.example           model tiers, the free route, gates, service keys
  .claude/skills/        one folder per automation, plus _template/ (AGENTS.md points every agent here)
  execution/             shared scripts (llm.py and its tests)
  docs/
    SKILL_CONVENTIONS.md the shape every skill follows
    FREE_PATHS.md        free routes for common paid services
    SKILL_SLOTS.md       a build list of automations worth having
    CHANGELOG.md         one line per change
```

## The rules every skill follows

1. **Preflight.** Check keys and files. Missing key means free path or dry run, plus a manual step.
2. **Free path first.** See [FREE_PATHS.md](../templates/automation-hub/docs/FREE_PATHS.md).
3. **Paid path off.** Runs only with `ALLOW_PAID=1` and your yes in that session.
4. **Gates.** Email, posts, messages, bookings and purchases stay drafts until the skill's own send flag is set and you say yes.
5. **Bounded self-annealing.** A failing script gets fixed, tested, logged and committed. Two failed fixes in a row means stop and report. Gates and tests never get weakened to make something pass.

## Model calls without surprise bills

Scripts call models through [execution/llm.py](../templates/automation-hub/execution/llm.py). It reads the model for each tier from `LLM_MODEL_SMART`, `LLM_MODEL_BALANCED` and `LLM_MODEL_FAST`, and it refuses the metered API unless `ALLOW_PAID=1` is set. Point the hub's `.env` at OmniRoute for free unattended calls:

```bash
ANTHROPIC_BASE_URL=http://localhost:20128
ANTHROPIC_API_KEY=your-omniroute-key
LLM_MODEL_SMART=auto
LLM_MODEL_BALANCED=auto
LLM_MODEL_FAST=auto
```

For an OpenAI-compatible server, such as a local Ollama, LM Studio or llama.cpp server, set these instead:

```bash
LLM_API=openai
OPENAI_BASE_URL=http://localhost:11434/v1
LLM_MODEL_SMART=your-model
LLM_MODEL_BALANCED=your-model
LLM_MODEL_FAST=your-model
```

Set these in the hub `.env` only. Never in a shell profile, or every Claude Code session moves off your plan.

Try it: `python3 execution/llm.py --dry-run "hello"` prints the request and sends nothing. The tests run with `python3 -m unittest discover -s execution -p "test_*.py"`.

## Filling the slots

[SKILL_SLOTS.md](../templates/automation-hub/docs/SKILL_SLOTS.md) lists automations worth building, grouped into leads, outreach, inbox, content, research and shopping, each with its free path and its gate. Build one slot at a time:

1. Copy `.claude/skills/_template/` to a new folder named after the skill.
2. Ask your agent to fill it in, following SKILL_CONVENTIONS.md.
3. Run it with `--dry-run` until the output looks right.
4. Add a CHANGELOG line, and mark the slot done.

If you already own a skill pack, drop its skills into `.claude/skills/` and bring each one in line with the conventions: no questions, free path first, gates for sends and spends.

## Webhooks

Run receivers on the always-on server. Bind them to `127.0.0.1`, require a shared secret header such as `X-Webhook-Secret`, and put Cloudflare Tunnel or n8n in front. Never open a raw port to the internet.
