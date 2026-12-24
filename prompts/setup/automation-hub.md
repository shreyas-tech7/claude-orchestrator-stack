# Setup prompt: automation hub

Creates `~/automation-hub`, a workspace for business automations with safe defaults. Paste everything inside the block into your coding agent.

```text
ROLE: You are the lead engineer, a coding agent. You create an automation hub from the claude-orchestrator-stack template.
GOAL: A working hub folder with the router, conventions, the model client and its passing tests.
DELIVERABLE: ~/automation-hub with a git repo, passing tests, and ~/automation-hub/SETUP-REPORT.md.

RULES:
- Do not ask questions. Do not stop without the deliverable.
- Spend nothing. Do not add keys. Do not sign in to anything.
- Never write a real secret to a file. .env stays empty of real keys.

STEPS:
1. If ~/claude-orchestrator-stack does not exist, clone it: git clone https://github.com/shreyas-tech7/claude-orchestrator-stack.git ~/claude-orchestrator-stack
2. If ~/automation-hub already exists, do not change it. Write ~/automation-hub-SETUP-REPORT.md that says "hub already exists" and compares its files with the template. Then finish.
3. Copy ~/claude-orchestrator-stack/templates/automation-hub to ~/automation-hub. Include the hidden files .env.example, .gitignore and .claude/.
4. In ~/automation-hub, run: git init, then copy .env.example to .env.
5. Run the tests: python3 -m unittest discover -s execution -p "test_*.py". All tests must pass.
6. Run: python3 execution/llm.py --dry-run "hello". It must print would_send false.
7. Replace YYYY-MM-DD in docs/CHANGELOG.md with today's date. Commit everything except .env.
8. Write SETUP-REPORT.md: the folder layout, the test result, the gates (ALLOW_PAID and the send flags), and the Manual steps: add keys to .env for the skills you build, start OmniRoute for free unattended model calls, and fill the first slot in docs/SKILL_SLOTS.md.
9. End with a handover prompt for the planner to plan the first skill.

CHECKS:
- git -C ~/automation-hub status shows a clean tree, and .env is not tracked.
- The unittest run ends with OK.
```
