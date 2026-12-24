#!/usr/bin/env python3
"""Add the agent framework to a project, for any AI agent. Standard library only.

  python3 scripts/adopt.py <project> --dry-run
  python3 scripts/adopt.py <project> --agent codex --agent claude --skills

It writes a marked block into the project's AGENTS.md, copies framework/ to
docs/agent-framework/, and adds PROJECT_CONTEXT.md, DECISIONS.md and FOOTGUNS.md
when they are missing. It never replaces a file that you changed.
"""
import argparse
import os
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
BLOCK = REPO / "framework" / "agents-block.md"
START = re.compile(r"^<!-- AGENT-FRAMEWORK:START -->\s*$")
END = re.compile(r"^<!-- AGENT-FRAMEWORK:END -->\s*$")
# These agents need a file that points to AGENTS.md. The others read AGENTS.md by themselves.
POINTERS = {
    "claude": ("CLAUDE.md", "@AGENTS.md"),
    "gemini": ("GEMINI.md", "@./AGENTS.md"),
    "aider": (".aider.conf.yml", "read: AGENTS.md"),
}
NATIVE = ("codex", "cursor", "copilot", "opencode", "devin", "cline", "other")


class AdoptError(Exception):
    """The project needs a fix by hand. Nothing was written."""


def read(path):
    try:
        return path.read_bytes().decode("utf-8")
    except UnicodeDecodeError:
        raise AdoptError("%s is not UTF-8. Convert it, then run this again." % path)
    except OSError as error:
        raise AdoptError("Cannot read %s: %s" % (path, error))


def merge_block(old, block):
    """Replace the marked block in old, or append it. Text outside the markers stays the same."""
    newline = "\r\n" if "\r\n" in old else "\n"
    block = block.strip().replace("\n", newline)
    lines = old.splitlines(keepends=True)
    starts = [i for i, line in enumerate(lines) if START.match(line)]
    ends = [i for i, line in enumerate(lines) if END.match(line)]
    if not starts and not ends:
        gap = "" if not old else newline if old.endswith("\n") else newline * 2
        return old + gap + block + newline
    if len(starts) != 1 or len(ends) != 1 or starts[0] > ends[0]:
        raise AdoptError("AGENTS.md has broken AGENT-FRAMEWORK markers. Fix them by hand, then run this again.")
    return "".join(lines[:starts[0]]) + block + newline + "".join(lines[ends[0] + 1:])


def plan(project, agents, skills):
    """Return (changes, notes). changes is a list of (path, new text). Writes nothing."""
    changes, notes = [], []

    def add_if_missing(source, target):
        text = read(source).replace("\r\n", "\n")
        if not target.exists():
            changes.append((target, text))
        elif read(target).replace("\r\n", "\n") != text:
            notes.append("kept your %s" % target.relative_to(project).as_posix())

    agents_md = project / "AGENTS.md"
    old = read(agents_md) if agents_md.exists() else ""
    new = merge_block(old or "# AGENTS.md\n", read(BLOCK).replace("\r\n", "\n"))
    if new != old:
        changes.append((agents_md, new))

    framework = REPO / "framework"
    for source in sorted(framework.rglob("*.md")):
        if source != BLOCK:
            add_if_missing(source, project / "docs" / "agent-framework" / source.relative_to(framework))
    for name in ("DECISIONS.md", "FOOTGUNS.md"):
        if not (project / name).exists():
            add_if_missing(framework / "templates" / name, project / name)
    if not (project / "PROJECT_CONTEXT.md").exists():
        add_if_missing(REPO / "templates" / "PROJECT_CONTEXT.md", project / "PROJECT_CONTEXT.md")
        notes.append("fill in PROJECT_CONTEXT.md, or ask your agent to")

    for agent in agents:
        if agent not in POINTERS:
            continue
        name, line = POINTERS[agent]
        target = project / name
        if os.path.realpath(target) == os.path.realpath(agents_md):
            continue  # a link to AGENTS.md already does the job
        text = read(target) if target.exists() else ""
        if re.search(r"^\s*@(\./)?AGENTS\.md\s*$", text, re.M) or (agent == "aider" and "AGENTS.md" in text):
            continue
        if agent == "aider" and text:
            notes.append("add AGENTS.md to the read list in your .aider.conf.yml")
            continue
        newline = "\r\n" if "\r\n" in text else "\n"
        changes.append((target, line + newline + (newline + text if text else "")))
    if "claude" not in agents and (project / "CLAUDE.md").exists() and "@AGENTS.md" not in read(project / "CLAUDE.md"):
        notes.append("CLAUDE.md exists, so Claude Code will not read AGENTS.md. Add --agent claude if you use it")

    if skills:
        folders = [".agents/skills"] if set(agents) != {"claude"} else []
        if "claude" in agents:
            folders.append(".claude/skills")
        source_root = REPO / "global" / "skills"
        for folder in folders:
            for source in sorted(p for p in source_root.rglob("*") if p.is_file()):
                add_if_missing(source, project / folder / source.relative_to(source_root))
    return changes, notes


def main(argv=None):
    parser = argparse.ArgumentParser(description="Add the agent framework to a project, for any AI agent.")
    parser.add_argument("project", type=Path, help="folder of the project")
    parser.add_argument("--agent", action="append", default=[], choices=sorted(POINTERS) + sorted(NATIVE),
                        help="an agent you use. Repeat it for more than one")
    parser.add_argument("--skills", action="store_true", help="copy this repo's skills into the project")
    parser.add_argument("--dry-run", action="store_true", help="print the plan and change nothing")
    args = parser.parse_args(argv)
    project = args.project.expanduser().resolve()
    try:
        if not project.is_dir():
            raise AdoptError("%s is not a folder." % project)
        if project == REPO or REPO in project.parents:
            raise AdoptError("Pick your own project, not a folder inside this repo.")
        changes, notes = plan(project, args.agent, args.skills)
        for path, text in changes:
            print("%s %s" % ("would write" if args.dry_run else "write", path.relative_to(project).as_posix()))
            if not args.dry_run:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(text.encode("utf-8"))
    except (AdoptError, OSError) as error:
        print("error: %s" % error, file=sys.stderr)
        return 1
    if not changes:
        print("Already up to date.")
    for note in notes:
        print("note: " + note)
    return 0


if __name__ == "__main__":
    sys.exit(main())
