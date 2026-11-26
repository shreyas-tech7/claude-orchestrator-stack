---
name: handover
description: Writes HANDOVER.md so another model or a fresh session can finish the job when the Claude usage limit hits mid-task. Use when the user types /handover or says the limit is close.
disable-model-invocation: true
---

# Handover

## Steps
1. If `HANDOVER.md` exists in the project root, copy it to `HANDOVER.prev.md`. Then write a new `HANDOVER.md` with the format below.
2. Run the project's quick checks (tests or build) when they take under 2 minutes. Record the command and the result.
3. Tell the user the next command, to run in a new terminal in the same folder:
   `omniroute run claude --model auto`
   Add `--dry-run` first to see the exact environment it sets. The route applies to that one session only. If `auto` has no route, pick a model from `omniroute models`.
4. Remind the user: never use `omniroute configure claude`, and never set `ANTHROPIC_BASE_URL` in a shell profile. Both move every Claude Code session off the Claude plan.

## Format
```markdown
# HANDOVER (<date and time>)

## Goal

## Done (with paths)

## In progress
Exact file and function, and what is half done.

## Next steps
Numbered, smallest first.

## Checks
<command> -> <last result>

## Decisions and constraints

## Do not touch

## Read first
PROJECT_CONTEXT.md, then this file, then the paths above.
```

The next model starts with this line: "Read HANDOVER.md and PROJECT_CONTEXT.md, then continue from Next steps. Do not ask questions."
