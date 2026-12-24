# How it works

This stack turns AI agents into a small team that you direct. You decide what gets built and what ships. The agents plan, build, test, review and report back. Three ideas carry the whole system. The method behind them is on one page in [framework/README.md](../framework/README.md).

## 1. Clear roles, one loop

| Role | Its job | Examples |
|---|---|---|
| Planner | Think. Brainstorm, research, decide, and write the prompt. | Any chat assistant |
| Lead engineer | Build. Code, tests, installs and deploys. | Codex, Cursor, Gemini CLI, OpenCode, Claude Code |
| Operator | Do what a terminal cannot: sign-ins in a browser, desktop apps, and connectors for mail, files or notes. | An agent with a browser, a desktop assistant, or you |
| Judge | Try to break the work before it ships. | A fresh session, best on another model family |
| Always-on server (optional) | Run jobs with nobody watching: schedules, webhooks, the agent fleet. | Any small Linux machine |

Each role ends its run with a prompt for the next one. You paste it across, the next role picks up where the last one stopped, and the loop repeats until the job is done.

```mermaid
flowchart LR
  A["Planner: think and write the prompt"] -->|prompt| B["Lead engineer: build and test"]
  B -->|"prompt for steps it cannot do"| C["Operator: browser, desktop apps, connectors"]
  C -->|"prompt with what it finished"| B
  B -->|"work and evidence"| J["Judge: try to break it"]
  J -->|"fail"| B
  J -->|"pass"| A
  B -.->|"unattended jobs"| D["Always-on server: Hermes Agent, n8n, OmniRoute"]
```

The full loop, with an example, is in [02-workflow-cycle.md](02-workflow-cycle.md).

## 2. Read less, know more

An agent starts every session with no memory of your project. Left alone, it reads files to find its way around, and every file costs tokens. `AGENTS.md` gives it a fixed read order instead: the rules, then `PROJECT_CONTEXT.md`, then only the files the task needs.

The Claude Code setup adds a router for the whole machine:

```mermaid
flowchart TD
  S["Session starts"] --> R["~/.claude/CLAUDE.md: which tool, when, and the standing rules"]
  R --> P["PROJECT_CONTEXT.md: what the project is, how to run it, what not to read"]
  P -->|"question about code layout"| G["Graphify map: graphify query, GRAPH_REPORT.md"]
  P -->|"needs a tool's command or limits"| T["~/.claude/TOOLKIT.md"]
```

The router file stays short because it loads in every session. The full registry (`TOOLKIT.md`) loads only when a tool detail is needed. Each project gets a short `PROJECT_CONTEXT.md` and a free code map from Graphify. Details are in [03-router-system.md](03-router-system.md).

## 3. Rules that let agents run alone

An agent that stops to ask a question at 2 a.m. wastes the night. So every prompt and every skill in this stack follows the same rules:

- **No questions during a run.** The agent writes its assumptions down and keeps going.
- **A named deliverable.** Files, a URL, a report path. A plan alone does not count.
- **Reversible work goes ahead.** Deleting, paying, publishing, sending and anything that cannot be undone waits for your yes.
- **Manual steps.** Keys, sign-ins, passwords and payments get skipped and listed at the end, so the rest of the job still finishes.
- **Free first.** Free tools and free tiers by default. A paid path waits for an explicit yes.
- **Report and hand over.** Every run ends with a report file and the prompt for the next tool.

## What gets installed where

`scripts/adopt.py` writes only inside the project you name. See [14-any-agent.md](14-any-agent.md). The Claude Code installer writes these:

| Place | What lands there |
|---|---|
| `~/.claude/CLAUDE.md` | The router block, between `TOOLKIT-ROUTER` markers. Your own rules outside the markers stay untouched. |
| `~/.claude/TOOLKIT.md` | The full registry of tools, with install, check and limits for each. |
| `~/.claude/skills/` | This stack's 12 skills, plus find-skills, security-audit and the Graphify skill. The full profile adds anatomy and humanizer. |
| `~/.claude/agents/` | Three subagents: code-reviewer, qa and research. |
| Claude Code plugins | Superpowers, Ponytail and Caveman. |
| MCP servers (user scope) | chrome-devtools. The full profile adds playwright. |
| Command-line tools | Graphify. The full profile adds rtk, OmniRoute and the security scanners. |
| `dist/app-skills/` in this repo | Zip files of the skills to upload to the Claude app yourself. |

## What it costs

The framework is free, and so is every tool the installer adds. Your agent may need its own plan. Claude Code needs a paid Claude plan (Pro, Max, Team or Enterprise) or a Claude Console API account. Paid options stay switched off until you say yes. See [10-free-first.md](10-free-first.md).
