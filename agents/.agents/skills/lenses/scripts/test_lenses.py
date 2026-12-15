import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "lenses.py"

# A fake `gh`: the branch has no pull request and the repo no default branch to report.
FAKE_GH = "#!/bin/sh\nexit 1\n"

DIGEST = "lens: {name}\nfile: {file}\nstatus: ok\ndigest: The branch renames tests.\ntop: One test still pins SQL.\n"


class LensesTest(unittest.TestCase):
    def setUp(self) -> None:
        self.saved_environment = dict(os.environ)
        for name in [name for name in os.environ if name.startswith("GIT_")]:
            del os.environ[name]
        self.root = Path(tempfile.mkdtemp())
        bin_dir = self.root / "bin"
        bin_dir.mkdir()
        (bin_dir / "gh").write_text(FAKE_GH)
        (bin_dir / "gh").chmod(0o755)
        os.environ["PATH"] = f"{bin_dir}{os.pathsep}{os.environ['PATH']}"
        self.repo = self.root / "repo"
        self.git("init", "--quiet", "--initial-branch=main", str(self.repo), cwd=self.root)
        self.commit("start", {"a.txt": "one\n"})
        self.git("switch", "--quiet", "-c", "ticket/88-tests")
        self.folder = self.root / "out" / "lenses"

    def tearDown(self) -> None:
        os.environ.clear()
        os.environ.update(self.saved_environment)

    def git(self, *arguments: str, cwd: Path | None = None) -> None:
        subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.test", *arguments], cwd=cwd or self.repo, check=True, capture_output=True)

    def commit(self, message: str, files: dict[str, str]) -> None:
        for name, content in files.items():
            (self.repo / name).write_text(content)
        self.git("add", ".")
        self.git("commit", "--quiet", "-m", message)

    def lenses(self, *arguments: str) -> subprocess.CompletedProcess:
        return subprocess.run([sys.executable, str(SCRIPT), *arguments], cwd=self.repo, capture_output=True, text=True)

    def context(self, *extra: str) -> dict:
        done = self.lenses("context", "--folder", str(self.folder), "--ticket", "app#88", "--fixed-point", "main", *extra)
        self.assertEqual(done.returncode, 0, done.stderr)
        return json.loads(done.stdout)

    def test_context_writes_every_heading_and_prints_the_default_lenses_with_their_prompts(self) -> None:
        self.commit("test: rename", {"a.txt": "two\n"})

        printed = self.context("--spec-command", "echo the ticket body", "--spec-path", "/grades")

        self.assertEqual([(lens["name"], lens["tier"]) for lens in printed["lenses"]], [("shape", "light"), ("explain", "standard"), ("spec-divergence", "deep")])
        self.assertIn("Agent: lens-standard.", printed["lenses"][1]["prompt"])
        self.assertIn(f"Write {self.folder.resolve() / 'explain.html'}.", printed["lenses"][1]["prompt"])
        context = (self.folder / "context.md").read_text()
        for heading in ["Ticket, branch, fixed point, merge-base, head", "Diff command", "Commits", "Files", "Spec", "Test results", "Transcripts"]:
            self.assertIn(f"## {heading}", context)
        self.assertIn("the ticket body", context)
        self.assertIn("- /grades", context)
        self.assertIn("1\t1\ta.txt", context)
        self.assertIn("test: rename", context)

    def test_extra_lenses_and_questions_join_the_set_and_an_agent_name_replaces_the_tier_agent(self) -> None:
        self.commit("test: rename", {"a.txt": "two\n"})

        printed = self.context("--lens", "test-map", "--ask", "Why a new class?", "--agent", "t3 thread")

        self.assertEqual([lens["name"] for lens in printed["lenses"]], ["shape", "explain", "spec-divergence", "test-map", "ask-1"])
        ask = printed["lenses"][-1]["prompt"]
        self.assertIn("lenses/ask.md", ask)
        self.assertIn("ask-1.html", ask)
        self.assertTrue(ask.endswith("Question: Why a new class?"))
        self.assertIn("Agent: t3 thread.", ask)

    def test_a_branch_without_changes_has_nothing_to_read(self) -> None:
        done = self.lenses("context", "--folder", str(self.folder), "--ticket", "app#88", "--fixed-point", "main")

        self.assertEqual(done.returncode, 3)
        self.assertIn("Nothing to read", done.stderr)

    def test_an_unknown_lens_is_refused(self) -> None:
        self.commit("test: rename", {"a.txt": "two\n"})

        done = self.lenses("context", "--folder", str(self.folder), "--ticket", "app#88", "--fixed-point", "main", "--lens", "vibes")

        self.assertNotEqual(done.returncode, 0)
        self.assertIn("No such lens: vibes", done.stderr)

    def test_a_log_written_after_head_counts_as_a_test_result(self) -> None:
        self.commit("test: rename", {"a.txt": "two\n"})
        log = self.root / "signoff.txt"
        log.write_text("all green\n")

        self.context("--test-log", str(log))

        self.assertIn(f"- {log}", (self.folder / "context.md").read_text())

    def test_index_records_each_lens_status_from_its_reply(self) -> None:
        self.commit("test: rename", {"a.txt": "two\n"})
        self.context()
        replies = self.folder / "replies"
        (self.folder / "shape.html").write_text("<p>shape</p>")
        (replies / "shape.txt").write_text(DIGEST.format(name="shape", file="shape.html"))
        (replies / "explain.txt").write_text(DIGEST.format(name="explain", file="explain.html"))
        (replies / "spec-divergence.txt").write_text("I ran out of time.")

        done = self.lenses("index", "--folder", str(self.folder))

        results = {result["lens"]: result for result in json.loads(done.stdout)}
        self.assertEqual(results["shape"]["status"], "ok")
        self.assertEqual(results["shape"]["top"], "One test still pins SQL.")
        self.assertEqual(results["explain"]["status"], "failed: explain.html was not written")
        self.assertEqual(results["spec-divergence"]["status"], "failed: no digest block (I ran out of time.)")
        page = (self.folder / "index.html").read_text()
        self.assertIn("Lenses on app#88", page)
        self.assertIn('<a href="shape.html">', page)
        self.assertIn('<a href="context.md">', page)
        self.assertNotIn("{{", page)
        self.assertNotIn("<script", page)


if __name__ == "__main__":
    unittest.main()
