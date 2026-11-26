# TOOLKIT

The full registry for this machine. Claude Code reads it only when it needs a tool's command, check or limits. The short "which tool, when" table lives in `~/.claude/CLAUDE.md`.

Every entry has the same fields: what it is, how to install it, how to check it, when to use it, and its limits. Profiles: **core** installs by default, **full** adds more, **extra** is never installed by a script.

Last checked: 2026-11-26.

## Plugins

### Superpowers (core)
- What: skills library for planning, test-driven development and debugging. [obra/superpowers](https://github.com/obra/superpowers), MIT.
- Install: `claude plugin install superpowers@anthropic-plugin-directory -y`. Older Claude Code: `superpowers@claude-plugins-official`. Fallback: `claude plugin marketplace add obra/superpowers-marketplace` then `claude plugin install superpowers@superpowers-marketplace -y`.
- Check: `claude plugin list --json` shows an id that starts with `superpowers@`.
- Use when: a new feature, a new build or a hard bug.
- Limits: it asks questions by design. In a no-questions prompt, tell it to write assumptions into the plan. Skip it for one-line fixes.

### Ponytail (core)
- What: forces the least code that works. [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), MIT. Only install it from that repo or `@dietrichgebert/ponytail` on npm.
- Install: `claude plugin marketplace add DietrichGebert/ponytail` then `claude plugin install ponytail@ponytail -y`.
- Check: `claude plugin list --json` shows `ponytail@ponytail`.
- Use when: any code gets written. `/ponytail-review` before a release, `/ponytail-audit` once a week. Also `/ponytail-debt`, `/ponytail-gain`, `/ponytail-help`.
- Limits: by default it writes a local cost row per task to `~/.config/ponytail/band/`. Nothing leaves the machine unless you set its webhook option.

### Caveman (core)
- What: short, terse replies that keep technical detail. [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman), Apache-2.0.
- Install: `claude plugin marketplace add JuliusBrussee/caveman` then `claude plugin install caveman@caveman -y`.
- Check: `claude plugin list --json` shows `caveman@caveman`.
- Use when: progress messages and agent-to-agent text. Modes: `/caveman`, `/ultracave`. `/caveman off` stops it.
- Limits: it turns on at every session start. Turn it off for final recaps, docs, prompts and public text. The separate caveman CLI (`npx @caveman-ai/cli`) sends usage stats by default (`caveman telemetry off` or `DO_NOT_TRACK=1` stops that). This stack installs the plugin only.

## Command-line tools

### Graphify (core)
- What: builds a code map of a repo so Claude reads the map instead of every file. [Graphify-Labs/graphify](https://github.com/Graphify-Labs/graphify), Apache-2.0. The PyPI name has two y's: `graphifyy`.
- Install: `uv tool install graphifyy` then `graphify install` (adds the `/graphify` skill and a short note to `~/.claude/CLAUDE.md`).
- Check: `graphify --help` runs.
- Use when: you start work on any old, large or unknown codebase. `graphify update .` builds `graphify-out/` with no LLM and no cost. Then `graphify query "<question>"`, `graphify path A B` or `graphify explain <name>` before you open files.
- Limits: needs Python 3.11.5 to 3.14. The code map is free. A semantic pass over docs, PDFs or images (`/graphify .`) costs tokens once.

### rtk (full)
- What: shrinks command output (tests, diffs, logs, builds) before the model reads it. [rtk-ai/rtk](https://github.com/rtk-ai/rtk), Apache-2.0.
- Install: macOS or Linux with Homebrew: `brew install rtk`. Windows: `winget install rtk-ai.rtk`. Other: `curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh`. Then `rtk init -g` to hook it into Claude Code.
- Check: `rtk gain` shows the savings dashboard. A different project named rtk exists on crates.io. If `rtk gain` fails, you have the wrong one.
- Use when: always on after `rtk init -g`. Run `rtk gain` to see what it saved.
- Limits: after a week, `rtk gain` shows one line about the paid version at most once a day. `pro_hint = false` in its `config.toml` turns that off.

### OmniRoute (full)
- What: local gateway that routes requests to free-tier model providers with fallback. [cheaper-inference/OmniRoute](https://github.com/cheaper-inference/OmniRoute) (moved from diegosouzapw/OmniRoute), MIT.
- Install: `npm install -g omniroute`. Needs Node 22.22 or newer in the 22 line, or Node 24 or newer.
- Check: `omniroute doctor`.
- Start: `omniroute` (dashboard at http://localhost:20128). `omniroute setup` runs a first-run wizard. Connect providers in the dashboard with their own free API keys.
- Use when, role 1: your Claude usage limit hits mid-job. Run `/handover`, then `omniroute run claude --model auto` in a new terminal. `--dry-run` prints the exact environment first. If `auto` has no route, pick a model from `omniroute models`.
- Use when, role 2: a free model backend for unattended scripts. Set it only in that project's `.env`: `ANTHROPIC_BASE_URL=http://localhost:20128` and `LLM_MODEL_SMART=auto` (see the automation hub template).
- Limits: never run `omniroute configure claude` (it writes the route into `~/.claude/settings.json` for every session). Never set `ANTHROPIC_BASE_URL` in a shell profile. Use API-key and free-tier providers only. Never route a subscription login through it. Read each provider's terms: some free tiers train on prompts or forbid commercial use.

### Security scanners (full)
- semgrep: `uv tool install semgrep`. Run `semgrep scan --config p/default --metrics=off --quiet`. Registry configs report rule metrics unless `--metrics=off` is set. LGPL-2.1.
- skill-scanner: `uv tool install cisco-ai-skill-scanner`. Run `skill-scanner scan <skill-folder>` before you install a new skill. The static scan is free. `--use-llm` needs a key. Apache-2.0.
- mcp-scanner: `uv tool install --python 3.13 cisco-ai-mcp-scanner`. Run `mcp-scanner --scan-known-configs --analyzers yara --format summary`. The YARA scan is free. Apache-2.0.
- gitleaks: `brew install gitleaks`, or a binary from [its releases page](https://github.com/gitleaks/gitleaks/releases). Run `gitleaks git .` (older versions: `gitleaks detect --source .`). MIT. The maintainer now ships security fixes only.
- osv-scanner: `brew install osv-scanner`, a binary from [its releases page](https://github.com/google/osv-scanner/releases), or `go install github.com/google/osv-scanner/v2/cmd/osv-scanner@latest`. Run `osv-scanner scan source -r .`. Apache-2.0.

## Skills from other repos (installed with the skills CLI)

The [skills CLI](https://github.com/vercel-labs/skills) (MIT) installs a skill folder into `~/.claude/skills/`. Non-interactive form: `npx -y skills add <repo> [--skill <name>] -g -a claude-code -y`. List with `npx skills list`. Update with `npx skills update`.

### find-skills (core)
- Install: `npx -y skills add vercel-labs/skills --skill find-skills -g -a claude-code -y`
- Check: `~/.claude/skills/find-skills/SKILL.md` exists.
- Use when: a skill you need is missing. Then follow the vetting rules below before you install what it finds.

### security-audit (core)
- What: deep security audit with a coverage ledger and validated findings. [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill), MIT.
- Install: `npx -y skills add https://github.com/cloudflare/security-audit-skill --skill security-audit -g -a claude-code -y`
- Check: `~/.claude/skills/security-audit/SKILL.md` exists.
- Use when: the user asks, for apps with sign-in, payments or personal data. Trigger: "security audit this codebase".
- Limits: heavy on tokens. Zero `confirmed` findings does not mean safe. Read every `needs_validation` item. Run it again after fixes.

### anatomy (full)
- What: builds an interactive figure that explains a machine or an idea. [wheresryan22/anatomy](https://github.com/wheresryan22/anatomy), MIT.
- Install: `npx -y skills add wheresryan22/anatomy -g -a claude-code -y`
- Use when: `/anatomy <subject>`. About 20 minutes per build. Needs Node 20.10 or newer.
- Limits: check where each number came from before you share the figure.

### humanizer (full)
- What: removes common AI writing tells from text. [blader/humanizer](https://github.com/blader/humanizer), MIT.
- Install: `npx -y skills add blader/humanizer -g -a claude-code -y`
- Use when: `/humanizer` on any text a person will read.

## MCP servers

### chrome-devtools (core)
- What: lets Claude Code drive and inspect a real Chrome: pages, console, network, performance, screenshots. [ChromeDevTools/chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp), Apache-2.0.
- Install: `claude mcp add chrome-devtools --scope user -- npx -y chrome-devtools-mcp@latest`. On Windows: `claude mcp add chrome-devtools --scope user -- cmd /c npx -y chrome-devtools-mcp@latest`.
- Check: `claude mcp get chrome-devtools`.

### playwright (full)
- What: browser automation for UI test runs. [microsoft/playwright-mcp](https://github.com/microsoft/playwright-mcp), Apache-2.0.
- Install: `claude mcp add playwright --scope user -- npx -y @playwright/mcp@latest`. On Windows, put `cmd /c` before `npx`.

## Skills and subagents from this stack

These live in `~/.claude/skills/` and `~/.claude/agents/`. Source: the `global/` folder of claude-orchestrator-stack.

| Name | Kind | Use when |
|---|---|---|
| project-init | skill | A project has no PROJECT_CONTEXT.md, or you open an old repo. Writes PROJECT_CONTEXT.md, the CLAUDE.md pointer and the Graphify map. |
| notes | skill | Between tasks. `/notes`, copy, `/clear`, paste. |
| handover | skill | Usage limit hit. Writes HANDOVER.md, then you run OmniRoute. |
| ambition | skill | A one-line task that matters. `/ambition rewrite only: <task>`. |
| prompt-builder | skill | You need a prompt for the next tool in the cycle. |
| vibe-security-check | skill | Before every release. Fast gate. |
| cinematic-site-builder | skill | Landing pages and hero sections, deployed free. |
| autoresearch-loop | skill | Improve a prompt, skill or template with fixed checks. |
| fable-playbook | skill | Plan, split and check any task with more than two steps. |
| meeting-notes | skill | Transcript or rough notes to decisions and action items. |
| content-repurposer | skill | One piece of content to platform drafts. |
| invoice-extractor | skill | Invoices and receipts to CSV and JSON. |
| code-reviewer | subagent | After each change. Reports only. |
| qa | subagent | Code with no tests. Writes and runs tests. |
| research | subagent | Current facts with sources. |

## Extras (never installed by a script)

See `resources/repos.md` in the stack repo for the full list with links: Hermes Agent, n8n, Cloudflare Tunnel, LiteLLM, LlamaFirewall, Prompt Guard, garak, crawl4ai, SearXNG, Postiz, marketingskills, ECC, GhidraMCP and more. Firecrawl needs a free API key, so it is always a manual step.

## Workflows
- New build: Superpowers plans, Ponytail writes, Caveman chats, `code-reviewer` after each change, `qa` for code with no tests, then `/ponytail-review` and `vibe-security-check`.
- Back to an old project: `graphify update .`, read `GRAPH_REPORT.md`, ask the map, then Superpowers plans the change.
- Before release: `/ponytail-review`, `vibe-security-check`, fix, check again. Deep `security-audit` on request.
- Limit hit: `/handover`, then `omniroute run claude --model auto`. The new model reads HANDOVER.md first.

## Vetting rules (add a tool)
Claude Code may install a new tool when all of these are true:
1. It is free for this job: open source, or a free tier with no card.
2. It has at least one trust signal: 1,000 or more installs, 100 or more GitHub stars, or a known maker.
3. You read every file it installs first: SKILL.md, scripts, hooks and MCP config.
4. A scan is clean, when the scanner is installed: `skill-scanner scan <folder>` for skills, `mcp-scanner` for MCP servers.
5. It needs no key, sign-in or payment to install. If it does, list it as a manual step instead.

Then add an entry to this file with the same fields, and add a line to the log below.

## Log
- 2026-11-26: registry created from claude-orchestrator-stack 1.0.0.
