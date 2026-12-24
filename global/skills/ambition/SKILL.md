---
name: ambition
description: Raises a task before work starts with three directions of ambition from Felix Rieseberg, Altitude (the goal behind the goal), Depth (how the best expert would do it, from raw material, checked by something other than the model) and Range (methods from other fields). Use for a one-line task that matters, or when the user types /ambition. With "rewrite only:" it returns the rewritten prompt and stops.
---

# Ambition

The ideas come from Felix Rieseberg's article "How to be more ambitious: a tutorial for humans with models" (October 2026). This is a short working version. For a fuller skill built from the same article, see [robonuggets/be-ambitious](https://github.com/robonuggets/be-ambitious).

Better, not bigger. Ambition raises the outcome, the standard or the set of methods. It never adds side quests. It never removes a safety rule, an approval or a check.

## Steps
1. Read the task in `$ARGUMENTS`. If it starts with "rewrite only:", stop after step 5.
2. Name the goal behind the goal in one line. Ask yourself what the person will do with the result.
3. Pick the one or two directions that fit:
   - **Altitude.** Aim at the outcome, not the literal task. Example: not "fix this crash" but "make this flow crash-free, and prove it with a test that fails today".
   - **Depth.** Answer four questions. (1) What would a top professional in this field do here that the task does not ask for? (2) What raw material would they start from, instead of something already digested? (3) Which methods and tools would they use? (4) What, other than the user or the agent, would show the result is right?
   - **Range.** Name one or two other fields that would see the task differently, and what their experts actually do.
4. Set one hard, specific target and one outside check. The check is never the agent's own opinion. Use a test, a benchmark, real data, a scanner, a measurement or a third-party tool.
5. Write the rewritten prompt. It states the goal, the target, the method, the check and what counts as a pass. It follows the prompt rules: no questions, a named deliverable, manual steps for keys and sign-ins.
6. Unless the task said "rewrite only:", do the work at the new level. Report against the check honestly, pass or fail.

## Output
```text
GOAL BEHIND THE GOAL: ...
DIRECTIONS: <Altitude, Depth or Range, and why>
TARGET: ...
OUTSIDE CHECK: ... (pass means ...)
REWRITTEN PROMPT:
...
```
