# The toolkit in plain words

The tools the Claude Code installer adds, what each one does and when you reach for it. For other agents, [14-any-agent.md](14-any-agent.md) lists the closest match. Exact commands, checks and limits live in [global/TOOLKIT.md](../global/TOOLKIT.md). Every tool and resource, with links and licenses, is in [resources/repos.md](../resources/repos.md).

## Core profile

| Tool | In one line | Reach for it when |
|---|---|---|
| Superpowers | Planning, test-first building and debugging skills | You start a feature, a new build or a hard bug |
| Ponytail | Pushes the agent to the least code that works | Any code gets written, and before every release (`/ponytail-review`) |
| Caveman | Short, terse replies that keep the technical detail | Progress messages and agent-to-agent text. Off for anything public. |
| Graphify | A free, local code map the agent queries instead of reading every file | You open an old, large or unknown codebase |
| find-skills | Searches for skills you do not have yet | A job needs a skill that is missing |
| security-audit | Cloudflare's deep security audit | You ask for it, for apps with sign-in, payments or personal data |
| chrome-devtools MCP | Lets Claude Code drive and inspect a real Chrome | You need screenshots, console errors or network traces |
| This stack's skills and subagents | Prompt building, project setup, notes, handover, security gate, landing pages and more | See [05-skills-and-agents.md](05-skills-and-agents.md) |

## Full profile adds

| Tool | In one line | Reach for it when |
|---|---|---|
| rtk | Shrinks noisy command output before the model reads it | Always on after `rtk init -g`. `rtk gain` shows the savings. |
| OmniRoute | A local gateway to free-tier model providers | Your Claude limit hits mid-job, or a script needs free model calls |
| anatomy | Builds an interactive figure that explains a machine or idea | You need to explain how something works |
| humanizer | Removes AI writing tells | Any text a person will read |
| playwright MCP | Browser automation | UI test runs |
| Scanners | semgrep, skill-scanner, mcp-scanner, gitleaks, osv-scanner | The release gate, and vetting new skills or MCP servers |

## Extras you add by hand

Hermes Agent, n8n, Cloudflare Tunnel, LiteLLM, LlamaFirewall and Prompt Guard, a prompt injection classifier, garak, crawl4ai, SearXNG, Postiz, marketingskills, ECC, GhidraMCP and more. Each one has a row in [resources/repos.md](../resources/repos.md) with its license and install command. They stay out of the installer on purpose: each one is big, project-specific, or needs a key.

## Adding a tool yourself

Claude Code may add a tool when it is free, has a trust signal (1,000+ installs, 100+ stars, or a known maker), its files were read before install, a scanner run is clean, and it needs no key to install. Then it gets an entry in TOOLKIT.md and a log line. The full rules are at the bottom of [global/TOOLKIT.md](../global/TOOLKIT.md).
