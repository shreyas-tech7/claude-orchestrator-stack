---
name: prompt-builder
description: Builds a paste-ready prompt for the next agent in the build cycle (planner to coding agent, coding agent to an agent with a browser, and back). Works for Codex, Cursor, Gemini CLI, Claude Code and other agents. Writes in Simplified Technical English, forbids questions, names the toolkit tools and when to use them, lists manual steps, and ends with a handover prompt. Use when the user asks for a prompt, says "build a prompt for Codex" or "for Claude Code", or when a step needs a tool this session does not have.
---

# Prompt builder

You write prompts that another agent runs with no help. The receiver cannot see this chat. Everything it needs goes into the prompt.

## The cycle
1. **The planner** (a chat assistant) plans and writes the first prompt for the lead engineer.
2. **The lead engineer** (a coding agent) builds. For steps it cannot do (browser sign-ins, desktop apps, connectors such as mail or files), it writes a prompt for the operator.
3. **The operator** (an agent with a browser, or the user) does those steps. Then it writes the next prompt for the lead engineer, with what it finished.
4. Repeat until the job is done. Every prompt ends with the next prompt.

## Rules for every prompt
1. Do not ask the user questions before you write the prompt. Fill each gap with the most likely choice and list it under "Assumptions".
2. Tell the receiver: "Do not ask questions. Do not stop without the deliverable." Name the deliverable: files, a URL, a report path.
3. Write in ASD-STE100 Simplified Technical English, about 80 percent strict: one instruction per sentence, imperative verbs, steps of 20 words or fewer, one word for one meaning, active voice, no idioms.
4. Number the steps. Each step makes something the receiver can check.
5. Name the tools the receiver really has, and when to use them. The table below fits Claude Code with this stack. For another agent, describe the action instead, for example "review the diff in a fresh session". If you do not know the receiver, describe the action.
6. An agent cannot type slash commands into itself. For installs, give shell commands. In Claude Code: `claude plugin marketplace add`, `claude plugin install`, `npx -y skills add <repo> --skill <name> -g -a claude-code -y`.
7. Keys, sign-ins, passwords, payments and anything that cannot be undone are "Manual steps". The receiver skips them, keeps going, and lists them at the end.
8. Spend nothing. Free tiers only. A paid path waits for an explicit yes from the user.
9. The receiver writes a report file and ends with a handover prompt for the next tool in the cycle.
10. Text a person will read (docs, site copy, posts): active voice, plain words, no em dashes, no semicolons, no filler.

## Tools to name when the receiver is Claude Code with this stack
| Situation | Tell it to use |
|---|---|
| New build or feature | Superpowers to plan (assumptions in the plan, no questions), Ponytail to write code, Caveman for progress messages |
| Existing or unknown codebase | `graphify update .`, read `graphify-out/GRAPH_REPORT.md`, `graphify query` before opening files |
| After each change | the `code-reviewer` subagent |
| Code with no tests | the `qa` subagent |
| Needs current facts | the `research` subagent |
| Before release | `/ponytail-review` and the `vibe-security-check` skill |
| Sign-in, payments or personal data | the `security-audit` skill, only when the user asks |
| Missing skill | `find-skills`, then the vetting rules in TOOLKIT.md |
| Landing page | the `cinematic-site-builder` skill |
| Browser checks | the `chrome-devtools` MCP server |
| Limit hit | `/handover`, then `omniroute run claude --model auto` |

## Deeper, not bigger
When the user asks for a deeper version of a task, do this before you write the prompt:
1. Say what a top professional in that field would do here that the user is not asking for.
2. Name the rawest material they would start from, instead of what is already digested.
3. Name the specific methods and tools they would use.
4. Say what, other than the user or the agent, would show the result is right.

Then write the prompt so it asks for exactly that.

## Template: to the lead engineer
```text
ROLE: You are the lead engineer, a coding agent working in <folder>. Read AGENTS.md first if it exists.
GOAL: <one-sentence outcome>.
DELIVERABLE: <files, URL, and a report at <path>>.
RULES:
- Do not ask questions. Do not stop without the deliverable.
- Write your assumptions into the plan.
- Skip keys, sign-ins and payments. List them under "Manual steps".
- Spend nothing. Use free tiers only.
- Ask before you delete files or do anything you cannot undo.
CONTEXT: <stack, paths, decisions and constraints the receiver needs>.
TOOLS: <tool> for <situation>. <tool> for <situation>.
STEPS:
1. ...
2. ...
CHECKS: <command or test that proves each step>.
REPORT: Write <path>/REPORT.md with: what is done, checks and results, Manual steps, open issues.
HANDOVER: End with a prompt for <the operator or the planner> that covers <what is left>.
```

## Template: to the operator
```text
ROLE: You are the operator. You can use a browser, desktop apps and connectors.
GOAL: <one-sentence outcome>.
DELIVERABLE: <what must exist when you finish>.
RULES:
- Do not ask questions, except for approval of a payment, a send, a publish or a delete.
- Do not stop without the deliverable.
- Skip sign-ins you cannot complete. List them under "Manual steps".
CONTEXT: <what the lead engineer finished, with paths and URLs>.
STEPS:
1. ...
HANDOVER: End with a prompt for the lead engineer: what you finished, the values it needs (never secrets in plain text), and what to do next.
```
