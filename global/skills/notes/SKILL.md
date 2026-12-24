---
name: notes
description: Writes a short handoff note of the current session so the user can start a fresh session and continue. Use between tasks, before /clear, or when the user types /notes or asks for session notes.
disable-model-invocation: true
---

# Notes

Write one note the user can copy and paste into a fresh session (`/clear` in Claude Code). The new session must be able to continue from the note alone.

## Rules
- 25 lines or fewer.
- Put the note in one fenced text block, so it copies in one click.
- Facts and paths only. No story of how you got here.
- Files do not travel with the note. Name the paths instead.
- No secrets, keys or personal data.

## Format
```text
NOTES (<date>, <project folder>)
Goal: <one line>
Done:
- <result> (<path>)
Decisions:
- <decision> because <reason>
Open:
- <unfinished item or known bug>
Next step: <the single next action>
Read first: PROJECT_CONTEXT.md, <other paths>
Checks: <commands that prove the current state>
```

After the block, write one line: "Copy the note, start a new session, then paste it." In Claude Code, name `/clear`. When the user continues the same long task there, suggest `/compact` instead.
