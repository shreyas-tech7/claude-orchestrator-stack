#!/usr/bin/env python3
"""Minimal model client for automation-hub scripts, standard library only.

Reads the model for each tier from LLM_MODEL_SMART, LLM_MODEL_BALANCED and
LLM_MODEL_FAST. LLM_API picks the format:
  anthropic (default)  ANTHROPIC_BASE_URL and ANTHROPIC_API_KEY
  openai               OPENAI_BASE_URL and OPENAI_API_KEY, for OpenAI and any compatible
                       server (Ollama, LM Studio, llama.cpp, vLLM, most gateways)
It refuses a metered endpoint unless ALLOW_PAID=1, so a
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

DEFAULT_BASES = {"anthropic": "https://api.anthropic.com", "openai": "https://api.openai.com/v1"}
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
    """A local route (a model server or OmniRoute on this machine) counts as free. Everything else is metered."""
    return (urlparse(base_url).hostname or "") in LOCAL_HOSTS


def build_request(prompt, tier="balanced", max_tokens=1024, env=None, enforce_gate=True):
    env = os.environ if env is None else env
    if tier not in DEFAULT_MODELS:
        raise ValueError("unknown tier: %s (use smart, balanced or fast)" % tier)
    api = env.get("LLM_API") or "anthropic"
    if api not in DEFAULT_BASES:
        raise ValueError("unknown LLM_API: %s (use anthropic or openai)" % api)
    base_var = api.upper() + "_BASE_URL"
    base = (env.get(base_var) or DEFAULT_BASES[api]).rstrip("/")
    allowed = is_free_endpoint(base) or env.get("ALLOW_PAID") == "1"
    if enforce_gate and not allowed:
        raise PaidEndpointBlocked(
            "%s is a metered endpoint. Set ALLOW_PAID=1 for this run, or point "
            "%s at a local free route." % (base, base_var)
        )
    model_var = "LLM_MODEL_%s" % tier.upper()
    messages = [{"role": "user", "content": prompt}]
    if api == "openai":
        if not env.get(model_var):
            raise ValueError("set %s when LLM_API=openai" % model_var)
        # OpenAI's newer models reject max_tokens. Many compatible servers only know max_tokens.
        limit = "max_completion_tokens" if urlparse(base).hostname == "api.openai.com" else "max_tokens"
        headers = {"content-type": "application/json"}
        if env.get("OPENAI_API_KEY"):
            headers["authorization"] = "Bearer " + env["OPENAI_API_KEY"]
        return base + "/chat/completions", headers, {"model": env[model_var], limit: max_tokens, "messages": messages}, allowed
    model = env.get(model_var, DEFAULT_MODELS[tier])
    body = {
        "model": model,
        "max_tokens": max_tokens,
        "messages": messages,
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
    if "choices" in data:
        return data["choices"][0]["message"].get("content") or ""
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
            for name in ("x-api-key", "authorization"):
                if name in headers:
                    headers[name] = "<set, hidden>" if headers[name] else "<not set>"
            print(json.dumps({"url": url, "would_send": allowed, "headers": headers, "body": body}, indent=2))
            return 0
        print(complete(args.prompt, args.tier, args.max_tokens))
        return 0
    except PaidEndpointBlocked as error:
        print("blocked: %s" % error, file=sys.stderr)
        return 2
    except ValueError as error:
        print("config problem: %s" % error, file=sys.stderr)
        return 1
    except urllib.error.URLError as error:
        print("request failed: %s" % error, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
