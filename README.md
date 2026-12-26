# claude-orchestrator-stack

[![checks](https://github.com/shreyas-tech7/claude-orchestrator-stack/actions/workflows/checks.yml/badge.svg)](https://github.com/shreyas-tech7/claude-orchestrator-stack/actions/workflows/checks.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A free-first framework for people who direct AI agents instead of writing every line of code. It works with any agent: Codex, Cursor, GitHub Copilot, Gemini CLI, OpenCode, Cline, Aider, Claude Code, or the next one you try. You get clear roles, checks that decide when work is done, shared project memory, reusable skills and safe defaults.

Pick one of two ways in:

| You want | Use | Works with |
|---|---|---|
| The framework in your project | [`scripts/adopt.py`](#quick-start-any-agent) | Any agent |
| A full machine setup with plugins, subagents and tools | [`install/`](#quick-start-claude-code) | Claude Code |

Both are safe to run twice, keep the files you changed, and have a dry-run mode. The repo began as a Claude setup, which is where its name comes from.

## What you get

- **The framework**: ten principles, six roles and one build loop on [one page](framework/README.md), plus a quality bar, a decision tree and an automation ladder.
- **Templates** for briefs, long runs, SOPs, evals, evidence gates, decisions and repeated mistakes.
- **One instruction file for every agent**: a short `AGENTS.md` block, with pointer files for the tools that need them.
- **12 skills** in the open `SKILL.md` format: prompt-builder, project-init, notes, handover, ambition, vibe-security-check, cinematic-site-builder, autoresearch-loop, fable-playbook, meeting-notes, content-repurposer, invoice-extractor.
- **A build cycle** across a planner, a builder and an operator, where every run ends with the prompt for the next one.
- **For Claude Code**: a token-light router, a tool registry that loads on demand, and 3 subagents (code-reviewer, qa and research).
- **Plugins and tools for Claude Code**: Superpowers, Ponytail, Caveman, Graphify, find-skills, Cloudflare's security-audit, the Chrome DevTools MCP server. The full profile adds rtk, OmniRoute, anatomy, humanizer, the Playwright MCP server and five security scanners.
- **Paste-ready prompts** to set up a new machine, an always-on server or an automation hub, the three cycle handoffs, and four prompts you run by hand.
- **An automation hub template** with gates for sends and spends, free paths, and a model client for Anthropic and OpenAI-compatible APIs that refuses paid endpoints by default.
- **Blueprints** for an always-on server and a self-improving agent fleet.
- **A catalog of 40+ vetted repos** with licenses and install commands.

## Quick start: any agent

You need git, Python 3.9 or newer, and an existing project folder. Create the folder first if it does not exist. Name each agent you use.

```bash
git clone https://github.com/shreyas-tech7/claude-orchestrator-stack.git ~/claude-orchestrator-stack
cd ~/claude-orchestrator-stack
python3 scripts/adopt.py ~/my-project --agent codex --skills --dry-run   # see the plan, change nothing
python3 scripts/adopt.py ~/my-project --agent codex --skills             # write the files
```

The dry run prints one line per file it would write. Real output on an empty project:

```text
would write AGENTS.md
would write docs/agent-framework/README.md
would write docs/agent-framework/automation-ladder.md
would write docs/agent-framework/decision-tree.md
would write docs/agent-framework/memory.md
would write docs/agent-framework/quality-bar.md
would write docs/agent-framework/roles.md
would write docs/agent-framework/templates/DECISIONS.md
would write docs/agent-framework/templates/EVAL.md
would write docs/agent-framework/templates/EVIDENCE-GATE.md
would write docs/agent-framework/templates/FOOTGUNS.md
would write docs/agent-framework/templates/GOAL.md
would write docs/agent-framework/templates/ROLE-BRIEF.md
would write docs/agent-framework/templates/SOP.md
would write docs/agent-framework/working-rules.md
would write DECISIONS.md
would write FOOTGUNS.md
would write PROJECT_CONTEXT.md
would write .agents/skills/ambition/SKILL.md
would write .agents/skills/autoresearch-loop/SKILL.md
would write .agents/skills/cinematic-site-builder/SKILL.md
would write .agents/skills/content-repurposer/SKILL.md
would write .agents/skills/fable-playbook/SKILL.md
would write .agents/skills/handover/SKILL.md
would write .agents/skills/invoice-extractor/SKILL.md
would write .agents/skills/meeting-notes/SKILL.md
would write .agents/skills/notes/SKILL.md
would write .agents/skills/project-init/SKILL.md
would write .agents/skills/prompt-builder/SKILL.md
would write .agents/skills/vibe-security-check/SKILL.md
note: fill in PROJECT_CONTEXT.md, or ask your agent to
```

Run the same command a second time and it prints `Already up to date.`

On Windows, use `python` or `py` in place of `python3`. Then open your agent in the project and say: "Read AGENTS.md, then use the project-init skill."

Would you rather have the agent do it? Paste [prompts/setup/any-agent.md](prompts/setup/any-agent.md). The full list of tools, and what to do when yours lacks a feature, is in [docs/14-any-agent.md](docs/14-any-agent.md).

## Quick start: Claude Code

This installs the full machine setup. You need Claude Code with a paid Claude plan or a Console API account, plus git, Node.js 22 or newer, Python 3.11 or newer, and [uv](https://github.com/astral-sh/uv). The installer tells you what is missing.

**macOS, Linux, WSL**

```bash
git clone https://github.com/shreyas-tech7/claude-orchestrator-stack.git ~/claude-orchestrator-stack
cd ~/claude-orchestrator-stack
bash install/install.sh --dry-run     # see the plan, change nothing
bash install/install.sh               # install the core profile
bash install/verify.sh                # check the result
```

**Windows (PowerShell)**

```powershell
git clone https://github.com/shreyas-tech7/claude-orchestrator-stack.git "$HOME\claude-orchestrator-stack"
cd "$HOME\claude-orchestrator-stack"
powershell -ExecutionPolicy Bypass -File .\install\install.ps1 -DryRun
powershell -ExecutionPolicy Bypass -File .\install\install.ps1
powershell -ExecutionPolicy Bypass -File .\install\verify.ps1
```

The dry run prints one plan line for each item. The last two lines on an empty machine are:

```text
== Dry run finished
  Nothing changed. Run again without --dry-run to install.
```

Want everything? Add `--profile full` (or `-Profile full` on Windows).

Then:
1. Do the manual steps listed in `~/.claude/STACK-SETUP-REPORT.md`.
2. Upload the zip files in `dist/app-skills/` to the Claude app, so Claude chat follows the same prompt rules.
3. Open Claude Code in a project and run `/project-init`.
4. Read [docs/02-workflow-cycle.md](docs/02-workflow-cycle.md) for the daily loop.

### Let Claude Code install it

Paste this into Claude Code on the machine you want to set up:

```text
Clone https://github.com/shreyas-tech7/claude-orchestrator-stack to ~/claude-orchestrator-stack and follow its AGENTS.md to set up this machine with the full profile. Do not ask questions. Do not stop without the setup report.
```

The longer version, with every check spelled out, is [prompts/setup/new-machine.md](prompts/setup/new-machine.md). Agents start at [AGENTS.md](AGENTS.md).

## Claude Code profiles

| Profile | Installs | Pick it when |
|---|---|---|
| core (default) | Router, registry, 12 skills, 3 subagents, Superpowers, Ponytail, Caveman, Graphify, find-skills, security-audit, Chrome DevTools MCP | You want the workflow with the fewest moving parts |
| full | Core, plus rtk, OmniRoute, anatomy, humanizer, Playwright MCP, semgrep, skill-scanner and mcp-scanner (gitleaks and osv-scanner through Homebrew when present) | You want the whole setup |
| extra | Nothing automatic. Hermes Agent, n8n, Cloudflare Tunnel, LiteLLM, LlamaFirewall, garak, crawl4ai, SearXNG, Postiz, ECC and more, each with its command in [resources/repos.md](resources/repos.md) | A project needs one of them |

## How it works

```mermaid
flowchart LR
  A["Planner (any chat assistant): think and write the brief"] -->|brief| B["Lead engineer (any coding agent): build and test"]
  B -->|"steps it cannot do"| C["Operator: browser, desktop apps, connectors"]
  C -->|"prompt with what it finished"| B
  B -->|"work and evidence"| J["Judge (fresh session or another model): try to break it"]
  J -->|"fail: fix it"| B
  J -->|"pass: report"| A
  B -.->|"unattended jobs"| D["Always-on server"]
```

Every prompt and skill follows the same rules: no questions during a run, a named deliverable, reversible work goes ahead while deleting, paying, publishing and sending wait for your yes, keys and sign-ins become manual steps, free tools first, and every run ends with a report and a handover prompt. The full picture is in [docs/01-how-it-works.md](docs/01-how-it-works.md).

## Daily use

In Claude Code, type the commands below. In another agent, ask for the skill by name.

| Situation | Do this |
|---|---|
| New build | Ask your chat assistant for a brief, paste it into your coding agent. It plans, builds one thin path, and a fresh judge checks it. |
| Old project | `graphify update .`, then `graphify query "<question>"` before you open files. |
| New project folder | `/project-init` |
| Before a release | `/ponytail-review` and the `vibe-security-check` skill |
| Between tasks | `/notes`, copy, `/clear`, paste |
| Usage limit hit | `/handover`, then continue in another agent or model from HANDOVER.md |
| A task that matters | `/ambition rewrite only: <task>` |

## Repo map

```text
framework/              the framework for any agent, and its templates
global/                 copied into ~/.claude for Claude Code
  CLAUDE.md             the router block
  TOOLKIT.md            the full registry
  agents/               code-reviewer, qa, research
  skills/               the 12 skills, for any agent that reads SKILL.md
install/                Claude Code: install.sh, install.ps1, verify.sh, verify.ps1
prompts/                setup, cycle and by-hand prompts, plus the prompt rules
templates/              PROJECT_CONTEXT.md, HANDOVER.md, and the automation hub
docs/                   14 short guides, read in order
resources/              catalog.json and the generated repos.md
scripts/                adopt.py, repo checks, link check, privacy scan
tests/                  tests for adopt.py and both installers
AGENTS.md               rules for AI agents, read first
PROJECT_CONTEXT.md      short facts about this repo for agents
DECISIONS.md            what we chose and why
RUNBOOK.md              how to run the checks, release and roll back
```

## Docs

1. [How it works](docs/01-how-it-works.md)
2. [The workflow cycle](docs/02-workflow-cycle.md)
3. [The router system](docs/03-router-system.md)
4. [The toolkit in plain words](docs/04-toolkit.md)
5. [Skills and subagents](docs/05-skills-and-agents.md)
6. [The automation hub](docs/06-automation-hub.md)
7. [The always-on server](docs/07-always-on-server.md)
8. [The agent fleet blueprint](docs/08-agent-fleet.md)
9. [Security](docs/09-security.md)
10. [Free first](docs/10-free-first.md)
11. [Writing style](docs/11-writing-style.md)
12. [Troubleshooting and uninstall](docs/12-troubleshooting.md)
13. [Make it yours](docs/13-make-it-yours.md)
14. [Use it with any agent](docs/14-any-agent.md)

## Safety and cost

- `adopt.py` writes only new files, its own marked block in `AGENTS.md`, and a one-line pointer for the tools that need it.
- The installer owns only the text between the router markers, it skips anything you changed unless you pass `--force`, and it backs up to `~/.claude/backups/` before every change it makes.
- The framework is free. Your agent may need a plan or an API account. Claude Code needs a paid Claude plan or an API account. Every other tool the installer adds is free, and paid paths stay off until you say yes.
- Third-party tools keep their own licenses. See [resources/repos.md](resources/repos.md). Read [docs/09-security.md](docs/09-security.md) before you add tools of your own.

## Credits and license

Built on the work of many people. See [CREDITS.md](CREDITS.md). This repo's own files are under the [MIT License](LICENSE).
