# Skills and subagents

A skill is a folder with a `SKILL.md` file that teaches an agent one job. The format is open, and many agents load it. In the table, "Claude Code" means any coding agent, and "the Claude app" means any chat assistant that accepts skills. A subagent is a separate agent with its own context and tools, which the main session can send work to. This stack ships 12 skills and 3 subagents in [global/](../global).

## Skills

| Skill | What it does | How to call it | Runs in |
|---|---|---|---|
| prompt-builder | Writes paste-ready prompts for the next tool in the cycle, with all the rules built in | "Build a prompt for Claude Code to ..." | Claude Code and the Claude app |
| project-init | Writes PROJECT_CONTEXT.md, the AGENTS.md pointer and the Graphify map | `/project-init` | Claude Code |
| notes | A 25-line note to carry a session across `/clear` | `/notes` | Claude Code |
| handover | Writes HANDOVER.md when your usage limit hits, so another agent or model can continue | `/handover` | Claude Code |
| ambition | Raises a task with Altitude, Depth and Range before work starts | `/ambition rewrite only: <task>` | Claude Code and the Claude app |
| vibe-security-check | A fast security gate for AI-built web apps: secrets, RLS, validation, packages, auth, rate limits, CORS, uploads | "Run vibe-security-check" | Claude Code and the Claude app |
| cinematic-site-builder | Premium landing pages with no intake questions, checked and deployed free | "Build a landing page for ..." | Claude Code |
| autoresearch-loop | Improves a prompt or skill with fixed checks, champion re-tests and a log | "autoresearch this prompt" | Claude Code and the Claude app |
| fable-playbook | How to plan, split and check any task with more than two steps | Loads on its own for multi-step work | Both |
| meeting-notes | Transcript or rough notes to decisions, action items and open questions | Paste a transcript and ask for notes | Both |
| content-repurposer | One piece of content to drafts for X, LinkedIn, a newsletter and short video | "Turn this into posts" | Both |
| invoice-extractor | Invoices and receipts to CSV and JSON, with a math check | "Extract these invoices" | Claude Code |

## Subagents

The files in `global/agents/` use the Claude Code format. In another tool, paste the text below the frontmatter into a fresh session.

| Subagent | Job | Can edit files? |
|---|---|---|
| code-reviewer | Zero-context review of the latest change, with a verdict and findings by file and line | No |
| qa | Writes and runs tests for code that has none, and reports | Test files only |
| research | Current facts with sources, saved as a brief | Only the brief |

Claude Code calls them on its own when the router says so. You can also ask: "Use the code-reviewer subagent on this change."

## Skills for Claude chat

Claude chat does not read `~/.claude/skills/`. To give chat the same prompt rules, upload the skills yourself:

1. The installer zips 9 skills into `dist/app-skills/` in this repo.
2. In the Claude app, open the skills settings and upload each zip.
3. Optional: for deep security audits in chat, zip the `skill/` folder of [SENTINEL](https://github.com/shreyas-tech7/sentinel) and upload it too. It is named `security-audit`, like the Cloudflare skill, so keep it in the Claude app only.

The zips use only the frontmatter keys that the upload accepts. `scripts/check-repo.py` checks that on every change.

## Writing a new skill

1. Ask Claude Code: "Create a skill that ..." With the `skill-creator` skill from [anthropics/skills](https://github.com/anthropics/skills) installed, it drafts, tests and tunes the description for you.
2. Follow the house rules: no questions, a named output, a free path first, gates for anything that sends or spends, manual steps at the end.
3. Keep the description specific. Claude decides when to load a skill from its description alone.
4. Run `python3 scripts/check-repo.py` if the skill lives in this repo.
