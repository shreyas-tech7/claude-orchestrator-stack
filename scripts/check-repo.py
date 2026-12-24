#!/usr/bin/env python3
"""Repo checks that need no network. Standard library only.

  python3 scripts/check-repo.py                 run every check
  python3 scripts/check-repo.py --write-repos   rebuild resources/repos.md from resources/catalog.json

Checks:
  1. Style: no em dashes, en dashes, semicolons or spaced hyphens in prose, and no banned filler words.
     Code blocks, inline code and URLs are skipped.
  2. Skills and agents: valid frontmatter. Skills packaged for the Claude app use only upload-safe keys.
  3. Catalog: valid JSON, required fields, unique ids.
  4. resources/repos.md matches the catalog.
  5. Links between files in this repo point to something that exists.
"""
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_DIRS = {".git", "node_modules", "dist", "__pycache__", ".venv"}
BANNED = ["it is important to note", "delve", "testament", "pivotal", "seamless", "synergy", "leverage"]
EXEMPT_MARKERS = ("buzzword", "filler", "banned", "before:")
APP_SKILLS = ["prompt-builder", "ambition", "vibe-security-check", "cinematic-site-builder",
              "autoresearch-loop", "fable-playbook", "meeting-notes", "content-repurposer", "invoice-extractor"]
UPLOAD_KEYS = {"name", "description", "license", "allowed-tools", "metadata", "compatibility"}
CATALOG = os.path.join(ROOT, "resources", "catalog.json")
REPOS_MD = os.path.join(ROOT, "resources", "repos.md")
REQUIRED_TOOL_FIELDS = ["id", "name", "kind", "profile", "url", "license", "use_when", "install", "cost"]
PROFILES = {"core", "full", "extra"}


def files_with(ext):
    for folder, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in sorted(files):
            if name.endswith(ext):
                yield os.path.join(folder, name)


def rel(path):
    return os.path.relpath(path, ROOT).replace(os.sep, "/")


def prose_lines(text):
    """Yield (line number, prose text) with fenced code, inline code and URLs removed."""
    fence = None
    for number, line in enumerate(text.splitlines(), 1):
        stripped = line.strip()
        match = re.match(r"^(`{3,}|~{3,})", stripped)
        if match:
            marker = match.group(1)[0]
            if fence is None:
                fence = marker
            elif fence == marker:
                fence = None
            continue
        if fence is not None:
            continue
        clean = re.sub(r"`+[^`]*`+", "", line)
        clean = re.sub(r"https?://[^\s)>\]]+", "", clean)
        yield number, clean


def check_style():
    errors = []
    for path in files_with(".md"):
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        for number, line in prose_lines(text):
            where = "%s:%d" % (rel(path), number)
            if "\u2014" in line or "\u2013" in line:
                errors.append(where + " has an em or en dash")
            if ";" in line and not re.search(r"&[a-z]+;|&#\d+;", line):
                errors.append(where + " has a semicolon")
            body = re.sub(r"^\s*(?:[-*+]|\d+\.)\s+", "", line)
            if re.search(r"\S - \S", body):
                errors.append(where + " has a spaced hyphen used as a dash")
            lower = line.lower()
            if not any(marker in lower for marker in EXEMPT_MARKERS):
                for word in BANNED:
                    if re.search(r"\b" + re.escape(word) + r"\b", lower):
                        errors.append("%s uses the filler word '%s'" % (where, word))
    return errors


def check_local_links():
    errors = []
    for path in files_with(".md"):
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        for number, line in prose_lines(text):
            for target in re.findall(r"\]\(([^)\s#]+)", line):
                if ":" not in target and not os.path.exists(os.path.join(os.path.dirname(path), target)):
                    errors.append("%s:%d links to a missing file: %s" % (rel(path), number, target))
    return errors


def read_frontmatter(path):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end < 0:
        return None
    data = {}
    for line in text[4:end].splitlines():
        if not line.strip() or line.startswith(" ") or ":" not in line:
            continue
        key, value = line.split(":", 1)
        value = value.strip()
        if value.startswith('"') and value.endswith('"'):
            value = json.loads(value)
        elif value.startswith("'") and value.endswith("'"):
            value = value[1:-1]
        data[key.strip()] = value
    return data


def check_frontmatter():
    errors = []
    skill_files = [p for p in files_with("SKILL.md")]
    for path in skill_files:
        where = rel(path)
        meta = read_frontmatter(path)
        if meta is None:
            errors.append(where + " has no frontmatter")
            continue
        name = meta.get("name", "")
        description = meta.get("description", "")
        folder = os.path.basename(os.path.dirname(path))
        if not re.match(r"^[a-z0-9]+(-[a-z0-9]+)*$", name) or len(name) > 64:
            errors.append(where + " name must be kebab-case and 64 characters or fewer")
        if "claude" in name or "anthropic" in name:
            errors.append(where + " name must not contain 'claude' or 'anthropic'")
        if not description:
            errors.append(where + " needs a description")
        if len(description) > 1024:
            errors.append(where + " description is longer than 1024 characters")
        if "<" in description or ">" in description:
            errors.append(where + " description must not contain angle brackets")
        if folder != "_template" and name != folder:
            errors.append("%s name '%s' does not match its folder '%s'" % (where, name, folder))
        if folder in APP_SKILLS and where.startswith("global/skills/"):
            extra = set(meta) - UPLOAD_KEYS
            if extra:
                errors.append("%s is packaged for the Claude app but has keys the upload rejects: %s" % (where, ", ".join(sorted(extra))))
    for name in APP_SKILLS:
        if not os.path.isfile(os.path.join(ROOT, "global", "skills", name, "SKILL.md")):
            errors.append("app skill %s is listed but global/skills/%s/SKILL.md is missing" % (name, name))
    agents_dir = os.path.join(ROOT, "global", "agents")
    for name in sorted(os.listdir(agents_dir)):
        path = os.path.join(agents_dir, name)
        meta = read_frontmatter(path) or {}
        if meta.get("name") != name[:-3]:
            errors.append(rel(path) + " name must match the file name")
        if not meta.get("description"):
            errors.append(rel(path) + " needs a description")
    return errors


