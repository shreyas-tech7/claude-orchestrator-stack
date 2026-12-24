# Contributing

Thanks for helping. Small, focused changes are the easiest to review.

## Suggest a tool
Open an issue with:
- the repo link and its license,
- one line on when you reach for it,
- the install command and a command that checks it,
- which trust signal it has: 1,000+ installs, 100+ GitHub stars, or a known maker,
- what it costs, and whether it sends any data off the machine.

A tool joins the installer only when it is free, needs no key to install, and works on macOS, Linux and Windows. Everything else goes in the catalog as an extra.

## Add an agent
Link the tool's own docs for its instruction file and skill folder. Add a row to `docs/14-any-agent.md`, and add its name to `scripts/adopt.py` with a test when it needs a pointer file. Keep `framework/` free of vendor names.

## Change something
1. Fork the repo and make a branch.
2. Follow Part C of [AGENTS.md](AGENTS.md). It lists every check.
3. Keep `install.sh` and `install.ps1` in step.
4. Edit `resources/catalog.json`, then regenerate `resources/repos.md`.
5. Add a line to `CHANGELOG.md`.
6. Open a pull request that says what changed and how you tested it.

## Style
Plain words, active voice, short sentences. No em dashes and no semicolons in prose. `python3 scripts/check-repo.py` checks this for you.

## Never include
Personal data, real keys, client names, or text copied from paid or downloadable materials you do not have the rights to share.
