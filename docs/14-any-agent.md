# Use it with any agent

The framework is plain markdown, so any agent that reads files can follow it. This page shows where each tool looks for instructions and skills, and what to do when a tool lacks a feature.

## Add it to a project

```bash
python3 scripts/adopt.py ~/my-project --agent codex --skills --dry-run   # see the plan
python3 scripts/adopt.py ~/my-project --agent codex --skills             # write the files
```

On Windows, use `python` or `py` in place of `python3`. You need Python 3.9 or newer and nothing else. Repeat `--agent` for each tool you use. The script keeps every file you changed, and a second run is safe.

It adds:
- a marked block in `AGENTS.md` with the read order, the rules and the safety limits
- `docs/agent-framework/`, a copy of [framework/](../framework)
- `PROJECT_CONTEXT.md`, `DECISIONS.md` and `FOOTGUNS.md`, when they are missing
- a small pointer file, only for tools that need one
- this repo's skills, only with `--skills`

## Where each tool looks

Checked against each tool's own docs on 2026-12-24. Tools change, so follow the link when something does not load.

| Tool | `--agent` | Project instructions | Project skills | Docs |
|---|---|---|---|---|
| Codex | `codex` | `AGENTS.md` | `.agents/skills/` | [instructions](https://developers.openai.com/codex/guides/agents-md), [skills](https://developers.openai.com/codex/skills) |
| Cursor | `cursor` | `AGENTS.md` | `.agents/skills/` | [rules](https://cursor.com/docs/rules), [skills](https://cursor.com/docs/skills) |
| GitHub Copilot | `copilot` | `AGENTS.md` | `.agents/skills/` | [instructions](https://docs.github.com/en/copilot/how-tos/configure-custom-instructions/add-repository-instructions), [skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills) |
| OpenCode | `opencode` | `AGENTS.md` | `.agents/skills/` | [rules](https://opencode.ai/docs/rules), [skills](https://opencode.ai/docs/skills) |
| Devin Desktop (Windsurf) | `devin` | `AGENTS.md` | `.agents/skills/` | [customizations](https://docs.windsurf.com/windsurf/cascade/agents-md) |
| Cline | `cline` | `AGENTS.md` | Read through the block in `AGENTS.md` | [rules](https://docs.cline.bot/customization/cline-rules) |
| Gemini CLI | `gemini` | `GEMINI.md`, which imports `AGENTS.md` | `.agents/skills/` | [context](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/gemini-md.md), [skills](https://github.com/google-gemini/gemini-cli/blob/main/docs/cli/skills.md) |
| Claude Code | `claude` | `CLAUDE.md`, which imports `AGENTS.md` | `.claude/skills/` | [memory](https://code.claude.com/docs/en/memory), [skills](https://code.claude.com/docs/en/skills) |
| Aider | `aider` | `AGENTS.md` through `.aider.conf.yml` | Read through the block in `AGENTS.md` | [conventions](https://aider.chat/docs/usage/conventions.html) |
| Anything else | `other` | Tell it: "Read AGENTS.md first." | Read through the block in `AGENTS.md` | |

A chat assistant with no file access works too. Paste a brief from [roles.md](../framework/roles.md) and the files it needs.

To install only the skills, for one project or for your whole machine, the open [skills CLI](https://github.com/vercel-labs/skills) works with many agents: `npx skills add shreyas-tech7/claude-orchestrator-stack`.

## When your tool lacks a feature

| This repo says | In another tool |
|---|---|
| `/notes`, `/handover` or another slash command | Say: "Use the notes skill." |
| Subagent | Open a fresh session, paste the brief, and copy the answer back |
| `/clear` | Start a new session |
| `/compact` | Ask for a summary, check it, and start a new session from it |
| Plan mode | Say: "Write the plan. Do not edit files yet." |
| Superpowers | Use the build contract in [working-rules.md](../framework/working-rules.md) |
| Ponytail | The rule "Write the least code that does the whole job" in the block |
| Caveman | Say: "Keep progress messages to one line." |
| Hooks | Your tool's permission settings, or a CI check |

Some of those plugins also support other agents. Read each project's own page before you install it.

## Mix agents on one project

- Every tool reads the same `AGENTS.md`, so the rules stay the same when you switch.
- `HANDOVER.md` moves a half-finished job from one tool to another. Start the new one with: "Read HANDOVER.md and PROJECT_CONTEXT.md, then continue from Next steps."
- Let one model family build and another one judge.
- Give each agent that writes code its own git worktree.
- Pick the skill folder your tools share. If you add both `.agents/skills/` and `.claude/skills/`, a tool that reads both may list a skill twice.
