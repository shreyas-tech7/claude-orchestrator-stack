"""Test that the privacy scan finds a denylisted word. Run: python3 -m unittest discover -s tests -p "test_*.py" """

import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

SCAN = Path(__file__).resolve().parents[1] / "scripts" / "privacy-scan.sh"


def find_bash():
    # On Windows, plain "bash" can be the WSL launcher, so take the one that ships with git.
    if os.name != "nt":
        return shutil.which("bash")
    git = shutil.which("git")
    for parent in Path(git).resolve().parents if git else ():
        if (parent / "bin" / "bash.exe").exists():
            return str(parent / "bin" / "bash.exe")
    return None


@unittest.skipUnless(find_bash(), "needs bash")
class PrivacyScanTests(unittest.TestCase):
    def scan(self, text):
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, ".privacy-denylist").write_text("jane\nacme [x]\nb.c\n", encoding="utf-8")
            Path(folder, "note.md").write_text(text, encoding="utf-8")
            return subprocess.run([find_bash(), SCAN.as_posix(), Path(folder).as_posix()],
                                  capture_output=True, text=True, encoding="utf-8")

    def test_denylisted_word_is_found_in_any_case(self):
        result = self.scan("Made by JANE.\n")
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn("note.md", result.stdout)

    def test_words_are_literal(self):
        self.assertEqual(self.scan("Plan for Acme [X].\n").returncode, 1)
        self.assertEqual(self.scan("bXc and acme x\n").returncode, 0)

    def test_clean_folder_passes(self):
        result = self.scan("Nothing here.\n")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
