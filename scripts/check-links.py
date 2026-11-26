#!/usr/bin/env python3
"""Checks that the links in this repo resolve. Needs network. Standard library plus git.

  python3 scripts/check-links.py            GitHub repo links must resolve. Other links warn only.
  python3 scripts/check-links.py --strict   Every link must resolve.

GitHub links are checked with `git ls-remote`, which works without an API token.
Other links get an HTTPS request. Some sites block automated requests, so those
failures are warnings unless --strict is set.
"""
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
URL_RE = re.compile(r"https?://[^\s)>\]\"'`|<*]+")
SKIP_DIRS = {".git", "node_modules", "dist", "__pycache__"}
SKIP_HOSTS = {"localhost", "127.0.0.1", "api.anthropic.com"}
GITHUB_NON_REPOS = {"apps", "orgs", "marketplace", "settings", "sponsors", "features"}


def collect_urls():
    urls = {}
    for folder, dirs, files in os.walk(ROOT):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for name in files:
            if not name.endswith((".md", ".json", ".sh", ".ps1", ".yml")):
                continue
            path = os.path.join(folder, name)
            with open(path, encoding="utf-8") as handle:
                for number, line in enumerate(handle, 1):
                    for url in URL_RE.findall(line):
                        url = url.rstrip(".,:")
                        urls.setdefault(url, "%s:%d" % (os.path.relpath(path, ROOT), number))
    return urls


def known_unreachable():
    with open(os.path.join(ROOT, "resources", "catalog.json"), encoding="utf-8") as handle:
        catalog = json.load(handle)
    return {t["url"] for t in catalog.get("tools", []) if t.get("status") == "unreachable"}


def github_repo(url):
    match = re.match(r"https://github\.com/([^/\s]+)/([^/\s#?]+)", url)
    if not match or match.group(1) in GITHUB_NON_REPOS:
        return None
    repo = match.group(2)
    if repo.endswith(".git"):
        repo = repo[:-4]
    return "%s/%s" % (match.group(1), repo)


def check_repo(repo):
    try:
        result = subprocess.run(
            ["git", "ls-remote", "https://github.com/%s" % repo, "HEAD"],
            capture_output=True, text=True, timeout=60,
            env=dict(os.environ, GIT_TERMINAL_PROMPT="0"),
        )
        return result.returncode == 0 and "HEAD" in result.stdout
    except (subprocess.TimeoutExpired, OSError):
        return False


def check_url(url):
    request = urllib.request.Request(url, headers={"User-Agent": "claude-orchestrator-stack-link-check"})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status < 400, str(response.status)
    except urllib.error.HTTPError as error:
        return False, str(error.code)
    except (urllib.error.URLError, OSError) as error:
        return False, str(error)


def main(argv):
    strict = "--strict" in argv
    skip = known_unreachable()
    urls = collect_urls()
    repos = {}
    others = {}
    for url, where in sorted(urls.items()):
        host = re.sub(r"^https?://", "", url).split("/")[0].split(":")[0]
        if url in skip or host in SKIP_HOSTS or host.endswith("example.com") or url.endswith(("-", "/photo")):
            continue
        repo = github_repo(url)
        if repo:
            repos.setdefault(repo, where)
        elif host not in ("github.com",):
            others[url] = where
    hard = []
    soft = []
    for repo, where in sorted(repos.items()):
        if not check_repo(repo):
            hard.append("github.com/%s (first seen at %s)" % (repo, where))
    for url, where in sorted(others.items()):
        ok, detail = check_url(url)
        if not ok:
            (hard if strict else soft).append("%s -> %s (first seen at %s)" % (url, detail, where))
    print("Checked %d GitHub repos and %d other links." % (len(repos), len(others)))
    for item in soft:
        print("WARN " + item)
    for item in hard:
        print("FAIL " + item)
    return 1 if hard else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
