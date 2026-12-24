# Prompt rules

The agent that runs your prompt cannot see your chat. It also cannot stop and ask you, because you may be asleep while it works. So every prompt carries everything the agent needs and tells it what to do when something is missing.

## The ten rules
1. **No questions first.** The person building the prompt fills gaps with the most likely choice and lists them under "Assumptions".
2. **No questions during the run.** The prompt says: "Do not ask questions. Do not stop without the deliverable."
3. **Name the deliverable.** Files, a URL, a report path. "Done" is a list of things you can check.
4. **Simplified Technical English.** About 80 percent of ASD-STE100: one instruction per sentence, imperative verbs, steps of 20 words or fewer, one word for one meaning, active voice, no idioms.
5. **Numbered steps that each make something checkable.** "Understand the code" is not a step. "List the three files that call `saveOrder`" is a step.
6. **Name the tools and when to use them.** Name only tools the receiver has. In Claude Code prompts, use the router table. For any other agent, describe the action, for example "review the diff in a fresh session".
7. **Shell commands, not slash commands, for installs.** An agent cannot type a slash command into itself. Use commands such as `npx -y skills add ...`, `uv tool install ...`, or `claude plugin ...` in Claude Code.
8. **Manual steps.** Keys, sign-ins, passwords, payments and anything that cannot be undone get skipped and listed at the end. The agent keeps going around them.
9. **Spend nothing.** Free tiers only. A paid path waits for an explicit yes.
10. **Report and hand over.** The agent writes a report file and ends with the prompt for the next tool in the cycle.

## Writing style for text people read
Active voice. Plain, specific words. A mix of short and long sentences. No em dashes, no semicolons, no filler phrases such as "it is important to note". Write what a person would say out loud.

## Skeleton
```text
ROLE:
GOAL:
DELIVERABLE:
RULES:
CONTEXT:
TOOLS:
STEPS:
CHECKS:
REPORT:
HANDOVER:
```
