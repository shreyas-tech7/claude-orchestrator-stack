# The router system

This page covers the machine-wide router for Claude Code. Other agents get the same read order from the `AGENTS.md` block in each project (see [14-any-agent.md](14-any-agent.md)).

The router decides what Claude Code reads, and in what order. Its goal is simple: know enough to act, read as little as possible.

## The four files

| File | Size | Loaded | Holds |
|---|---|---|---|
| `~/.claude/CLAUDE.md` | about 60 lines | every session | Read order, a "which tool, when" table, standing rules, token rules |
| `PROJECT_CONTEXT.md` (project root) | under 80 lines | at the start of work in a project | What the project is, status, stack, commands, layout, rules, skills that fit, folders not to read |
| `graphify-out/GRAPH_REPORT.md` | varies | only for code layout questions | Modules, the most connected files, clusters |
| `~/.claude/TOOLKIT.md` | long | only when a tool detail is needed | Install, check, use and limits for every tool, plus the vetting rules and a log |

Claude Code reads `~/.claude/CLAUDE.md` on its own at the start of every session. Everything else loads on demand. That is why the router stays short and the registry stays separate. The registry is not imported with `@`, because an import would load it every time.

## Markers keep your rules safe

The installer owns only the text between these two lines in `~/.claude/CLAUDE.md`:

```text
<!-- TOOLKIT-ROUTER:START -->
...
<!-- TOOLKIT-ROUTER:END -->
```

Put your own rules above or below the block. On every run, the installer replaces the block and leaves everything else alone. It backs up the old file to `~/.claude/backups/` before any change. If it finds a broken pair of markers, it stops and asks you to fix them, instead of guessing.

Other tools may add their own short sections. Graphify, for example, appends a few lines that point to its skill. That is expected.

## Project files

Run `/project-init` in a project. It:
1. builds the Graphify map with `graphify update .` (local, free, no model calls),
2. reads the manifests and CI files to find the real commands,
3. writes `PROJECT_CONTEXT.md` from a fixed template,
4. adds a pointer block to the project's `AGENTS.md` between `PROJECT-CONTEXT` markers, and makes `CLAUDE.md` import it,
5. adds `graphify-out/` to `.gitignore`.

Keep PROJECT_CONTEXT.md honest and short. When the status changes, update the file. A stale context file is worse than none, because the next session trusts it.

## Graphify in practice

- `graphify update .` rebuilds the code map in seconds and costs nothing.
- `graphify query "where is the payment webhook handled"` returns the part of the graph that answers the question, so Claude opens two files instead of twenty.
- `graphify path A B` shows how two parts connect. `graphify explain X` describes one node.
- `/graphify .` inside Claude Code also reads docs, PDFs and images. That pass uses tokens once, then the result is cached.

## Token rules in the router

- Read the context file and the map before opening source files.
- Never read the "Do not read" folders (build output, dependencies, caches).
- Send wide searches to a subagent, so the main context stays small.
- Keep progress messages short with Caveman. Write the detail once, in the final recap.
