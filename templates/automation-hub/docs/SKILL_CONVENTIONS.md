# Skill conventions

Every automation skill in this hub follows the same shape, so any agent can run it without questions and nothing risky happens by default.

## The shape
1. **Preflight.** Check the keys and files the skill needs. Never print a value. When something is missing, switch to the free path or a dry run, and add the missing item to Manual steps.
2. **Free path first.** The default run uses free tools and free tiers only. See `FREE_PATHS.md`.
3. **Paid path, off by default.** Runs only when `ALLOW_PAID=1` is set and the user said yes in this session. Print the cost estimate before the first paid call.
4. **Gates.** Anything that leaves the machine (email, posts, messages, form submits, bookings, purchases) is a draft until its own flag is set, for example `FOLLOWUP_SEND=1`, and the user said yes. Deletes need an explicit yes for each run.
5. **Steps.** Numbered. Each step writes something you can check: a file, a row, a draft.
6. **Output.** Results go to `outputs/<skill>/<date>/` or to the sheet or drafts folder the skill names.
7. **Report.** End with: what ran, counts, where the output is, what was skipped, Manual steps.

## Names and files
- Folder: `.claude/skills/<kebab-name>/` with `SKILL.md` and optional `scripts/`.
- Shared code goes in `execution/`, not in a skill folder.
- Scripts take inputs as flags, read config from `.env`, support `--dry-run`, and exit non-zero on failure.

## Model calls
- Use `execution/llm.py` (or the same rules in your own client): the model comes from `LLM_MODEL_SMART`, `LLM_MODEL_BALANCED` or `LLM_MODEL_FAST`, and a metered endpoint is refused unless `ALLOW_PAID=1`.
- For unattended runs, point the hub `.env` at a local model server or OmniRoute. For interactive runs, let your coding agent do the thinking on your plan and keep scripts for the mechanical parts.

## Credentials
- API keys: `.env`.
- OAuth token files (Gmail, Sheets, Drive): `config/`. Keep one layout across the hub and document it in the skill.
- Both are git-ignored. A token in git history counts as leaked: rotate it.

## Self-annealing (bounded)
When a run fails: find the cause, fix it, run the test, add one line to `CHANGELOG.md`, commit. After two failed fixes in a row, stop and report. Never weaken a gate, never remove a dry-run default, never edit a test so it passes.

## Platform safety
- Read the platform's terms before you automate it.
- Monitoring skills for community and social platforms run read-only by default.
- Job and marketplace platforms: drafts only, a person submits.
- Shopping: never buy without the exact words "buy it" from the user for that one order.
