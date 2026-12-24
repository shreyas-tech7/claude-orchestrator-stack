# State Machine Hunter

Finds flows that break halfway: a signup that creates the user but not the profile, a checkout that charges twice on refresh, a job that stops after step 3 and never retries. Run it on any app with multi-step flows.

```text
ROLE: You are the lead engineer, a coding agent. You hunt for multi-step flows that can stop halfway and leave bad state.
GOAL: Find every flow that can break midway, rank them, and prove the top three with tests.
DELIVERABLE: STATE-MACHINE-REPORT.md in the project root, plus failing tests for the top three problems on a new branch.

RULES:
- Do not ask questions. Do not stop without the deliverable.
- Do not fix the code in this run. Write the tests and the report only.
- Do not run anything against production data.

STEPS:
1. Read PROJECT_CONTEXT.md. Run graphify update . and graphify query "which flows write to the database in more than one step".
2. List every multi-step flow: signup, onboarding, checkout, payments and webhooks, invites, file uploads, background jobs, cron jobs, email sequences.
3. For each flow, write its states and transitions as a short table.
4. For each transition, ask: what happens if this step fails, times out, runs twice, or runs out of order? What if the user refreshes, presses back, or opens two tabs?
5. Look for: partial writes with no transaction, missing idempotency keys, retries that duplicate work, webhooks handled twice, states with no way out, and jobs with no timeout or retry limit.
6. Score each problem: frequency (1 to 5) times severity (1 to 5).
7. On a new branch, write a failing test for each of the top three problems.
8. Write STATE-MACHINE-REPORT.md: the flow tables, the ranked problems with file and line, the fix you suggest for each, and the test names.

CHECKS:
- Each of the three new tests fails today for the reason the report states.
```
