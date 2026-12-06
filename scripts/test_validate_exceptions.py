#!/usr/bin/env python3
"""Tests for validate_exceptions.py, run against throwaway record directories."""

import os
import shutil
import subprocess
import sys
import tempfile
import textwrap
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "validate_exceptions.py"

COOLING = """\
---
title: Example cooling exception
date: "2026-12-04"
approved_by: "@maintainer"
until: "2026-12-11T21:16:03Z"
---

| Package | Version | Published            | Until                |
| ------- | ------- | -------------------- | -------------------- |
| alpha   | v1.0.0  | 2026-12-04T21:16:03Z | 2026-12-11T21:16:03Z |
| beta    | 2.0-r1  | 2026-12-01T14:26Z    | 2026-12-08T14:26Z    |
"""

RESIDUAL = """\
---
title: Example residual findings
date: "2026-12-03"
approved_by: "@maintainer"
status: open
recheck: "2026-12-17"
---

Body.
"""


class ValidateExceptionsTest(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp(prefix="vexc-"))
        self.addCleanup(shutil.rmtree, self.dir, True)

    def write(self, name, text):
        (self.dir / name).write_text(textwrap.dedent(text))

    def run_script(self, *args, today=None):
        env = {
            k: v for k, v in os.environ.items() if not k.startswith("FULMEN_TOOLBOX_")
        }
        if today:
            env["FULMEN_TOOLBOX_EXCEPTIONS_TODAY"] = today
        proc = subprocess.run(
            [sys.executable, "-I", str(SCRIPT), *args, str(self.dir)],
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        return proc.stdout, proc.returncode

    def assert_ok(self, *args, today=None):
        out, rc = self.run_script(*args, today=today)
        self.assertEqual(rc, 0, out)
        return out

    def assert_fails(self, want, *args, today=None):
        out, rc = self.run_script(*args, today=today)
        self.assertEqual(rc, 1, out)
        self.assertIn(want, out)
        return out

    def test_valid_records(self):
        self.write("2026-12-04-cooling-exception.md", COOLING)
        self.write("2026-12-03-residual-findings-exception.md", RESIDUAL)
        out = self.assert_ok()
        self.assertIn("All 2 exception records are valid.", out)
        self.assert_ok("--release", today="2026-12-17")

    def test_empty_directory_passes(self):
        self.assertIn("No exception records", self.assert_ok())

    def test_blank_approver_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace('"@maintainer"', '""'),
        )
        self.assert_fails("approved_by is missing or empty")

    def test_missing_approver_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace('approved_by: "@maintainer"\n', ""),
        )
        self.assert_fails("approved_by is missing or empty")

    def test_approver_must_be_a_handle(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace('"@maintainer"', '"maintainer"'),
        )
        self.assert_fails("approved_by must be a GitHub handle")

    def test_missing_front_matter(self):
        self.write("2026-12-04-cooling-exception.md", "# No front matter\n")
        self.assert_fails("does not start with a front matter block")

    def test_unclosed_front_matter(self):
        self.write("2026-12-04-cooling-exception.md", "---\ntitle: x\n")
        self.assert_fails("front matter block is not closed")

    def test_date_must_match_file_name(self):
        self.write("2026-12-05-cooling-exception.md", COOLING)
        self.assert_fails("does not match the file name date")

    def test_missing_title(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace("title: Example cooling exception\n", ""),
        )
        self.assert_fails("title is missing or empty")

    def test_cooling_until_required_and_well_formed(self):
        for bad in (
            'until: ""\n',
            'until: "2026-12-11"\n',
            'until: "2026-13-11T00:00:00Z"\n',
        ):
            with self.subTest(until=bad):
                self.write(
                    "2026-12-04-cooling-exception.md",
                    COOLING.replace('until: "2026-12-11T21:16:03Z"\n', bad),
                )
                self.assert_fails("until must be a UTC timestamp")

    def test_cooling_until_must_equal_latest_row(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                'until: "2026-12-11T21:16:03Z"', 'until: "2026-12-12T00:00:00Z"'
            ),
        )
        self.assert_fails("does not match the latest window end")

    def test_cooling_row_after_front_matter_until(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                'until: "2026-12-11T21:16:03Z"', 'until: "2026-12-10T00:00:00Z"'
            ),
        )
        self.assert_fails("does not match the latest window end")

    def test_cooling_row_must_be_seven_days_after_published(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace("| 2026-12-08T14:26Z    |", "| 2026-12-07T14:26Z    |"),
        )
        self.assert_fails("is not 7 days after Published")

    def test_cooling_row_until_must_be_a_timestamp(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace("| 2026-12-08T14:26Z    |", "| next week            |"),
        )
        self.assert_fails("Until 'next week' is not a UTC timestamp")

    def test_residual_status(self):
        self.write(
            "2026-12-03-residual-findings-exception.md",
            RESIDUAL.replace("status: open", "status: pending"),
        )
        self.assert_fails("status must be open or closed")

    def test_residual_open_needs_recheck(self):
        self.write(
            "2026-12-03-residual-findings-exception.md",
            RESIDUAL.replace('recheck: "2026-12-17"\n', ""),
        )
        self.assert_fails("recheck must be YYYY-MM-DD when status is open")

    def test_residual_closed_needs_closed_date(self):
        self.write(
            "2026-12-03-residual-findings-exception.md",
            RESIDUAL.replace("status: open", "status: closed"),
        )
        self.assert_fails("closed must be YYYY-MM-DD when status is closed")

    def test_release_fails_on_overdue_recheck(self):
        self.write("2026-12-03-residual-findings-exception.md", RESIDUAL)
        self.assert_ok(today="2026-12-18")
        self.assert_fails(
            "recheck 2026-12-17 has passed", "--release", today="2026-12-18"
        )

    def test_release_ignores_recheck_of_closed_record(self):
        self.write(
            "2026-12-03-residual-findings-exception.md",
            RESIDUAL.replace("status: open", "status: closed").replace(
                'recheck: "2026-12-17"', 'closed: "2026-12-10"'
            ),
        )
        self.assert_ok("--release", today="2027-01-01")

    def test_release_rejects_bad_today_override(self):
        self.write("2026-12-03-residual-findings-exception.md", RESIDUAL)
        out, rc = self.run_script("--release", today="tomorrow")
        self.assertEqual(rc, 2, out)

    def test_unknown_kind_fails(self):
        self.write("2026-12-04-license-exception.md", COOLING)
        self.assert_fails("unknown exception kind")

    def test_every_failing_record_is_reported(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace('"@maintainer"', '""'),
        )
        self.write(
            "2026-12-03-residual-findings-exception.md",
            RESIDUAL.replace("status: open", "status: pending"),
        )
        out = self.assert_fails("2 of 2 exception record(s) failed")
        self.assertIn("approved_by is missing or empty", out)
        self.assertIn("status must be open or closed", out)

    # Cooling-window schema: an unrecognized table must not hide a row.

    def test_table_without_outer_pipes_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                "| beta    | 2.0-r1  | 2026-12-01T14:26Z    | 2026-12-08T14:26Z    |",
                "beta | 2.0-r1 | 2026-12-01T14:26Z | 2026-12-03T14:26Z",
            ),
        )
        self.assert_fails("table line must start and end with '|'")

    def test_bold_headers_are_still_checked(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                "| Published            | Until                |",
                "| **Published**        | **Until**            |",
            ).replace("| 2026-12-08T14:26Z    |", "| 2026-12-07T14:26Z    |"),
        )
        self.assert_fails("is not 7 days after Published")

    def test_row_missing_a_cell_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                "| beta    | 2.0-r1  | 2026-12-01T14:26Z    | 2026-12-08T14:26Z    |",
                "| beta    | 2.0-r1  | 2026-12-01T14:26Z    |",
            ),
        )
        self.assert_fails("table row has 3 cells, header has 4")

    def test_until_column_without_published_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace("| Published            |", "| Built                |"),
        )
        self.assert_fails("needs both Published and Until columns")

    def test_record_without_a_window_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.split("\n| Package")[0] + "\nNo table.\n",
        )
        self.assert_fails("no cooling window")

    def test_published_at_window(self):
        single = (
            '---\ntitle: Single pin\ndate: "2026-10-21"\napproved_by: "@maintainer"\n'
            'published_at: "2026-10-21T11:18:34Z"\nuntil: "{until}"\n---\n'
        )
        self.write(
            "2026-10-21-tool-cooling-exception.md",
            single.format(until="2026-10-28T11:18:34Z"),
        )
        self.assert_ok()
        self.write(
            "2026-10-21-tool-cooling-exception.md",
            single.format(until="2026-10-27T11:18:34Z"),
        )
        self.assert_fails("does not match the latest window end 2026-10-28T11:18:34Z")

    # Discovery fails closed.

    def test_missing_directory_fails(self):
        shutil.rmtree(self.dir)
        out, rc = self.run_script()
        self.assertEqual(rc, 1, out)
        self.assertIn("is not a directory", out)

    def test_file_argument_fails(self):
        f = self.dir / "file"
        f.write_text("x")
        proc = subprocess.run(
            [sys.executable, "-I", str(SCRIPT), str(f)],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        self.assertEqual(proc.returncode, 1, proc.stdout)
        self.assertIn("is not a directory", proc.stdout)

    @unittest.skipIf(os.geteuid() == 0, "root can read a 000 directory")
    def test_unreadable_directory_fails(self):
        self.write("2026-12-04-cooling-exception.md", COOLING)
        self.dir.chmod(0)
        self.addCleanup(self.dir.chmod, 0o755)
        out, rc = self.run_script()
        self.assertEqual(rc, 1, out)
        self.assertIn("cannot read", out)

    def test_symlinked_record_fails(self):
        outside = Path(tempfile.mkdtemp(prefix="vexc-out-"))
        self.addCleanup(shutil.rmtree, outside, True)
        (outside / "record.md").write_text(COOLING)
        (self.dir / "2026-12-04-cooling-exception.md").symlink_to(outside / "record.md")
        self.assert_fails("symlinked exception records are not allowed")

    def test_symlinked_directory_fails(self):
        real = Path(tempfile.mkdtemp(prefix="vexc-real-"))
        self.addCleanup(shutil.rmtree, real, True)
        (real / "2026-12-04-cooling-exception.md").write_text(COOLING)
        shutil.rmtree(self.dir)
        self.dir.symlink_to(real)
        self.addCleanup(self.dir.unlink)
        out, rc = self.run_script()
        self.assertEqual(rc, 1, out)
        self.assertIn("is not a directory", out)

    def test_nested_record_fails(self):
        (self.dir / "old").mkdir()
        (self.dir / "old" / "2026-12-04-cooling-exception.md").write_text(COOLING)
        self.assert_fails("must be directly in")

    def test_unrecognized_record_names_fail(self):
        for name in (
            "2026-12-04-cooling-exception.MD",
            "cooling-exception.md",
            "2026-12-04-Cooling-exception.md",
            "2026-12-04-cooling-exceptions.md",
        ):
            with self.subTest(name=name):
                for f in self.dir.iterdir():
                    f.unlink()
                (self.dir / name).write_text(COOLING)
                self.assert_fails("not a recognized record name")

    def test_other_files_are_ignored(self):
        self.write("2026-12-04-cooling-exception.md", COOLING)
        (self.dir / "ci-cosign-signing.md").write_text("# runbook\n")
        self.assert_ok()

    def test_repeated_front_matter_key_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                'approved_by: "@maintainer"\n',
                'approved_by: ""\napproved_by: "@maintainer"\n',
            ),
        )
        self.assert_fails("front matter key 'approved_by' is repeated")

    def test_row_after_blank_line_is_not_a_hidden_header(self):
        for tail in (
            "\n| gamma   | v3      | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n",
            "\n| gamma   | v3      | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n"
            "| delta   | v4      | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n",
            "\n| gamma   | v3      | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n\nText.\n",
        ):
            with self.subTest(tail=tail):
                self.write("2026-12-04-cooling-exception.md", COOLING + tail)
                self.assert_fails("table header has no separator row")

    def test_stray_separator_row_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING
            + "| ------- | ------- | -------------------- | -------------------- |\n",
        )
        self.assert_fails("unexpected table separator row")

    # Round-2 table and boundary cases.

    BAD_TABLE = "\n| Package | Version | Published            | Until                |\n| ------- | ------- | -------------------- | -------------------- |\n| gamma   | v3      | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n"

    def test_separator_without_header_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING
            + "\n| --- | --- | --- | --- |\n| --- | --- | --- | --- |\n"
            + "| gamma | v3 | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n",
        )
        self.assert_fails("table separator row without a header")

    def test_separator_cell_count_must_match_header(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace(
                "| ------- | ------- | -------------------- | -------------------- |",
                "| ------- | ------- | -------------------- |",
            ),
        )
        self.assert_fails("table separator has 3 cells, header has 4")

    def test_repeated_date_column_fails(self):
        table = (
            "\n| Package | Published            | Until                | **Until**            |\n"
            "| ------- | -------------------- | -------------------- | -------------------- |\n"
            "| gamma   | 2026-12-04T21:16:03Z | 2026-12-11T21:16:03Z | 2026-12-05T21:16:03Z |\n"
        )
        self.write("2026-12-04-cooling-exception.md", COOLING + table)
        self.assert_fails("table has more than one 'until' column")

    def run_rooted(self, root, directory):
        proc = subprocess.run(
            [sys.executable, "-I", str(SCRIPT), "--root", str(root), str(directory)],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
        )
        return proc.stdout, proc.returncode

    def test_root_accepts_real_directories(self):
        ops = self.dir / "docs" / "operations"
        ops.mkdir(parents=True)
        (ops / "2026-12-04-cooling-exception.md").write_text(COOLING)
        out, rc = self.run_rooted(self.dir, ops)
        self.assertEqual(rc, 0, out)

    def test_symlinked_ancestor_fails(self):
        outside = Path(tempfile.mkdtemp(prefix="vexc-out-"))
        self.addCleanup(shutil.rmtree, outside, True)
        (outside / "operations").mkdir()
        (outside / "operations" / "2026-12-04-cooling-exception.md").write_text(COOLING)
        (self.dir / "docs").symlink_to(outside)
        out, rc = self.run_rooted(self.dir, self.dir / "docs" / "operations")
        self.assertEqual(rc, 1, out)
        self.assertIn("is a symlink", out)

    def test_directory_outside_root_fails(self):
        other = Path(tempfile.mkdtemp(prefix="vexc-other-"))
        self.addCleanup(shutil.rmtree, other, True)
        out, rc = self.run_rooted(self.dir, other)
        self.assertEqual(rc, 1, out)
        self.assertIn("is not inside", out)

    def test_data_row_promoted_to_header_fails(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING
            + "\n| gamma | v3 | 2026-12-04T00:00:00Z | 2026-12-05T00:00:00Z |\n"
            + "| ----- | -- | -------------------- | -------------------- |\n"
            + "| dummy | x  | y                    | z                    |\n",
        )
        self.assert_fails("table header holds a timestamp")

    def test_code_fences_are_rejected(self):
        for block in (
            "\n```\nfoo | bar\n```\n",
            "\n~~~\n```\n~~~\n",
            "\n````\n```\n````\n",
            "\n```text`\n",
            "\n    ```\n",
            "\n```\n",
        ):
            with self.subTest(block=block):
                self.write(
                    "2026-12-04-cooling-exception.md", COOLING + block + self.BAD_TABLE
                )
                out = self.assert_fails(
                    "code fences are not allowed in cooling records"
                )
                # The table after the fence is still checked.
                self.assertIn("is not 7 days after Published", out)

    def test_emphasized_timestamp_header_fails(self):
        for a, b in (
            ("_2026-12-04T00:00:00Z_", "_2026-12-05T00:00:00Z_"),
            ("*2026-12-04T00:00:00Z*", "*2026-12-05T00:00:00Z*"),
            ("`2026-12-04T00:00:00Z`", "`2026-12-05T00:00:00Z`"),
            ("**2026-12-04**T00:00:00Z", "**2026-12-05**T00:00:00Z"),
            ("2026-12-04T_00:00_:00Z", "2026-12-05T`00`:00:00Z"),
            ("2026-12-04T00\\:00\\:00Z", "2026-12-05T00\\:00\\:00Z"),
            ("2026-12-04T00\u200b:00:00Z", "2026-12-05T00\u200b:00:00Z"),
            ("2026-~~12~~-04T00:00:00Z", "2026-~~12~~-05T00:00:00Z"),
        ):
            with self.subTest(cell=a):
                self.write(
                    "2026-12-04-cooling-exception.md",
                    COOLING
                    + f"\n| gamma | v3 | {a} | {b} |\n"
                    + "| --- | --- | --- | --- |\n| dummy | x | y | z |\n",
                )
                self.assert_fails("table header holds a timestamp")

    def test_emphasized_data_cells_are_checked(self):
        self.write(
            "2026-12-04-cooling-exception.md",
            COOLING.replace("| 2026-12-08T14:26Z    |", "| _2026-12-07T14:26Z_  |"),
        )
        self.assert_fails("is not 7 days after Published")

    def test_dot_dot_components_fail(self):
        ops = self.dir / "operations"
        ops.mkdir()
        (ops / "2026-12-04-cooling-exception.md").write_text(COOLING)
        (self.dir / "sub").mkdir()
        out, rc = self.run_rooted(self.dir, self.dir / "sub" / ".." / "operations")
        self.assertEqual(rc, 1, out)
        self.assertIn("must not contain '..'", out)


if __name__ == "__main__":
    unittest.main()
