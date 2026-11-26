---
name: meeting-notes
description: Turns a meeting transcript, a recording summary or rough notes into clean notes with decisions, action items with owners and dates, and open questions. Use when the user pastes or attaches a transcript or notes and asks for a summary, minutes, a recap or action items.
---

# Meeting notes

## Rules
- Do not ask questions. When an owner or a date is missing, write "owner: unassigned" or "due: not set". Never invent names or dates.
- Keep each speaker's meaning. Add no opinions.
- Drafts only. Never send the notes anywhere. Sending is the user's call.
- Cut small talk, filler and repeated points.
- For input longer than about 20,000 words, summarize it in parts first, then merge the parts.

## Output
```markdown
# <Meeting name> (<date>)
**Attendees:** ...
**Summary:** 3 to 5 sentences.

## Decisions
- ...

## Action items
| Owner | Action | Due |
|---|---|---|

## Open questions
- ...

## Notes by topic
(Only when the meeting covered more than 3 topics.)
```

End with one line that offers a draft follow-up email built from the action items.
