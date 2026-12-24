# Goal: (long run)

Use this for a session that runs for hours. Copy it to the project root as `GOAL.md`.

```text
GOAL: <one outcome with a number>
BASELINE: <the number today, measured before the run>
FINISH WHEN: <a command that exits 0 only when the goal is met>
TIME BOX: <hours or date>
EXAMPLES: <paths>
PREMORTEM: <the top three ways this fails, and one guard for each>

MILESTONES:
1. <milestone> | check: <command or yes/no test>
2. ...

LOOP:
- One change per loop. Check it. Keep it or revert it.
- Commit at every milestone. Log each real choice in DECISIONS.md.
- At each milestone, a fresh judge grades the work.
- Never weaken a check.

STOP WHEN: FINISH WHEN passes, or two different methods failed on the same problem,
or a usage limit is close (write HANDOVER.md), or only one-way doors are left.
REPORT: baseline, final number, evidence, what was not tested, Manual steps, the next prompt.
```