def load_catalog():
    with open(CATALOG, encoding="utf-8") as handle:
        return json.load(handle)


def check_catalog(catalog):
    errors = []
    seen = set()
    for tool in catalog.get("tools", []):
        tid = tool.get("id", "?")
        for field in REQUIRED_TOOL_FIELDS:
            if field not in tool:
                errors.append("catalog: %s is missing '%s'" % (tid, field))
        if tid in seen:
            errors.append("catalog: duplicate id %s" % tid)
        seen.add(tid)
        if tool.get("profile") not in PROFILES:
            errors.append("catalog: %s has an unknown profile" % tid)
        if not str(tool.get("url", "")).startswith("https://"):
            errors.append("catalog: %s url must start with https://" % tid)
    return errors


GROUPS = [
    ("Plugins", {"plugin"}),
    ("Skills", {"skill", "skills"}),
    ("Command-line tools", {"cli", "prerequisite"}),
    ("MCP servers", {"mcp"}),
    ("Security scanners", {"scanner"}),
    ("Safety guards for agents", {"guard"}),
    ("Agents, automation and routing", {"runtime", "improver", "workflow", "tunnel", "router", "harness"}),
    ("Research and publishing", {"crawler", "search", "scheduler", "connector"}),
    ("Lists, patterns and references", {"list", "pattern", "reference"}),
]


def cell(text):
    return str(text).replace("|", "\\|").replace("\n", " ")


def render_install(install):
    if not install:
        return ""
    labels = {"any": "", "macos_linux": "macOS and Linux: ", "windows": "Windows: ", "linux": "Linux: ",
              "macos": "macOS: ", "docker": "Docker: ", "npx": "npx: ", "go": "Go: "}
    parts = []
    for key, value in install.items():
        command_like = any(value.startswith(p) for p in ("claude ", "npx ", "npm ", "uv ", "pip ", "brew ", "curl ", "iex ", "docker ", "go ", "winget ", "powershell "))
        shown = "`%s`" % cell(value) if command_like else cell(value)
        parts.append(labels.get(key, key + ": ") + shown)
    return "<br>".join(parts)


def render_repos_md(catalog):
    lines = [
        "# Repos and resources",
        "",
        "Every tool and resource this stack uses or recommends, checked on %s. This file is built from `catalog.json` by `python3 scripts/check-repo.py --write-repos`. Edit the JSON, not this file." % catalog.get("checked", ""),
        "",
        "Profiles: **core** installs by default. **full** adds more. **extra** is never installed by a script.",
        "",
    ]
    tools = catalog.get("tools", [])
    placed = set()
    for title, kinds in GROUPS:
        group = [t for t in tools if t.get("kind") in kinds]
        if not group:
            continue
        lines += ["## " + title, "", "| Name | Profile | License | Use when | Install | Cost |", "|---|---|---|---|---|---|"]
        for t in group:
            placed.add(t["id"])
            if t.get("status") == "unreachable":
                name = "%s (unreachable on %s)" % (cell(t["name"]), catalog.get("checked", ""))
            else:
                name = "[%s](%s)" % (cell(t["name"]), t["url"])
            lines.append("| %s | %s | %s | %s | %s | %s |" % (
                name, t["profile"], cell(t["license"]), cell(t["use_when"]), render_install(t.get("install", {})), cell(t["cost"])))
        lines.append("")
    leftovers = [t["id"] for t in tools if t["id"] not in placed]
    if leftovers:
        raise SystemExit("catalog kinds with no group: " + ", ".join(leftovers))
    return "\n".join(lines).rstrip() + "\n"


def main(argv):
    catalog = load_catalog()
    if "--write-repos" in argv:
        with open(REPOS_MD, "w", encoding="utf-8", newline="\n") as handle:
            handle.write(render_repos_md(catalog))
        print("wrote " + rel(REPOS_MD))
        return 0
    errors = []
    errors += check_style()
    errors += check_local_links()
    errors += check_frontmatter()
    errors += check_catalog(catalog)
    expected = render_repos_md(catalog)
    current = open(REPOS_MD, encoding="utf-8").read() if os.path.isfile(REPOS_MD) else ""
    if current != expected:
        errors.append("resources/repos.md is out of date. Run: python3 scripts/check-repo.py --write-repos")
    for error in errors:
        print("FAIL " + error)
    print("%d problem(s) found" % len(errors))
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
