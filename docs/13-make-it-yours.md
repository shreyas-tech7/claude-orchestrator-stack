# Make it yours

This stack is a starting point. Change it until it fits how you work.

## Safe places to edit

| You want to | Edit |
|---|---|
| Add rules to one project, for any agent | The project's `AGENTS.md`, above or below the `AGENT-FRAMEWORK` markers. |
| Change the framework for one project | `docs/agent-framework/` in that project. The script keeps your changes. |
| Change the framework for good | `framework/` in your fork. |
| Add your own standing rules in Claude Code | `~/.claude/CLAUDE.md`, above or below the router markers. The installer never touches that text. |
| Change a router rule for good | `global/CLAUDE.md` in your fork, then run the installer again. |
| Record a new tool | `~/.claude/TOOLKIT.md`. Add an entry with the same fields and a log line. |
| Change a skill | The skill in your fork's `global/skills/`, then run the installer with `--force`. Your old copy goes to backups. |
| Change the writing rules | See [11-writing-style.md](11-writing-style.md). |
| Change which skills go to the Claude app | `APP_SKILLS` in both installers and in `scripts/check-repo.py`. |

## Fork and publish your own version

1. Fork this repo and clone your fork.
2. Make your changes. Run `python3 scripts/check-repo.py` and `bash tests/test_install_config.sh`.
3. Put your personal words (name, handle, city, private project and client names) in `.privacy-denylist`, one per line. That file is git-ignored.
4. Run `scripts/privacy-scan.sh`. Fix every finding.
5. Update the clone URLs in `README.md`, `AGENTS.md` and `prompts/setup/` to your fork.
6. Push. The CI workflow runs the same checks on Linux, macOS and Windows.

## Update to a newer version

```bash
git -C ~/claude-orchestrator-stack pull --ff-only
bash ~/claude-orchestrator-stack/install/install.sh
```

The installer updates the router block, installs new skills, and leaves your changed copies alone unless you pass `--force`. Read `CHANGELOG.md` for what changed.

For a project that uses `adopt.py`, pull the repo and run the script again. It updates the block in `AGENTS.md`, adds new files, and lists each file it kept because yours differs. To take the new version of a kept file, move yours away first.

## Keep it lean

Every skill description loads into every session, and every plugin adds more. Remove what you do not use. Ten skills you reach for beat fifty you forgot about.
