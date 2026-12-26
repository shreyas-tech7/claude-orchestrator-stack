# Security policy

## Reporting a problem
If you find a security problem in this repo (for example, an installer step that could run untrusted code, or a skill that could leak data), please report it privately. Use GitHub's private vulnerability reporting from the Security tab when it is available. If it is not, open an issue that asks for a private contact, and leave the details out of the issue.

Please include the file, the steps to reproduce, and what an attacker could do.

## Scope
- In scope: the installers, the scripts, the skills, the subagents, the prompts and the templates in this repo.
- Out of scope: the third-party tools listed in `resources/repos.md`. Report those to their own maintainers.

## What this repo does to stay safe
- The installers back up before every change, replace a file only between the router markers or with `--force`, and support a dry run.
- Every third-party tool comes from its official source, and the docs explain how to vet new ones.
- CI runs a secret scan, shell lint, a PowerShell parse check, and the installer tests on Linux, macOS and Windows.
