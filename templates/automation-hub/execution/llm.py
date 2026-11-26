#!/usr/bin/env python3
"""Minimal model client for automation-hub scripts, standard library only.

Reads the model for each tier from LLM_MODEL_SMART, LLM_MODEL_BALANCED and
LLM_MODEL_FAST, the endpoint from ANTHROPIC_BASE_URL and the key from
ANTHROPIC_API_KEY. It refuses a metered endpoint unless ALLOW_PAID=1, so a
script can never spend money by accident.

Usage:
  python3 execution/llm.py "Write one line about X"     # balanced tier
  python3 execution/llm.py --tier fast "..."
  python3 execution/llm.py --dry-run "..."              # print the request, send nothing
"""
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
from urllib.parse import urlparse

DEFAULT_BASE = "https://api.anthropic.com"
DEFAULT_MODELS = {
    "smart": "claude-opus-5-5",
    "balanced": "claude-sonnet-5-5",
    "fast": "claude-haiku-5-5",
}
LOCAL_HOSTS = {"localhost", "127.0.0.1", "::1"}


class PaidEndpointBlocked(RuntimeError):
    """Raised when a request would go to a metered endpoint without ALLOW_PAID=1."""


def load_dotenv(path=".env"):
    """Load KEY=VALUE lines into the environment without overriding values that are already set."""
    if not os.path.isfile(path):
        return
    with open(path, encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))


def is_free_endpoint(base_url):
    """A local route (OmniRoute on this machine) counts as free. Everything else is metered."""
    return (urlparse(base_url).hostname or "") in LOCAL_HOSTS


def build_request(prompt, tier="balanced", max_tokens=1024, env=None, enforce_gate=True):
    env = os.environ if env is None else env
    if tier not in DEFAULT_MODELS:
        raise ValueError("unknown tier: %s (use smart, balanced or fast)" % tier)
    base = env.get("ANTHROPIC_BASE_URL", DEFAULT_BASE).rstrip("/")
    allowed = is_free_endpoint(base) or env.get("ALLOW_PAID") == "1"
    if enforce_gate and not allowed:
        raise PaidEndpointBlocked(
            "%s is a metered endpoint. Set ALLOW_PAID=1 for this run, or point "
            "ANTHROPIC_BASE_URL at a local free route such as OmniRoute." % base
        )
    model = env.get("LLM_MODEL_%s" % tier.upper(), DEFAULT_MODELS[tier])
    body = {
        "model": model,
        "max_tokens": max_tokens,
        "messages": [{"role": "user", "content": prompt}],
    }
    headers = {
        "content-type": "application/json",
        "anthropic-version": "2023-06-01",
        "x-api-key": env.get("ANTHROPIC_API_KEY", ""),
    }
    return base + "/v1/messages", headers, body, allowed


def complete(prompt, tier="balanced", max_tokens=1024, timeout=120, env=None):
    url, headers, body, _ = build_request(prompt, tier, max_tokens, env=env)
    request = urllib.request.Request(
        url, data=json.dumps(body).encode("utf-8"), headers=headers, method="POST"
    )
    with urllib.request.urlopen(request, timeout=timeout) as response:
        data = json.load(response)
    parts = data.get("content", [])
    return "".join(p.get("text", "") for p in parts if p.get("type") == "text")


def main(argv=None):
    parser = argparse.ArgumentParser(description="Call a model through the hub's free-first gate.")
    parser.add_argument("prompt")
    parser.add_argument("--tier", default="balanced", choices=sorted(DEFAULT_MODELS))
    parser.add_argument("--max-tokens", type=int, default=1024)
    parser.add_argument("--dry-run", action="store_true", help="print the request and send nothing")
    args = parser.parse_args(argv)
    load_dotenv()
    try:
        if args.dry_run:
            url, headers, body, allowed = build_request(
                args.prompt, args.tier, args.max_tokens, enforce_gate=False
            )
            headers["x-api-key"] = "<set, hidden>" if headers["x-api-key"] else "<not set>"
            print(json.dumps({"url": url, "would_send": allowed, "headers": headers, "body": body}, indent=2))
            return 0
        print(complete(args.prompt, args.tier, args.max_tokens))
        return 0
    except PaidEndpointBlocked as error:
        print("blocked: %s" % error, file=sys.stderr)
        return 2
    except urllib.error.URLError as error:
        print("request failed: %s" % error, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
