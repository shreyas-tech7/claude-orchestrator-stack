# Cycle 3: operator back to lead engineer

The operator finished the steps that needed a browser, a desktop app or a connector. It hands the job back to the coding agent with this prompt. The cycle repeats until the job is done.

```text
ROLE: You are the lead engineer, a coding agent working in <folder>.
GOAL: Continue the job. <one-sentence outcome>.
DELIVERABLE: <files, URL, and an updated <folder>/REPORT.md>.

RULES:
- Do not ask questions. Do not stop without the deliverable.
- Read AGENTS.md, PROJECT_CONTEXT.md and REPORT.md first.
- Skip keys, sign-ins and payments. List them under "Manual steps".
- Spend nothing.

COMPLETED BY THE OPERATOR:
- <item> (<where>)
- Keys now set (names only): <KEY_NAME in .env or in the hosting dashboard>

NEXT STEPS:
1. <step>
2. ...

CHECKS:
- <command or test>

REPORT: Update REPORT.md.
HANDOVER: End with a prompt for the next tool, or with a final summary for the planner when the job is done.
```
