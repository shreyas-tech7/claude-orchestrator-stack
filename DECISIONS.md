# DECISIONS.md

What we chose and why. Newest entry on top, right after the --- line.
Never delete an entry. If a choice changes, add a new entry and mark the old one
`Status: Replaced by D-00X`.

Entry format:

```
## D-00X: Title
- Date: YYYY-MM-DD
- Status: Accepted | Replaced by D-00X
- Decision: what we chose
- Why: the reason
- Options we skipped: what else we looked at, and why not
- Undo cost: low | medium | high, and what undoing would take
```

---

## D-002: One framework for every agent, with Claude Code as one adapter
- Date: 2026-12-24
- Status: Accepted
- Decision: Put the working method in `framework/` as plain markdown with no vendor names. Add `scripts/adopt.py` to copy it into any project. Keep the Claude Code installer as a deeper setup for that one tool.
- Why: `AGENTS.md` and `SKILL.md` are open formats that most coding agents read. The method should survive a change of tool.
- Options we skipped: A separate installer per agent (too much to keep true). Adding every tool's pointer file to every project (clutter). Renaming the repo (it would break clone paths, and the owner should choose).
- Undo cost: low. Revert the merge commit. Projects that adopted it keep working, because they hold their own copy.

## D-001: December 2026 cleanup
- Date: 2026-12-02
- Status: Accepted
- Decision: December 2026 cleanup: standard files, CI checks, fixes listed in PR.
- Why: Every repo gets the same agent rules block, decision log, runbook and env file checks.
- Options we skipped: A second CI workflow (the existing checks workflow already runs gitleaks, so two new steps go there instead). Rewriting the existing agent instructions (they are accurate and tested).
- Undo cost: low. Revert the merge commit.
