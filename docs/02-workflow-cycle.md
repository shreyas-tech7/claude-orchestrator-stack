# The workflow cycle

You act as the product manager. A chat assistant is your planner, a coding agent is your lead engineer, and an agent with a browser is your operator. Prompts carry the work between them.

The steps below name the Claude tools, because that is the setup the installer builds. Any other tool can take any role. [14-any-agent.md](14-any-agent.md) shows how to swap one in.

## The loop, step by step

1. **Plan in Claude chat.** Talk the idea through. When the plan is clear, ask: "Build a prompt for Claude Code to do this." With the `prompt-builder` skill uploaded to the Claude app, the prompt follows every rule in [prompts/rules.md](../prompts/rules.md).
2. **Build in Claude Code.** Paste the prompt. Claude Code plans with Superpowers, writes code with Ponytail, reviews each change with the `code-reviewer` subagent, and tests with the `qa` subagent. It skips anything that needs a key or a sign-in and lists it.
3. **Hand off to the Claude app.** When a step needs a browser where you are signed in, a desktop app or a connector, Claude Code ends with a prompt for the Claude app ([template](../prompts/cycle/code-to-app.md)).
4. **Finish in the Claude app.** The app does those steps, asks you to approve anything that sends, pays, publishes or deletes, then writes a prompt back to Claude Code ([template](../prompts/cycle/app-to-code.md)).
5. **Judge.** Before you ship, a fresh session or another model tries to break the work against the [quality bar](../framework/quality-bar.md).
6. **Repeat** until the report says done. The final handover goes back to Claude chat as a short summary.

## An example: a waitlist page

1. Chat: "I want a waitlist page for a meal-planning app, free hosting, emails saved to a database." You agree on Vite, Supabase and Vercel. Chat writes the Claude Code prompt.
2. Claude Code builds the page with the `cinematic-site-builder` skill, adds a Supabase table with row level security, runs `vibe-security-check`, and builds the site. It cannot create the Supabase project or sign in to Vercel, so it writes a prompt for the Claude app: "Create a Supabase project, then add its URL and publishable key to the Vercel project settings as VITE_SUPABASE_URL and VITE_SUPABASE_PUBLISHABLE_KEY."
3. The Claude app opens Supabase and Vercel in the browser, does the steps, and reports the names of the keys it set (never the values). Its last line is a prompt for Claude Code.
4. Claude Code deploys, opens the live page with the chrome-devtools MCP server, submits a test email, checks the row landed, and writes the final report.

## Daily loops

| Situation | What to run |
|---|---|
| New build | Superpowers plans, Ponytail writes, Caveman keeps updates short, `code-reviewer` after each change, `qa` for code with no tests. |
| Back to an old project | `graphify update .`, read `graphify-out/GRAPH_REPORT.md`, ask the map with `graphify query`, then let Superpowers plan the change. |
| New project folder | `/project-init` writes PROJECT_CONTEXT.md and the map. |
| Before a release | `/ponytail-review` and `vibe-security-check`. Fix, then check again. `security-audit` on request for apps with sign-in, payments or personal data. |
| Between tasks | `/notes`, copy the note, `/clear`, paste. Use `/compact` instead when you continue one long task. |
| Usage limit hit | `/handover`, then `omniroute run claude --model auto` in a new terminal. The new model reads HANDOVER.md. |
| One-line task that matters | `/ambition rewrite only: <task>` before you hand it over. |

## Prompts you run by hand

| Prompt | When |
|---|---|
| [State Machine Hunter](../prompts/by-hand/state-machine-hunter.md) | Signups, checkouts, jobs or webhooks that can stop halfway. |
| [CI Auditor](../prompts/by-hand/ci-auditor.md) | GitHub checks are slow or flaky. Needs `gh auth login`. |
| [Rebuilder](../prompts/by-hand/rebuilder.md) | A messy project that works but nobody wants to touch. |
| [Outside check](../prompts/by-hand/outside-check.md) | Judge finished work in a fresh session, as a stranger would. |

## Working unattended

For jobs that run overnight, use the always-on server ([07-always-on-server.md](07-always-on-server.md)). The same rules apply: no questions, manual steps at the end, a report file, and a handover prompt. You read the report in the morning and paste the handover into Claude chat.
