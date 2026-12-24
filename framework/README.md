# The framework

Run AI agents as staff. You manage, agents work, and checks decide when work is done. This page is the whole framework. The other files in this folder hold the detail.

It works with any agent that can read a markdown file. Nothing here needs a certain vendor, model or paid plan.

## Ten principles

1. **Fix the bottleneck.** Find the one step that limits the result. Work on any other step changes little.
2. **Improve what already works.** Speed up a process that has proven its value before you invent a new one.
3. **Measure first.** Write the baseline number down before you build.
4. **Context is the work.** Give the agent the facts, a goal it can measure, and several examples of great work.
5. **Checks over opinions.** A goal the agent cannot check by itself is not a goal yet.
6. **Do it once by hand.** The hand run shows the real steps and becomes the first example.
7. **Generate wide, then pick.** Agents make many versions fast. A person chooses, edits and ships.
8. **Agents attack, you decide.** Do not ask "is this good?" Ask why it will fail.
9. **The builder never grades itself.** A fresh session, or a different model, judges the work.
10. **Two-way doors go, one-way doors wait.** Reversible work goes ahead. Sending, paying, deleting and publishing wait for a person.

## The roles

| Role | One job | Who can fill it |
|---|---|---|
| Manager | Picks what gets built, sets the finish line, opens one-way doors | You |
| Planner | Turns ideas into specs, briefs and prompts, and attacks the plan | Any chat assistant |
| Lead engineer | Builds, tests, proves and hands over | Any coding agent |
| Operator | Does browser and app steps the coding agent cannot reach | Any agent with a browser, or you |
| Judge | Grades the work against yes or no checks | A fresh session, best from another model family |
| Market judge | Attacks the idea before money or weeks go into it | A fresh session, best from another model family |

One agent can fill several roles in separate sessions. The builder and the judge must never share a session. Full briefs: [roles.md](roles.md).

## The loop

1. **Find the bottleneck** and write its baseline number.
2. **Premise check.** Does this move the goal? If not, it goes on a parking list.
3. **Evidence gate**, for ideas that must earn money. Fill in [templates/EVIDENCE-GATE.md](templates/EVIDENCE-GATE.md) before you build.
4. **Brief.** Write the role, goal, examples and checks with [templates/ROLE-BRIEF.md](templates/ROLE-BRIEF.md).
5. **Build contract.** List each part and the exact check that proves it. A reviewer looks for missing checks.
6. **Build** one thin path that works from start to end. Then widen it. Rules: [working-rules.md](working-rules.md).
7. **Judge.** A fresh judge tries to break it against [quality-bar.md](quality-bar.md). A fail goes back to step 6.
8. **Ship.** The report carries evidence. A person opens the one-way doors.
9. **Compound.** Ask: "Would the system catch this by itself next time?" If not, add a test, a script or a rule, in that order.

## The files

| File | Open it when |
|---|---|
| [roles.md](roles.md) | You start a session and need its brief |
| [decision-tree.md](decision-tree.md) | You start a project and want only the rules that fit |
| [working-rules.md](working-rules.md) | You build: context, verify loops, subagents, model choice, safety |
| [quality-bar.md](quality-bar.md) | You decide whether work is done |
| [automation-ladder.md](automation-ladder.md) | A task keeps coming back |
| [memory.md](memory.md) | Agents forget decisions between sessions |
| [templates/](templates/) | You need a brief, a goal, an SOP, an eval, an evidence gate or a log |

## Start small

Use three things in the first week: the build contract, a separate judge, and the compound step. Add the rest when a real failure asks for it. A setup improves through use, not through planning.

These are working habits, not proven laws. Track your pass rate and time per job, and drop any rule that does not help.
