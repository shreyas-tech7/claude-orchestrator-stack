<!-- TOOLKIT-ROUTER:START -->
<!-- Managed by claude-orchestrator-stack. The installer replaces everything between these two markers. Put your own rules above or below them. -->
# Toolkit router

## Read order
1. This file.
2. `PROJECT_CONTEXT.md` in the project root. If it does not exist, run `/project-init`.
3. `graphify-out/GRAPH_REPORT.md`, only for questions about code layout. Ask the map with `graphify query "<question>"` before you open files.
4. `~/.claude/TOOLKIT.md`, only when you need the command, check or limits of a tool.

## Which tool, when
| Job | Use |
|---|---|
| New feature, new build, hard bug | Superpowers. It plans small steps and tests each one. When the prompt says "no questions", write your assumptions into the plan instead of asking. |
| Any code you write | Ponytail. Least code that works. `/ponytail-review` before a release. `/ponytail-audit` once a week. |
| Progress updates, agent-to-agent text | Caveman. Run `/caveman off` before final recaps, docs, prompts and public text. |
| Old, large or unknown codebase | Graphify. `graphify update .` (free, local), read `GRAPH_REPORT.md`, then `graphify query`. |
| Review after each change | `code-reviewer` subagent. It reports and never edits. |
| Code or scripts with no tests | `qa` subagent. It writes and runs tests and reports. |
| Research that needs sources | `research` subagent. |
| A skill you need is missing | `find-skills`, then the vetting rules in TOOLKIT.md. |
| Before every release | `vibe-security-check`, then `/ponytail-review`. |
| Deep security audit | `security-audit` ("security audit this codebase"). Only on request, for apps with sign-in, payments or personal data. Run it again after fixes. |
| One-line task that matters | `/ambition rewrite only: <task>` |
| Prompt for the next tool in the cycle | `/prompt-builder` |
| Between tasks | `/notes`, copy the note, `/clear`, paste. Use `/compact` instead when you continue one long task. |
| Usage limit hit mid-job | `/handover`, then `omniroute run claude --model auto` in a new terminal. |
| Explain a machine or idea with a figure | `/anatomy` |
| Check a page in a real browser | `chrome-devtools` MCP. Use the `playwright` MCP for UI test runs. |

## Standing rules
- Finish the whole job. A plan is not a deliverable. End with a plain recap: what changed, the commands you ran and their results, what you did not test, what is left.
- Before a build, list each part and the check that proves it. Build one thin path from start to end, then widen it.
- Never weaken a check. When the same fix fails twice, change the method. The builder does not grade its own work.
- After a miss, add a test, a script or a rule, in that order, so it cannot happen again.
- Do not ask questions while you work. Pick the most likely reading, write it under "Assumptions", and go.
- Reversible changes inside the request: go ahead. Deleting files, paying, publishing, sending, or anything you cannot undo: stop and ask first.
- Spend nothing. Use free tiers and free tools. A paid path runs only after an explicit yes.
- Keys, sign-ins, passwords and payments are manual steps. Skip them, keep going, and list them under "Manual steps" at the end.
- Never print, commit or paste a secret. Secrets live in `.env` files that git ignores.
- Bugs: score frequency (1 to 5) times severity (1 to 5). Fix a score of 5 or more now. List the rest in the recap.
- Before you build an unfamiliar feature, search GitHub for a maintained library or repo. Reuse it if it passes the vetting rules.
- You may install free, vetted skills. Add each one to TOOLKIT.md with a log line.
- Text a person reads: active voice, plain words, short sentences. No em dashes, no semicolons, no filler words.
- Never set `ANTHROPIC_BASE_URL` in a global config or a shell profile. It sends every Claude Code session through that endpoint instead of your Claude plan.

## Token rules
- Read PROJECT_CONTEXT.md and the map before you open source files.
- Never read the folders listed under "Do not read" in PROJECT_CONTEXT.md.
- Use a subagent for wide searches, so the main context stays small.
- Keep progress messages short. Save the detail for the final recap.
<!-- TOOLKIT-ROUTER:END -->
