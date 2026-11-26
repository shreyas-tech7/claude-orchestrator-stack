---
name: skill-template
description: Template for a new hub skill. Copy this folder to a new folder in .claude/skills/ named after the skill, then replace this description with what the skill does and when to use it. Put the main trigger phrase first.
disable-model-invocation: true
---

# <Skill name>

One sentence: the outcome this skill produces.

## Preflight
1. Check the keys this skill needs in `.env`: `<KEY_NAME>`. Never print a value.
2. Check the files it needs: `<path>`.
3. When something is missing, switch to the free path or a dry run, and add the item to Manual steps.

## Free path (default)
What the skill does with free tools only.

## Paid path (off by default)
Runs only when `ALLOW_PAID=1` is set and the user said yes in this session. Print the cost estimate first.

## Gates
- Sends: drafts only, unless `<SKILL>_SEND=1` is set and the user said yes.
- Deletes: never, unless the user names the items and says yes.

## Steps
1. ...
2. ...

## Output
Where the results go (`outputs/<skill>/<date>/`, a sheet, a drafts folder) and the report format.

## Self-annealing
When a script fails: fix the cause, run the test, add one line to `docs/CHANGELOG.md`, commit. After two failed fixes in a row, stop and report. Never weaken a gate or edit a test so it passes.

## Manual steps
What the user must do by hand: keys, sign-ins, OAuth consent, payments.
