import io
import json
import os
import sys
import unittest
from contextlib import redirect_stdout
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import llm  # noqa: E402


class GateTests(unittest.TestCase):
    def test_metered_endpoint_is_blocked_by_default(self):
        with self.assertRaises(llm.PaidEndpointBlocked):
            llm.build_request("hi", env={})

    def test_local_route_is_allowed(self):
        url, _, _, allowed = llm.build_request("hi", env={"ANTHROPIC_BASE_URL": "http://localhost:20128"})
        self.assertTrue(allowed)
        self.assertEqual(url, "http://localhost:20128/v1/messages")

    def test_allow_paid_opens_the_gate(self):
        url, _, _, allowed = llm.build_request("hi", env={"ALLOW_PAID": "1"})
        self.assertTrue(allowed)
        self.assertTrue(url.startswith("https://api.anthropic.com"))

    def test_allow_paid_must_be_exactly_one(self):
        with self.assertRaises(llm.PaidEndpointBlocked):
            llm.build_request("hi", env={"ALLOW_PAID": "yes"})

    def test_lookalike_host_is_not_free(self):
        with self.assertRaises(llm.PaidEndpointBlocked):
            llm.build_request("hi", env={"ANTHROPIC_BASE_URL": "https://localhost.example.com"})


class RequestTests(unittest.TestCase):
    def test_tier_model_comes_from_env(self):
        env = {"ANTHROPIC_BASE_URL": "http://127.0.0.1:20128", "LLM_MODEL_FAST": "auto"}
        _, _, body, _ = llm.build_request("hi", tier="fast", env=env)
        self.assertEqual(body["model"], "auto")

    def test_default_model_per_tier(self):
        env = {"ANTHROPIC_BASE_URL": "http://localhost:20128"}
        _, _, body, _ = llm.build_request("hi", tier="smart", env=env)
        self.assertEqual(body["model"], llm.DEFAULT_MODELS["smart"])

    def test_unknown_tier_raises(self):
        with self.assertRaises(ValueError):
            llm.build_request("hi", tier="huge", env={"ALLOW_PAID": "1"})

    def test_complete_joins_text_parts(self):
        payload = {"content": [{"type": "text", "text": "Hello "}, {"type": "tool_use"}, {"type": "text", "text": "there"}]}
        fake = mock.MagicMock()
        fake.__enter__.return_value = io.BytesIO(json.dumps(payload).encode("utf-8"))
        env = {"ANTHROPIC_BASE_URL": "http://localhost:20128", "ANTHROPIC_API_KEY": "test"}
        with mock.patch("urllib.request.urlopen", return_value=fake) as opened:
            text = llm.complete("hi", env=env)
        self.assertEqual(text, "Hello there")
        sent = opened.call_args[0][0]
        self.assertEqual(sent.get_full_url(), "http://localhost:20128/v1/messages")


class OpenAICompatibleTests(unittest.TestCase):
    LOCAL = {"LLM_API": "openai", "OPENAI_BASE_URL": "http://localhost:11434/v1/", "LLM_MODEL_BALANCED": "m"}

    def test_local_request(self):
        url, headers, body, allowed = llm.build_request("hi", env=self.LOCAL)
        self.assertTrue(allowed)
        self.assertEqual(url, "http://localhost:11434/v1/chat/completions")
        self.assertNotIn("authorization", headers)
        self.assertEqual((body["model"], body["max_tokens"]), ("m", 1024))

    def test_hosted_endpoint_needs_allow_paid(self):
        env = {"LLM_API": "openai", "LLM_MODEL_BALANCED": "m", "OPENAI_API_KEY": "k"}
        with self.assertRaises(llm.PaidEndpointBlocked):
            llm.build_request("hi", env=env)
        _, headers, body, _ = llm.build_request("hi", env=dict(env, ALLOW_PAID="1"))
        self.assertEqual(headers["authorization"], "Bearer k")
        self.assertIn("max_completion_tokens", body)

    def test_missing_model_and_unknown_api_raise(self):
        for env in (dict(self.LOCAL, LLM_MODEL_BALANCED=""), {"LLM_API": "other"}):
            with self.assertRaises(ValueError):
                llm.build_request("hi", env=env)

    def test_complete_reads_choices(self):
        fake = mock.MagicMock()
        fake.__enter__.return_value = io.BytesIO(b'{"choices": [{"message": {"content": "Hello"}}]}')
        with mock.patch("urllib.request.urlopen", return_value=fake):
            self.assertEqual(llm.complete("hi", env=self.LOCAL), "Hello")

    def test_dry_run_hides_the_key(self):
        out = io.StringIO()
        with mock.patch.dict(os.environ, dict(self.LOCAL, OPENAI_API_KEY="secret-value"), clear=True), redirect_stdout(out):
            self.assertEqual(llm.main(["--dry-run", "hi"]), 0)
        self.assertNotIn("secret-value", out.getvalue())


class CliTests(unittest.TestCase):
    def test_dry_run_hides_the_key_and_sends_nothing(self):
        env = {"ANTHROPIC_API_KEY": "secret-value", "ANTHROPIC_BASE_URL": "https://api.anthropic.com"}
        out = io.StringIO()
        with mock.patch.dict(os.environ, env, clear=True), mock.patch("urllib.request.urlopen") as opened, redirect_stdout(out):
            code = llm.main(["--dry-run", "hi"])
        self.assertEqual(code, 0)
        opened.assert_not_called()
        printed = json.loads(out.getvalue())
        self.assertFalse(printed["would_send"])
        self.assertNotIn("secret-value", out.getvalue())

    def test_blocked_run_exits_2(self):
        with mock.patch.dict(os.environ, {}, clear=True), mock.patch("urllib.request.urlopen") as opened:
            code = llm.main(["hi"])
        self.assertEqual(code, 2)
        opened.assert_not_called()


if __name__ == "__main__":
    unittest.main()
