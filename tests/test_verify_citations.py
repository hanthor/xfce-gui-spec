#!/usr/bin/env python3
"""Tests for scripts/verify-citations.py.

The script resolves ROOT from its own location and walks the markdown next to it,
so each test copies it into a throwaway tree with a tiny audit and a fake clones dir.

Run: python3 -I -m unittest discover -s tests -p 'test_*.py'
"""
import os
import shutil
import subprocess
import sys
import tempfile
import textwrap
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "scripts", "verify-citations.py")


def lines(*xs):
    return "\n".join(xs) + "\n"


class VerifyCitations(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.tmp)
        os.makedirs(os.path.join(self.tmp, "scripts"))
        shutil.copy(SCRIPT, os.path.join(self.tmp, "scripts", "verify-citations.py"))
        self.clones = os.path.join(self.tmp, "clones")
        os.makedirs(self.clones)

    def clone(self, proj, rel, body):
        path = os.path.join(self.clones, proj, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf8") as fh:
            fh.write(body)

    def doc(self, rel, body):
        path = os.path.join(self.tmp, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w", encoding="utf8") as fh:
            fh.write(textwrap.dedent(body))

    def audit(self, *md_lines, repo="foo"):
        self.doc("audits/a.md", lines(f"**Repo**: gitlab.xfce.org/xfce/{repo}", *md_lines))

    def run_script(self, *flags):
        r = subprocess.run(
            [sys.executable, "-I", os.path.join(self.tmp, "scripts", "verify-citations.py"), self.clones, *flags],
            capture_output=True, text=True,
        )
        summary = dict(kv.split("=") for kv in r.stdout.strip().splitlines()[-1].removeprefix("summary: ").split(", "))
        return r.returncode, r.stdout, {k: int(v) for k, v in summary.items()}

    def test_no_args_prints_usage_and_exits_2(self):
        r = subprocess.run([sys.executable, "-I", SCRIPT], capture_output=True, text=True)
        self.assertEqual(r.returncode, 2)
        self.assertIn("verify-citations.py: re-check every", r.stdout)

    def test_quoted_identifier_near_cited_line_is_ok(self):
        self.clone("foo", "src/main.c", lines("a", "b", "int do_thing(void);", "d"))
        self.audit("`do_thing` is declared in main.c:3")
        rc, out, s = self.run_script("--verbose")
        self.assertEqual(rc, 0)
        self.assertEqual((s["ok"], s["ERROR"], s["MISMATCH"]), (1, 0, 0))
        self.assertIn("ok", out)

    def test_citation_without_quoted_identifier_only_checks_existence(self):
        self.clone("foo", "main.c", lines("a", "b", "c"))
        self.audit("see main.c:2")
        rc, _, s = self.run_script()
        self.assertEqual(rc, 0)
        self.assertEqual((s["nocheck"], s["ok"]), (1, 0))

    def test_missing_file_is_an_error(self):
        self.audit("`thing` lives in gone.c:1")
        rc, out, s = self.run_script()
        self.assertEqual(rc, 1)
        self.assertEqual(s["ERROR"], 1)
        self.assertIn("file not in any clone", out)

    def test_line_beyond_eof_is_an_error(self):
        self.clone("foo", "main.c", lines("a", "b"))
        self.audit("`thing` at main.c:9")
        rc, out, s = self.run_script()
        self.assertEqual(rc, 1)
        self.assertEqual(s["ERROR"], 1)
        self.assertIn("beyond EOF (3)", out)

    def test_range_end_beyond_eof_is_an_error(self):
        self.clone("foo", "main.c", lines("a", "b"))
        self.audit("`thing` at main.c:1-9")
        rc, _, s = self.run_script()
        self.assertEqual((rc, s["ERROR"]), (1, 1))

    def test_moved_claim_is_mismatch_and_only_fails_under_strict(self):
        self.clone("foo", "main.c", lines(*["x"] * 30))
        self.audit("`do_thing` at main.c:15")
        rc, out, s = self.run_script()
        self.assertEqual((rc, s["MISMATCH"]), (0, 1))
        self.assertIn("MISMATCH", out)
        rc, _, _ = self.run_script("--strict")
        self.assertEqual(rc, 1)

    def test_identifier_window_is_six_lines_either_side(self):
        body = ["x"] * 30
        body[19] = "do_thing"  # line 20
        self.clone("foo", "main.c", lines(*body))
        self.audit("`do_thing` at main.c:14", "`do_thing` at main.c:13")
        _, _, s = self.run_script()
        self.assertEqual((s["ok"], s["MISMATCH"]), (1, 1))

    def test_bare_line_number_continues_previous_file(self):
        self.clone("foo", "main.c", lines("a", "b", "c", "d"))
        self.audit("main.c:1 and :4 and :40")
        rc, _, s = self.run_script()
        self.assertEqual(rc, 1)
        self.assertEqual((s["nocheck"], s["ERROR"]), (2, 1))

    def test_bare_line_number_with_no_file_is_unresolved_not_an_error(self):
        self.audit("just :12 here")
        rc, _, s = self.run_script()
        self.assertEqual((rc, s["unresolved-bare"], s["ERROR"]), (0, 1, 0))

    def test_audit_prefers_clone_named_in_repo_header(self):
        self.clone("foo", "util.c", lines("nothing here"))
        self.clone("bar", "util.c", lines("do_thing"))
        self.audit("`do_thing` at util.c:1", repo="bar")
        _, _, s = self.run_script()
        self.assertEqual((s["ok"], s["MISMATCH"]), (1, 0))

    def test_outside_audits_any_clone_may_satisfy_the_citation(self):
        self.clone("foo", "util.c", lines("nothing here"))
        self.clone("bar", "util.c", lines("do_thing"))
        self.doc("tokens/t.md", "`do_thing` at util.c:1\n")
        _, _, s = self.run_script()
        self.assertEqual((s["ok"], s["MISMATCH"]), (1, 0))

    def test_directory_in_citation_narrows_candidates(self):
        self.clone("foo", "a/util.c", lines("do_thing"))
        self.clone("foo", "b/util.c", lines("other"))
        self.doc("tokens/t.md", "`do_thing` at a/util.c:1\n")
        _, _, s = self.run_script()
        self.assertEqual((s["ok"], s["MISMATCH"]), (1, 0))

    def test_template_and_non_markdown_are_skipped(self):
        self.doc("audits/TEMPLATE.md", "missing.c:1\n")
        self.doc("audits/notes.txt", "missing.c:1\n")
        rc, _, s = self.run_script()
        self.assertEqual(rc, 0)
        self.assertEqual(sum(s.values()), 0)

    def test_intent_map_backticks_are_not_treated_as_identifiers(self):
        self.clone("foo", "main.c", lines(*["x"] * 30))
        self.doc("reference/intent-map.md", "`do_thing` at main.c:15\n")
        _, _, s = self.run_script()
        self.assertEqual((s["nocheck"], s["MISMATCH"]), (1, 0))

    def test_filename_substring_token_is_ignored(self):
        self.clone("foo", "main.c", lines(*["x"] * 30))
        self.audit("`main` at main.c:15")
        _, _, s = self.run_script()
        self.assertEqual((s["nocheck"], s["MISMATCH"]), (1, 0))

    def test_root_level_markdown_is_checked(self):
        self.doc("README.md", "`thing` at gone.c:1\n")
        rc, out, s = self.run_script()
        self.assertEqual((rc, s["ERROR"]), (1, 1))
        self.assertIn("README.md:1", out)


if __name__ == "__main__":
    unittest.main()
