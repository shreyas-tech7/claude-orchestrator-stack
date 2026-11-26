# Repos and resources

Every tool and resource this stack uses or recommends, checked on 2026-11-26. This file is built from `catalog.json` by `python3 scripts/check-repo.py --write-repos`. Edit the JSON, not this file.

Profiles: **core** installs by default. **full** adds more. **extra** is never installed by a script.

## Plugins

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [Superpowers](https://github.com/obra/superpowers) | core | MIT | New feature, new build or hard bug. Plans small steps and tests each one. | `claude plugin install superpowers@anthropic-plugin-directory -y` | free |
| [Ponytail](https://github.com/DietrichGebert/ponytail) | core | MIT | Any code that gets written. /ponytail-review before a release, /ponytail-audit weekly. | `claude plugin marketplace add DietrichGebert/ponytail && claude plugin install ponytail@ponytail -y` | free |
| [Caveman](https://github.com/JuliusBrussee/caveman) | core | Apache-2.0 | Progress messages and agent-to-agent text. /caveman off for docs, prompts and public text. | `claude plugin marketplace add JuliusBrussee/caveman && claude plugin install caveman@caveman -y` | free |

## Skills

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [find-skills](https://github.com/vercel-labs/skills) | core | MIT | A skill you need is missing. Vet what it finds before you install it. | `npx -y skills add vercel-labs/skills --skill find-skills -g -a claude-code -y` | free |
| [security-audit (Cloudflare)](https://github.com/cloudflare/security-audit-skill) | core | MIT | Deep audit on request, for apps with sign-in, payments or personal data. Trigger: security audit this codebase. | `npx -y skills add https://github.com/cloudflare/security-audit-skill --skill security-audit -g -a claude-code -y` | free (heavy on tokens) |
| [anatomy](https://github.com/wheresryan22/anatomy) | full | MIT | /anatomy builds an interactive figure that explains a machine or an idea. | `npx -y skills add wheresryan22/anatomy -g -a claude-code -y` | free |
| [humanizer](https://github.com/blader/humanizer) | full | MIT | /humanizer on any text a person will read. | `npx -y skills add blader/humanizer -g -a claude-code -y` | free |
| [marketingskills](https://github.com/coreyhaines31/marketingskills) | extra | MIT | CRO, copywriting, SEO and launch skills for a marketing project. | `npx -y skills add coreyhaines31/marketingskills -a claude-code -y (run inside the project)` | free |
| [Anthropic skills](https://github.com/anthropics/skills) | extra | see each skill | Official example skills, including skill-creator for writing and testing new skills. | `npx -y skills add anthropics/skills --skill skill-creator -g -a claude-code -y` | free |
| [be-ambitious](https://github.com/robonuggets/be-ambitious) | extra | MIT | A fuller version of the ambition skill, built from the same article. | `npx -y skills add robonuggets/be-ambitious -g -a claude-code -y` | free |
| [SENTINEL](https://github.com/shreyas-tech7/sentinel) | extra | MIT | Deep security audit in Claude chat: upload its skill/ folder as a zip. Also a standard-library static scanner. | zip the skill/ folder and upload it to the Claude app | free |

## Command-line tools

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [Graphify](https://github.com/Graphify-Labs/graphify) | core | Apache-2.0 | Start of work on any old, large or unknown codebase. graphify update . then graphify query. | `uv tool install graphifyy && graphify install` | free (a semantic pass over docs and images uses tokens once) |
| [skills CLI](https://github.com/vercel-labs/skills) | core | MIT | Install, list and update skill folders from GitHub repos. | runs through npx, nothing to install | free |
| [rtk](https://github.com/rtk-ai/rtk) | full | Apache-2.0 | Always on after rtk init -g. Shrinks test, diff, log and build output before the model reads it. | macOS and Linux: `brew install rtk (or the install script in its README), then rtk init -g`<br>Windows: `winget install rtk-ai.rtk, then rtk init -g` | free |
| [OmniRoute](https://github.com/cheaper-inference/OmniRoute) | full | MIT | Usage limit hit mid-job (omniroute run claude --model auto), and free model calls for unattended scripts (hub .env only). | `npm install -g omniroute` | free (bring your own free-tier provider keys) |
| [uv](https://github.com/astral-sh/uv) | core | MIT or Apache-2.0 | Installs the Python tools (Graphify and the scanners) in isolated environments. | macOS and Linux: `curl -LsSf https://astral.sh/uv/install.sh \| sh`<br>Windows: `powershell -ExecutionPolicy Bypass -c "irm https://astral.sh/uv/install.ps1 \| iex"` | free |

## MCP servers

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp) | core | Apache-2.0 | Check a page in a real Chrome: screenshots, console, network, performance. | macOS and Linux: `claude mcp add chrome-devtools --scope user -- npx -y chrome-devtools-mcp@latest`<br>Windows: `claude mcp add chrome-devtools --scope user -- cmd /c npx -y chrome-devtools-mcp@latest` | free |
| [Playwright MCP](https://github.com/microsoft/playwright-mcp) | full | Apache-2.0 | Browser automation for UI test runs. | macOS and Linux: `claude mcp add playwright --scope user -- npx -y @playwright/mcp@latest`<br>Windows: `claude mcp add playwright --scope user -- cmd /c npx -y @playwright/mcp@latest` | free |
| [GhidraMCP](https://github.com/LaurieWired/GhidraMCP) | extra | Apache-2.0 | Reverse engineering practice with Ghidra and an agent, for security learning. | see its README (needs Ghidra) | free |

## Security scanners

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [Semgrep](https://github.com/semgrep/semgrep) | full | LGPL-2.1 | Code scan in vibe-security-check: semgrep scan --config p/default --metrics=off --quiet | `uv tool install semgrep` | free |
| [Cisco skill-scanner](https://github.com/cisco-ai-defense/skill-scanner) | full | Apache-2.0 | Before you install a new skill: skill-scanner scan <folder> | `uv tool install cisco-ai-skill-scanner` | free for the static scan (--use-llm needs a key) |
| [Cisco mcp-scanner](https://github.com/cisco-ai-defense/mcp-scanner) | full | Apache-2.0 | Before you trust a new MCP server: mcp-scanner --scan-known-configs --analyzers yara --format summary | `uv tool install --python 3.13 cisco-ai-mcp-scanner` | free (YARA analyzer) |
| [Gitleaks](https://github.com/gitleaks/gitleaks) | full | MIT | Secret scan in vibe-security-check: gitleaks git . | macOS and Linux: `brew install gitleaks`<br>Windows: binary from the releases page | free |
| [OSV-Scanner](https://github.com/google/osv-scanner) | full | Apache-2.0 | Dependency scan in vibe-security-check: osv-scanner scan source -r . | macOS and Linux: `brew install osv-scanner`<br>Windows: binary from the releases page<br>Go: `go install github.com/google/osv-scanner/v2/cmd/osv-scanner@latest` | free |
| [garak](https://github.com/NVIDIA/garak) | extra | Apache-2.0 | Red-team an LLM app you own for jailbreaks, leaks and injection. | `pip install -U garak` | free with a local model, paid with a metered API |

## Safety guards for agents

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [PurpleLlama (LlamaFirewall, Prompt Guard)](https://github.com/meta-llama/PurpleLlama) | extra | Mixed: MIT for some tools, Llama Community Licenses for the models | Prompt injection and unsafe-output guards for agents that read untrusted content. | `pip install llamafirewall` | free |
| [deberta-v3-base-prompt-injection-v2](https://huggingface.co/protectai/deberta-v3-base-prompt-injection-v2) | extra | Apache-2.0 | An open prompt injection classifier with no gate. Screen untrusted text before an agent reads it. | load it with the transformers library | free (runs locally) |

## Agents, automation and routing

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [Hermes Agent](https://github.com/NousResearch/hermes-agent) | extra | MIT | An always-on agent with schedules, messaging, subagents and sandboxed terminals. The runtime for the agent fleet. | macOS and Linux: `curl -fsSL https://hermes-agent.nousresearch.com/install.sh \| bash`<br>Windows: `iex (irm https://hermes-agent.nousresearch.com/install.ps1)` | free software (model calls cost whatever your provider charges) |
| [Hermes Agent Self-Evolution](https://github.com/NousResearch/hermes-agent-self-evolution) | extra | MIT | Evolve Hermes skills with DSPy and GEPA behind test and size gates. | git clone the repo, then pip install -e ".[dev]" | paid API calls (its README estimates a few dollars per run). Use the free autoresearch-loop skill first. |
| [n8n](https://github.com/n8n-io/n8n) | extra | Sustainable Use License | Triggers and webhooks for unattended workflows on the always-on server. | Docker: `docker run -d --name n8n --restart unless-stopped -p 127.0.0.1:5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n`<br>npx: `npx n8n` | free to self-host |
| [Cloudflare Tunnel (cloudflared)](https://github.com/cloudflare/cloudflared) | extra | Apache-2.0 | Reach a localhost service from the internet without opening a port. | Linux: the official .deb or .rpm from the releases page<br>macOS: `brew install cloudflared`<br>Windows: the installer from the releases page | free |
| [LiteLLM](https://github.com/BerriAI/litellm) | extra | MIT | Backup model router when OmniRoute does not fit. | see its README (Python package: litellm, proxy extra for the server) | free software |
| [ECC](https://github.com/affaan-m/ECC) | extra | MIT | A large agent harness with many agents, skills, hooks and rules. | `npx ecc-universal@2.2.3 setup` | free (paid GitHub App tier for private repos) |

## Research and publishing

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [crawl4ai](https://github.com/unclecode/crawl4ai) | extra | Apache-2.0 | Turn web pages into clean markdown for research agents. | `pip install -U crawl4ai && crawl4ai-setup` | free |
| [SearXNG](https://github.com/searxng/searxng) | extra | AGPL-3.0 | Self-hosted web search for agents, with no search API bill. | Docker: see the official container docs | free |
| [Postiz](https://github.com/gitroomhq/postiz-app) | extra | AGPL-3.0 | Self-hosted social media scheduler for a marketing agent. Drafts first, a person approves. | Docker: see the official docker compose docs | free to self-host |
| [Firecrawl](https://github.com/firecrawl/firecrawl) | extra | AGPL-3.0 for the server, see the repo | Hosted scraping and crawling with a free tier. | needs a free API key, so it is always a manual step | free tier with a key |

## Lists, patterns and references

| Name | Profile | License | Use when | Install | Cost |
|---|---|---|---|---|---|
| [awesome-freellm-apis](https://github.com/open-free-llm-api/awesome-freellm-apis) | extra | MIT | Find free model API providers for OmniRoute. |  | free |
| free-llm-api-resources (unreachable on 2026-11-26) | extra | MIT | A popular list of free and trial model APIs. |  | free |
| [awesome-agent-skills](https://github.com/VoltAgent/awesome-agent-skills) | extra | MIT | Browse community skills. Vet each one before you install it. |  | free |
| [autoresearch](https://github.com/karpathy/autoresearch) | extra | MIT | The original program, candidate and judge loop that the autoresearch-loop skill follows. |  | free |
| [free-agent-fleet](https://github.com/shreyas-tech7/free-agent-fleet) | extra | MIT | A reference build of the agent fleet blueprint on Hermes Agent, free tiers only. | Linux: see its README | free |
