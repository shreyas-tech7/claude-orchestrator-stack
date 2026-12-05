# claude-orchestrator-stack

[![checks](https://github.com/shreyas-tech7/claude-orchestrator-stack/actions/workflows/checks.yml/badge.svg)](https://github.com/shreyas-tech7/claude-orchestrator-stack/actions/workflows/checks.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A free-first Claude setup for people who direct AI agents instead of writing every line of code. Claude chat plans. Claude Code builds. The Claude desktop app handles the browser and your accounts. A short router keeps every session cheap, and a fixed set of rules lets the agents finish jobs without stopping to ask you things.

One installer sets it all up on macOS, Linux, WSL or Windows. It is safe to run twice, it backs up anything it changes, and it has a dry-run mode.

## What you get

- **A build cycle** across Claude chat, Claude Code and the Claude app, where every run ends with the prompt for the next tool.
- **A token-light router**: a short `CLAUDE.md` with "which tool, when", a full `TOOLKIT.md` registry that loads only on demand, a `PROJECT_CONTEXT.md` per project, and a free code map from Graphify.
- **12 skills**: prompt-builder, project-init, notes, handover, ambition, vibe-security-check, cinematic-site-builder, autoresearch-loop, fable-playbook, meeting-notes, content-repurposer, invoice-extractor.
- **3 subagents**: code-reviewer, qa and research.
- **Plugins and tools**: Superpowers, Ponytail, Caveman, Graphify, find-skills, Cloudflare's security-audit, the Chrome DevTools MCP server. The full profile adds rtk, OmniRoute, anatomy, humanizer, the Playwright MCP server and five security scanners.
- **Paste-ready prompts** to set up a new machine, an always-on server or an automation hub, the three cycle handoffs, and four prompts you run by hand.
- **An automation hub template** with gates for sends and spends, free paths, and a model client that refuses paid endpoints by default.
- **Blueprints** for an always-on server and a self-improving agent fleet.
- **A catalog of 40+ vetted repos** with licenses and install commands.

## Quick start for people

You need Claude Code with a paid Claude plan or a Console API account, plus git, Node.js 22 or newer, Python 3.11 or newer, and [uv](https://github.com/astral-sh/uv). The installer tells you what is missing.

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

Want everything? Add `--profile full` (or `-Profile full` on Windows).

Then:
1. Do the manual steps listed in `~/.claude/STACK-SETUP-REPORT.md`.
2. Upload the zip files in `dist/app-skills/` to the Claude app, so Claude chat follows the same prompt rules.
3. Open Claude Code in a project and run `/project-init`.
4. Read [docs/02-workflow-cycle.md](docs/02-workflow-cycle.md) for the daily loop.

## Quick start for AI agents

Paste this into Claude Code on the machine you want to set up:

```text
Clone https://github.com/shreyas-tech7/claude-orchestrator-stack to ~/claude-orchestrator-stack and follow its AGENTS.md to set up this machine with the full profile. Do not ask questions. Do not stop without the setup report.
```

The longer version, with every check spelled out, is [prompts/setup/new-machine.md](prompts/setup/new-machine.md). Agents start at [AGENTS.md](AGENTS.md).

## Profiles

| Profile | Installs | Pick it when |
|---|---|---|
| core (default) | Router, registry, 12 skills, 3 subagents, Superpowers, Ponytail, Caveman, Graphify, find-skills, security-audit, Chrome DevTools MCP | You want the workflow with the fewest moving parts |
| full | Core, plus rtk, OmniRoute, anatomy, humanizer, Playwright MCP, semgrep, skill-scanner and mcp-scanner (gitleaks and osv-scanner through Homebrew when present) | You want the whole setup |
| extra | Nothing automatic. Hermes Agent, n8n, Cloudflare Tunnel, LiteLLM, LlamaFirewall, garak, crawl4ai, SearXNG, Postiz, ECC and more, each with its command in [resources/repos.md](resources/repos.md) | A project needs one of them |

## How it works

```mermaid
flowchart LR
  A["Claude chat: think and write the prompt"] -->|prompt| B["Claude Code: build, test, review"]
  B -->|"prompt for steps it cannot do"| C["Claude app: browser, desktop apps, connectors"]
  C -->|"prompt with what it finished"| B
  B -->|"report and handover"| A
  B -.->|"unattended jobs"| D["Always-on server: Hermes Agent, n8n, OmniRoute"]
```

Every prompt and skill follows the same rules: no questions during a run, a named deliverable, reversible work goes ahead while deleting, paying, publishing and sending wait for your yes, keys and sign-ins become manual steps, free tools first, and every run ends with a report and a handover prompt. The full picture is in [docs/01-how-it-works.md](docs/01-how-it-works.md).

## Daily use

| Situation | Do this |
|---|---|
| New build | Ask Claude chat for a prompt, paste it into Claude Code. Superpowers plans, Ponytail writes, code-reviewer checks each change. |
| Old project | `graphify update .`, then `graphify query "<question>"` before you open files. |
| New project folder | `/project-init` |
| Before a release | `/ponytail-review` and the `vibe-security-check` skill |
| Between tasks | `/notes`, copy, `/clear`, paste |
| Usage limit hit | `/handover`, then `omniroute run claude --model auto` |
| A task that matters | `/ambition rewrite only: <task>` |

## Repo map

```text
global/                 copied into ~/.claude
  CLAUDE.md             the router block
  TOOLKIT.md            the full registry
  agents/               code-reviewer, qa, research
  skills/               the 12 skills
install/                install.sh, install.ps1, verify.sh, verify.ps1
prompts/                setup, cycle and by-hand prompts, plus the prompt rules
templates/              PROJECT_CONTEXT.md, HANDOVER.md, and the automation hub
docs/                   13 short guides, read in order
resources/              catalog.json and the generated repos.md
scripts/                repo checks, link check, privacy scan
tests/                  installer tests for bash and PowerShell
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

## Safety and cost

- The installer never deletes your files. It owns only the text between the router markers, it skips anything you changed unless you pass `--force`, and it backs up before every change to `~/.claude/backups/`.
- Claude Code needs a paid Claude plan or an API account. Everything else here is free, and paid paths stay off until you say yes.
- Third-party tools keep their own licenses. See [resources/repos.md](resources/repos.md). Read [docs/09-security.md](docs/09-security.md) before you add tools of your own.

## Credits and license

Built on the work of many people. See [CREDITS.md](CREDITS.md). This repo's own files are under the [MIT License](LICENSE).
