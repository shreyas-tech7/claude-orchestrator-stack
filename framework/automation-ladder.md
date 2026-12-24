# Automation ladder

A repeated task climbs one rung at a time. Each rung needs proof from the rung below.

| Rung | Runs when | Climb when |
|---|---|---|
| 1. Prompt | You type it | You typed the same thing twice |
| 2. Skill | You call it | It passes 9 of 10 runs |
| 3. Loop | A timer starts it on your machine | Your machine is the weak link, or other people need it |
| 4. Routine | A schedule or webhook starts it on a server | Top rung |

While you watch each run, 8 of 10 is enough. Plain schedulers work with any agent: cron, Task Scheduler, a CI schedule or a workflow tool, plus your agent's non-interactive mode.

## Rules
- **Bring the process.** You design the steps and judge the output. Reliability is the product of the steps: three steps at 80% each finish only about half the time.
- **Steps with one right answer become scripts.**
- **Keep people where people matter.** Automate data entry, reports and first drafts. Keep a person in sales calls, bad news and final approval.
- **Every loop has a check, a limit and a log.**

## The eval loop
Use it to prove or improve a prompt, a skill or an automation.
1. Read ten real outputs. Write one note per problem. Group the notes into named failures.
2. Write one yes or no check per failure that matters, in [templates/EVAL.md](templates/EVAL.md). Use a script when the answer is objective.
3. Run the task ten times on fixed inputs. Save every output.
4. A person marks each run pass or fail.
5. Below the bar? Write three variants that differ in kind. Run each one ten times. Keep the best.
6. Before a model replaces the person as judge, compare the two on at least 20 outputs. Fix the judge if it passes work the person failed.
7. Log the score. Keep the inputs, so you can run them again on a new model.

## Self-heal block
Paste this at the end of every skill or routine that runs alone:

```text
If a step fails, find the cause, fix it, and run it again.
Limits: no paid steps, no sends, no deletes. Never weaken a check or edit a test to pass it.
After two failed fixes, stop. Write one line to the error log:
date | routine | step | what happened | what was tried
```

## Maintenance
- Most breaks are expired logins. List each credential by name and location in the SOP.
- Send every failure to one place that a person reads.
