"""Tests for scripts/adopt.py. Run: python3 -m unittest discover -s tests -p "test_*.py" """
import contextlib
import io
import re
import sys
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "scripts"))
import adopt  # noqa: E402


class AdoptTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.project = Path(temp.name).resolve()

    def run_adopt(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            code = adopt.main([str(self.project), *args])
        return code, out.getvalue()

    def snapshot(self):
        return {p.relative_to(self.project).as_posix(): p.read_bytes() for p in self.project.rglob("*") if p.is_file()}

    def test_fresh_project_and_second_run(self):
        self.assertEqual(self.run_adopt("--agent", "codex", "--skills")[0], 0)
        files = self.snapshot()
        for name in ("AGENTS.md", "PROJECT_CONTEXT.md", "DECISIONS.md", "FOOTGUNS.md",
                     "docs/agent-framework/README.md", ".agents/skills/project-init/SKILL.md"):
            self.assertIn(name, files)
        self.assertNotIn("CLAUDE.md", files)
        self.assertIn("up to date", self.run_adopt("--agent", "codex", "--skills")[1])
        self.assertEqual(files, self.snapshot())

    def test_dry_run_writes_nothing(self):
        self.assertEqual(self.run_adopt("--agent", "claude", "--skills", "--dry-run")[0], 0)
        self.assertEqual(self.snapshot(), {})

    def test_user_files_are_kept(self):
        (self.project / "AGENTS.md").write_bytes(b"# Mine\r\nUse tabs.\r\n")
        (self.project / "DECISIONS.md").write_text("my log", encoding="utf-8")
        self.run_adopt()
        text = (self.project / "AGENTS.md").read_bytes()
        self.assertTrue(text.startswith(b"# Mine\r\nUse tabs.\r\n"))
        self.assertEqual(text.count(b"\n"), text.count(b"\r\n"))
        self.assertEqual((self.project / "DECISIONS.md").read_text(encoding="utf-8"), "my log")

    def test_changed_framework_file_is_kept(self):
        self.run_adopt()
        page = self.project / "docs" / "agent-framework" / "roles.md"
        page.write_text("my roles", encoding="utf-8")
        self.assertIn("kept your docs/agent-framework/roles.md", self.run_adopt()[1])
        self.assertEqual(page.read_text(encoding="utf-8"), "my roles")

    def test_old_block_is_replaced_in_place(self):
        path = self.project / "AGENTS.md"
        path.write_text("TOP\n<!-- AGENT-FRAMEWORK:START -->\nold\n<!-- AGENT-FRAMEWORK:END -->\nBOTTOM\n", encoding="utf-8")
        self.run_adopt()
        text = path.read_text(encoding="utf-8")
        self.assertTrue(text.startswith("TOP\n<!--") and text.endswith("-->\nBOTTOM\n"))
        self.assertNotIn("\nold\n", text)

    def test_bad_input_changes_nothing(self):
        for bad in (b"<!-- AGENT-FRAMEWORK:START -->\nno end\n", "utf-16 text".encode("utf-16")):
            (self.project / "AGENTS.md").write_bytes(bad)
            self.assertEqual(self.run_adopt("--agent", "claude")[0], 1)
            self.assertEqual(self.snapshot(), {"AGENTS.md": bad})

    def test_pointer_files(self):
        (self.project / "CLAUDE.md").write_text("Use tabs.\n", encoding="utf-8")
        self.assertIn("Add --agent claude", self.run_adopt()[1])
        self.run_adopt("--agent", "claude", "--agent", "gemini", "--agent", "aider")
        self.assertEqual((self.project / "CLAUDE.md").read_text(encoding="utf-8"), "@AGENTS.md\n\nUse tabs.\n")
        self.assertEqual((self.project / "GEMINI.md").read_text(encoding="utf-8"), "@./AGENTS.md\n")
        self.assertEqual((self.project / ".aider.conf.yml").read_text(encoding="utf-8"), "read: AGENTS.md\n")

    def test_existing_aider_config_is_not_edited(self):
        config = self.project / ".aider.conf.yml"
        config.write_text("read: OTHER.md\n", encoding="utf-8")
        self.assertIn(".aider.conf.yml", self.run_adopt("--agent", "aider")[1])
        self.assertEqual(config.read_text(encoding="utf-8"), "read: OTHER.md\n")

    def test_skill_folders_match_the_agents(self):
        self.run_adopt("--agent", "claude", "--skills")
        self.assertTrue((self.project / ".claude/skills/notes/SKILL.md").is_file())
        self.assertFalse((self.project / ".agents").exists())

    def test_links_work_after_the_copy(self):
        self.run_adopt()
        for page in (self.project / "docs").rglob("*.md"):
            for link in re.findall(r"\]\((?!https?:|#)([^)#]+)", page.read_text(encoding="utf-8")):
                self.assertTrue((page.parent / link).exists(), "%s -> %s" % (page.name, link))

    def test_refuses_this_repo_and_missing_folders(self):
        for target in (REPO, REPO / "docs", self.project / "missing"):
            with contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(adopt.main([str(target)]), 1)


if __name__ == "__main__":
    unittest.main()
