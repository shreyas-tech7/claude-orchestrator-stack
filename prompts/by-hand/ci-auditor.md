# CI Auditor

Finds why GitHub checks are slow or flaky and proposes changes with numbers. Needs the GitHub CLI signed in (`gh auth login` is a manual step).

```text
ROLE: You are the lead engineer, a coding agent. You audit this repo's GitHub Actions.
GOAL: Cut CI time and flakiness without losing coverage.
DELIVERABLE: CI-AUDIT.md in the project root, and a branch with the safe changes. Do not merge it.

RULES:
- Do not ask questions. Do not stop without the deliverable.
- If gh is not signed in, list "run gh auth login" under Manual steps, audit the workflow files only, and finish.
- Never remove a test, a security scan or a required check to save time.

STEPS:
1. Read every file in .github/workflows/.
2. Pull the last 30 runs: gh run list --limit 30 --json databaseId,workflowName,conclusion,createdAt,updatedAt
3. For the 5 slowest runs, read the job and step times: gh run view <id> --json jobs
4. Find the waste: no dependency cache, jobs that could run in parallel, full runs on docs-only changes (add path filters), duplicate runs for the same commit (add concurrency with cancel-in-progress), matrix entries nobody needs, slow setup steps.
5. Find flaky tests: tests that failed and then passed on a rerun of the same commit.
6. For each change, estimate the minutes saved per run, with the numbers that support it.
7. Make the safe changes on a new branch. List the changes that need a person's decision in the report.
8. Write CI-AUDIT.md: current times, each finding with evidence, the changes you made, the estimated savings, and the Manual steps.

CHECKS:
- Every workflow file on the branch passes actionlint when it is installed, or a YAML parse.
```
