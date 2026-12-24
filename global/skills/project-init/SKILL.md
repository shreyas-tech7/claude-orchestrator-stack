---
name: project-init
description: Sets up a project for token-light work. Writes PROJECT_CONTEXT.md (under 80 lines), adds a pointer block to the project AGENTS.md, and builds the Graphify code map. Use when a project has no PROJECT_CONTEXT.md, when you start work on an old or unknown repo, or when the user types /project-init.
argument-hint: "[path]"
---

# Project init

Goal: the next session reads one short file and knows what this project is, how to run it, where things live, and what not to read.

## Rules
- Do not ask questions. Read the repo and decide. Mark each guess with "(assumed)".
- Keep PROJECT_CONTEXT.md under 80 lines. Facts only.
- If PROJECT_CONTEXT.md exists, update it in place. Keep every line a person wrote unless it is now false. Never delete a line under "Rules".
- Never put secrets, keys, tokens, customer names or personal data in the file.

## Steps
1. Work in the folder given by the user (`$ARGUMENTS` in Claude Code). With no folder, use the current folder.
2. Build the map. If `graphify` is installed, run `graphify update .` (free, local, no LLM). If it is not installed, add "Install Graphify: `uv tool install graphifyy`, then `graphify install`" to Manual steps and continue without the map.
3. If `graphify-out/GRAPH_REPORT.md` exists, read it. It names the main modules and how they connect.
4. Read the manifest files that exist: package.json, pnpm-workspace.yaml, pyproject.toml, requirements.txt, Cargo.toml, go.mod, composer.json, Gemfile, Dockerfile, docker-compose.yml, vercel.json, netlify.toml, supabase/config.toml, Makefile, justfile and `.github/workflows/*.yml`. Read README.md. Do not read lockfiles in full.
5. Find the real commands for install, dev, test, build and deploy. Take them from scripts and CI files, not from guesses.
6. Write PROJECT_CONTEXT.md with the template below.
7. Add this block to the project's AGENTS.md. Create the file if it does not exist. If the markers exist, replace the text between them.

   ```text
   <!-- PROJECT-CONTEXT:START -->
   Read PROJECT_CONTEXT.md first. For code layout, read graphify-out/GRAPH_REPORT.md or run `graphify query "<question>"` before you open files, when the map exists. Do not read the folders listed under "Do not read".
   <!-- PROJECT-CONTEXT:END -->
   ```

   Skip the block when AGENTS.md already tells the reader to open PROJECT_CONTEXT.md. If the project's CLAUDE.md has an old copy of the block, remove that copy.
   In Claude Code, make sure CLAUDE.md has the line `@AGENTS.md`. In Gemini CLI, make sure GEMINI.md has the line `@./AGENTS.md`. Keep all other text in those files.

8. Add `graphify-out/` to .gitignore if it is not there. The map rebuilds for free with `graphify update .`.
9. Report the paths you wrote, the line count of PROJECT_CONTEXT.md, and the Manual steps.

## Template

```markdown
# PROJECT_CONTEXT

## What it is
One or two sentences. Who uses it and for what.

## Status
Working, in progress or broken. What works today. What is next.

## Stack
Language, framework and version, database, auth, hosting.

## Commands
- Install: `...`
- Dev: `...`
- Test: `...`
- Build: `...`
- Deploy: `...` (a manual step when it needs a sign-in)

## Layout
- `src/...`: what lives here

## Map
Graphify report: `graphify-out/GRAPH_REPORT.md`. Rebuild: `graphify update .`. Ask: `graphify query "<question>"`.

## Rules
- Rules every session must follow here, for example "RLS on every table" or "never edit generated files".

## Skills that fit
- Skills and subagents that suit this project, and when to use them.

## Do not read
node_modules/, dist/, build/, .next/, .vercel/, coverage/, graphify-out/cache/, lockfiles, vendored and generated folders.
```
