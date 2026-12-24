---
name: "autoresearch-loop"
description: "Improves a prompt, skill or template by itself with a Karpathy-style loop: fixed yes/no checks, champion re-tests, mutation, logging. Free first. Use for \"autoresearch\", \"self-improving prompt\", \"optimize this prompt automatically\"."
---

# Autoresearch Loop

Pattern from Andrej Karpathy's [`karpathy/autoresearch`](https://github.com/karpathy/autoresearch) (March 2026, MIT). Three roles that never mix:
- **Program** (human edits): the goal, the rules, the budget. Here: `program.md`.
- **Candidate** (the agent edits): the prompt or file being improved. Here: `candidate.txt`.
- **Judge** (nobody edits during a run): the fixed eval suite. Here: `evals.md` plus any check scripts.

This skill makes the pattern general and free first. It also fixes a common flaw in quick versions of the loop: keeping one lucky batch as the bar forever. A batch of 10 is noisy, so a prompt that scores perfectly once can score lower on the next run. A new champion must hold up on a re-test.

## Rules
- Do not ask questions. Write assumptions into `program.md`.
- Never change the evals in the middle of a run. A new eval means a new run with a new baseline.
- Prefer checks that code can run (regex, word count, banned-word list, JSON schema, link check, OCR, pixel colour). Use an AI judge only for what code cannot check. The judge prompt is fixed and never sees why the candidate changed.
- Spend nothing by default. Paid APIs (a metered model API, image generation) run only after the user says yes, with a cycle cap.

## Setup (in the project folder)
```
autoresearch/<run-name>/
  program.md      goal, what may change, what must not change, budget (max cycles), stop rules
  evals.md        3 to 6 yes/no checks, each with how it is measured (code or judge)
  inputs.txt      fixed test inputs, one per line (the same inputs every cycle)
  candidate.txt   current prompt being tested
  champion.txt    best prompt so far
  results.jsonl   one line per cycle: cycle, prompt hash, score per check, total, decision
  state.json      champion mean, champion run scores, cycle number
```
Batch size: 10 outputs per cycle by default. Score = number of passed checks across the batch (for example 4 checks x 10 outputs = 40 max).

## The loop
1. **Baseline:** run the starting prompt on all inputs, score it, save it as champion.
2. **Mutate:** rewrite the champion using the list of failures from the last batch. Change one idea at a time when possible, so you know what helped.
3. **Test:** run the challenger on the same inputs. Score it with the same checks.
4. **Decide:**
   - Challenger beats the champion mean: promote it, then re-test it once in the next cycle before mutating from it. A batch of 10 is noisy.
   - Re-test of the champion: add the score to its run list and update the mean.
   - Otherwise discard the challenger and mutate again from the champion.
5. **Log** every cycle to `results.jsonl`.
6. **Stop** when the champion mean is perfect over 2 runs, or 3 cycles pass with no improvement, or the cycle cap in `program.md` is reached.

## Three ways to run it
- **A. Interactive in your coding agent (no extra cost on a plan, default):** you are the loop. Use subagents, or separate sessions, for the batch (each generates outputs for part of the inputs) and a separate fresh subagent as the judge with only `evals.md` and the outputs. Run the code checks yourself.
- **B. Unattended on an always-on machine (free):** scripts call a local model server, or a gateway such as OmniRoute. For OmniRoute, set in the project `.env` only: `ANTHROPIC_BASE_URL=http://localhost:20128`, `ANTHROPIC_API_KEY=<omniroute key or any placeholder>`, `LLM_MODEL_SMART=auto`, `LLM_MODEL_BALANCED=auto`. Never set `ANTHROPIC_BASE_URL` globally, or Claude Code itself moves off the plan. Trigger with cron, n8n or Hermes Agent.
- **C. Paid loops (only with an explicit yes):** image generation or any metered API. Put a cycle cap and a cost estimate per cycle in `program.md`, log the real cost per cycle in `results.jsonl`, and stop at the cap. Never loop forever on a paid API.

## Free checks first
For images, run code checks before any AI judge: OCR to check spelling and stray digits, pixel sampling to check the palette, image size and aspect ratio. Use them as a free first filter. Then let a judge confirm the flagged images and a small random sample of the rest. Layout rules (for example "one straight row") still need a vision judge.

In a chat app, where no scripts run, use mode A and run the checks yourself.

## Report at the end
Starting score, final champion mean and its run scores, number of cycles, what changed between baseline and champion (a short diff), cost (zero unless a paid path ran), and the champion prompt in full.
