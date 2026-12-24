# Working rules

How agents build, in any tool.

## Instruction files
- Keep `AGENTS.md` near 100 lines. It is a map that points to other files.
- Put hard limits at the top. Leave out vague rules such as "be smart".
- When a mistake happens twice, add a test or a script. Add a rule only when neither can catch it.
- Prune once a month. A rule exists because a model once failed without it. Newer models may not need it.

## Context
- One task per session.
- Quality drops as the context fills. Before that happens, write the state to a file and start a fresh session from it.
- Search first. Open only the files the search names. Do not read a long log whole.
- Point the agent at a script that already works instead of describing the steps.
- Give three or more examples of great work. A person makes or fixes them. An agent never invents them.

## Build loop
1. **Plan** anything bigger than a small edit.
2. **Write the build contract.** Paste this:

   ```text
   Before you build, write the contract: what you will build, and for each part
   the exact check that proves it works. Have a reviewer that did not write the
   contract look for missing checks. Fix the contract. Then build.
   ```
3. **Test first** when the right answer is clear. Watch the test fail, then make it pass.
4. **One thin path** from start to end. Then widen it. Do not build layer by layer.
5. **Look at the result.** Use a browser, screenshots or logs. A green build does not show that the feature works.
6. **Two strikes.** After two failed tries, go back to the last working version and change the method.
7. **Evidence pack.** Commands and results, a screenshot for anything visual, what was not tested, one risk.
8. **Compound.** Turn each miss into a check.

## Subagents and parallel work
- Give a subagent a small task and ask for a short answer.
- Three are enough for most work: a researcher, a reviewer with no context, and a tester.
- No subagents in your tool? Open a second session, paste the brief, and copy the answer back.
- Run sessions in parallel only when they do not touch the same files. Give each one its own git worktree.

## Model choice

| Work | Use |
|---|---|
| Hard design, architecture, review of a plan | The strongest model you have |
| Everyday building and writing | A mid-size model |
| Sorting, tagging, short formatting | A small, cheap or local model |
| Judging | A different model family from the builder |
| Anything with one fixed answer | A script, no model |

When a new model ships, run your saved test tasks on both. Switch only when the pass rate holds or rises.

## Tools and skills
- A skill is a folder with a `SKILL.md`. It loads when a task needs it, so it costs little until then.
- Tool servers (MCP) can fill the context before you type. Connect only the ones the project uses.
- Read every file of a skill, plugin or server before you install it. Prefer official sources.

## Safety
- **The dangerous mix** is private data, untrusted text and a way to send data out. Never hold all three in one session. A session that reads email or chat drafts only.
- Skip permission prompts only inside a sandbox or a repo you can restore.
- Put hard limits in the tool's permission settings or a hook. A sentence in a prompt is not a lock.
- Test an allow rule with `>`, `;`, a pipe and `$( )` added to the command.
- A local server that runs commands must refuse requests from a foreign website. Being on `127.0.0.1` does not protect it.
- Before a release of anything with logins, payments or personal data, run a security review and have a person check the sign-in flow.
