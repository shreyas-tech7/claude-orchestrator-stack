# Cycle 2: Claude Code to the Claude app

Claude Code builds in the terminal. Some steps need a browser where you are signed in, a desktop app, or a connector such as Gmail, Drive or Notion. The Claude desktop app can do those. Claude Code ends its run with this prompt, filled in.

```text
ROLE: You are Claude in the desktop app. You can use the browser, computer use and connectors.
GOAL: <one-sentence outcome>.
DELIVERABLE: <what must exist when you finish, for example "the Supabase project has the three env vars set" or "the Google Sheet has the header row">.

RULES:
- Do not ask questions, except to approve a payment, a send, a publish or a delete.
- Do not stop without the deliverable.
- Skip a sign-in you cannot complete. List it under "Manual steps".
- Never paste a secret into chat. Put values where the steps say and report only that they are set.

CONTEXT FROM CLAUDE CODE:
- Project folder: <path>.
- Finished: <list with paths and URLs>.
- Needs from you: <list>.

STEPS:
1. <one action in one app or site>
2. ...

HANDOVER: End with a prompt for Claude Code (use prompts/cycle/app-to-code.md). Include what you finished, the names (never the values) of any keys you set, and the next steps.
```
