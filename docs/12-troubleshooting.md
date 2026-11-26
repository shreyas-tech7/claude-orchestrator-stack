# Troubleshooting

Start with the setup report (`~/.claude/STACK-SETUP-REPORT.md`) and the install log (`~/.claude/stack-install.log`). Then run the verify script.

## Installer problems

| Symptom | Fix |
|---|---|
| `claude: command not found` | Install Claude Code: `curl -fsSL https://claude.ai/install.sh \| bash` on macOS, Linux and WSL, or `irm https://claude.ai/install.ps1 \| iex` in PowerShell. Open a new terminal. |
| Superpowers fails from all three sources | Run `claude plugin marketplace list` to see your marketplace names. Older Claude Code versions name the built-in one differently. Then `claude plugin install superpowers@<that name> -y`. |
| A skill lands in `.agents/skills` instead of `.claude/skills` | The skills CLI needs `-a claude-code`. The installer passes it. Add it when you install by hand. |
| `graphify: command not found` after install | Run `uv tool update-shell`, then open a new terminal. |
| `npm install -g` fails with EACCES | Your npm global folder needs admin rights. Follow npm's guide for EACCES errors, or use a Node version manager. |
| OmniRoute skipped | It needs Node 22.22 or newer in the 22 line, or Node 24 or newer. Check with `node -v`. |
| `rtk gain` says command not found, or shows something else | A different project named rtk exists on crates.io. Remove it and install from rtk-ai/rtk. |
| "found 2 start and 1 end markers" | Your `~/.claude/CLAUDE.md` has a broken router block. Delete the extra marker line by hand, then run the installer again. |
| `TOOLKIT.md.new` appeared | Your registry has local changes, so the installer kept it. Compare the two files and copy over what you want. |

## Windows

| Symptom | Fix |
|---|---|
| "running scripts is disabled on this system" | Start the installer with `powershell -ExecutionPolicy Bypass -File .\install\install.ps1`. That changes the policy for this one run only. |
| `npx.ps1` cannot be loaded | The installer calls `npx.cmd` directly to avoid this. In your own shell, type `npx.cmd`. |
| An MCP server does not connect | Windows needs `cmd /c` before `npx` in the server command. The installer adds it. |
| rtk did not install | winget asks you to accept its terms the first time. Run `winget install rtk-ai.rtk` yourself, then `rtk init -g`. |

## Claude Code behavior

| Symptom | Fix |
|---|---|
| Claude asks questions anyway | Put "Do not ask questions. Do not stop without the deliverable." in the prompt. Superpowers asks by design, so tell it to write assumptions into the plan. |
| Replies are too terse in docs | Caveman is on. Run `/caveman off` before writing docs, prompts or public text. |
| The session reads too many files | Run `/project-init` in the project, and fill in "Do not read" in PROJECT_CONTEXT.md. |
| Context runs out on long jobs | `/notes` then `/clear` between tasks, or `/compact` within one task. |

## Uninstall

Nothing here is hard to remove:

1. Delete the block between the `TOOLKIT-ROUTER` markers in `~/.claude/CLAUDE.md` (keep your own rules).
2. Delete `~/.claude/TOOLKIT.md`, the three files in `~/.claude/agents/` and the skill folders this stack added in `~/.claude/skills/`.
3. Remove plugins: `claude plugin uninstall superpowers@anthropic-plugin-directory`, `claude plugin uninstall ponytail@ponytail`, `claude plugin uninstall caveman@caveman`.
4. Remove MCP servers: `claude mcp remove chrome-devtools -s user` and `claude mcp remove playwright -s user`.
5. Remove tools: `uv tool uninstall graphifyy`, `npm uninstall -g omniroute`, and the scanners with `uv tool uninstall <name>`.

Backups of anything the installer changed are in `~/.claude/backups/`.
