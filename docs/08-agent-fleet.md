# The agent fleet blueprint

A plan for a team of agents that finds a real problem, builds a small product for it, markets it, listens to users and improves itself, on free tiers. This page is the design. A working reference build is [free-agent-fleet](https://github.com/shreyas-tech7/free-agent-fleet), built on Hermes Agent.

Be honest about the goal. Agents can do the work of finding, building and marketing. Nothing here guarantees revenue, and every platform you post on has rules about automation and AI content. Follow them.

## The nodes

| Node | Job | Tools that fit |
|---|---|---|
| Orchestrator | Holds the goal and the budget, assigns work, sends you a daily brief | Hermes Agent schedules and subagents, a Kanban board |
| Research | Finds real pain with proof people pay to fix it, scores each idea | SearXNG, crawl4ai, the `research` subagent |
| Build | Builds and tests the product | Claude Code with this stack, Superpowers, Ponytail, Graphify |
| Marketing | Writes copy and posts as drafts | humanizer, marketingskills, Postiz for scheduling |
| Feedback | Reads replies and support messages, turns them into tickets | A read-only inbox skill, an approved FAQ |
| Security | Vets every install and screens untrusted text | skill-scanner, mcp-scanner, a prompt injection classifier, LlamaFirewall |
| Improver | Reviews traces each week and proposes changes behind gates | autoresearch-loop (free), Hermes Agent Self-Evolution (paid API) |

## Rules that keep it safe

- **You stay in charge.** The fleet asks before it ships, posts, installs or spends. A kill switch stops it at once.
- **Agents never hold tokens.** A small plain-code publisher holds the social and deploy tokens, checks the honesty rules, and sends the post. Agents only hand it drafts.
- **Untrusted text is data.** Web pages, emails, issues and replies pass through a classifier first, and the agent that reads them has no tools that send or spend.
- **Every install gets vetted.** Read the files, scan them, check the trust signals. The Security node can block an install.
- **Free tiers only, checked in code.** The router refuses a paid model. Read each provider's terms: some free tiers train on prompts, some forbid commercial use. Never send customer data to a provider that trains on prompts.
- **Improvements go through gates.** A change ships only when its tests pass and its eval does not drop.

## A daily brief you can read in a minute

The Orchestrator ends each day with 150 words or fewer: what got done, what is next, what hit a limit, and what needs you. You answer in chat. The fleet does the rest.

## Where to start

1. Set up the [always-on server](07-always-on-server.md).
2. Run one node by hand first, usually Research, and read its output for a week.
3. Add nodes one at a time. Each new node starts in dry-run mode.
4. Read the [security page](09-security.md) before any node can post or deploy.
