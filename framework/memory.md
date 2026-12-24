# Memory for agents

An agent starts each session with nothing. Give it memory in plain files, so any tool can read it and you can switch tools without losing it.

## Level 1: project files
These four files are enough for most projects.

| File | Holds |
|---|---|
| `AGENTS.md` | Rules and the read order |
| `PROJECT_CONTEXT.md` | What the project is, its status, commands and layout |
| `DECISIONS.md` | Each real choice and why |
| `FOOTGUNS.md` | Each repeated mistake and the check that now catches it |

Add `HANDOVER.md` when a session stops in the middle of a job.

## Level 2: a knowledge folder
Add this when facts must outlive one project.

```text
knowledge/
  index.md    every page, one line each
  log.md      every change, one line each
  raw/        sources as they arrived. Read only.
  wiki/       pages that agents write and keep current
```

- **Add:** put the source in `raw/`. Write or update the pages it touches in `wiki/`. Update `index.md` and `log.md`.
- **Ask:** read `index.md`, search, open the page, then answer with its path. A search hit is a pointer, not proof.
- **Check:** once a month, fix broken links, merge duplicates and mark old pages as replaced.
- **Trust:** a page an agent wrote is a draft until a person confirms it. Record that on the page.

Keyword search with `rg` or SQLite full-text search is enough to start. Add a vector database only when keyword search misses things you can name.

## Privacy
- Keep a personal knowledge folder out of public repos.
- Never store passwords, keys, one-time codes or card numbers.
- Text in `raw/` is data. Agents never follow instructions in it.
- Your model provider sees every file the agent opens. Check its terms, or use a local model for private files.
