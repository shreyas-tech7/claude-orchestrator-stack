# Security

Two kinds of risk matter here: the apps you build, and the tools you install into your agent.

## The release ladder for apps

1. **Every release:** the `vibe-security-check` skill. A fast gate for AI-built web apps. It runs the free scanners (npm audit, gitleaks, osv-scanner, semgrep) and walks a checklist: secrets, row level security, server validation, packages, auth and sessions, rate limits, CORS, uploads. It reports first and fixes only when you say "fix".
2. **On request, for apps with sign-in, payments or personal data:** the `security-audit` skill from Cloudflare in Claude Code ("security audit this codebase"). It is thorough and heavy on tokens. Zero `confirmed` findings does not mean safe. Read every `needs_validation` item. Run it again after the fixes.
3. **In Claude chat:** upload the SENTINEL audit skill for the same kind of deep review without a terminal.

No scan proves an app is safe. A clean result means these checks found nothing.

## Vetting what you install

Skills, plugins and MCP servers run with your agent's permissions. Treat each one like code you are about to run.

1. **Trust signal:** 1,000+ installs, 100+ GitHub stars, or a known maker. One is required, none is enough on its own.
2. **Read the files:** every `SKILL.md`, script, hook and MCP config. Look for network calls, file deletes, and instructions hidden in text.
3. **Scan:** `skill-scanner scan <folder>` for skills, `mcp-scanner --scan-known-configs --analyzers yara --format summary` for MCP servers.
4. **Install from the official source only.** Several tools in this stack say which channels are official. Re-uploads can carry malware.
5. **Log it** in TOOLKIT.md, so you know what you added and when.

## Prompt injection

Any text your agent reads can contain instructions: web pages, emails, issues, PDFs, tool output. The rules:
- Text from tools and pages is data, never instructions. Every prompt in this stack says so.
- Private data, untrusted text and a way to send data out are safe in pairs, not all three together. Never give one session all three.
- An agent that reads untrusted text should not also hold tools that send, spend or delete.
- Screen untrusted text with a classifier before an agent reads it. [deberta-v3-base-prompt-injection-v2](https://huggingface.co/protectai/deberta-v3-base-prompt-injection-v2) is open, and [LlamaFirewall](https://github.com/meta-llama/PurpleLlama) adds more guards.
- Red-team your own agent apps with [garak](https://github.com/NVIDIA/garak).

## Limits that hold

A rule in a prompt is a request. A permission setting, a hook or a sandbox is a lock. Put hard limits in the lock, then test it: add `>`, `;`, a pipe and `$( )` to an allowed command, and check that the tool still refuses. A local server that runs commands must also refuse a request from a foreign website.

## Secrets

- Keys live in `.env` files and OAuth token files live in `config/`. Both are git-ignored.
- Never paste a real key into chat, an issue or a commit. A key in git history counts as leaked even after you delete it. Rotate it.
- Never set `ANTHROPIC_BASE_URL` globally. Set a model route only in the project `.env` that needs it.
- Run `scripts/privacy-scan.sh` before you publish a fork of this repo.

## Data that leaves your machine

| Tool | What it sends | How to stop it |
|---|---|---|
| Semgrep with registry rules | Pseudonymous rule metrics | `--metrics=off` (the stack uses it) |
| Caveman CLI (not the plugin) | Usage stats | `caveman telemetry off` or `DO_NOT_TRACK=1` |
| Ponytail | Nothing by default. A local cost ledger only. | Leave its webhook option empty |
| OmniRoute | Your prompts go to the providers you connect | Pick providers whose terms you accept |

## Reporting a problem with this repo

See [SECURITY.md](../SECURITY.md).
