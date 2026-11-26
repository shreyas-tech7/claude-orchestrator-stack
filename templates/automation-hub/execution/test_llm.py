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
