#!/usr/bin/env python3
"""Validate the exception records in docs/operations.

Usage: validate_exceptions.py [--release] [--root ROOT] [DIR]

DIR (default: docs/operations in the repository holding this script, whose
root is then ROOT) must be a real directory, not a symlink. With ROOT, DIR
must be inside ROOT and no path component below ROOT may be a symlink;
neither path may contain "..". Every entry under it whose name contains "exception" must be a
regular, non-symlinked file directly in DIR named
YYYY-MM-DD-<slug>-exception.md (lowercase); anything else fails, so a record
cannot avoid validation by its name or location. Each record must start with
a front matter block and carry:

  title         non-empty
  date          YYYY-MM-DD, equal to the date prefix of the file name
  approved_by   a GitHub handle (@name); a blank value fails

Cooling exceptions (*-cooling-exception.md) also need:

  until         UTC timestamp (YYYY-MM-DDTHH:MM[:SS]Z), not before date

and at least one cooling window: a table row with Published and Until
columns, or front matter published_at for a single pin. Each window must be
exactly 7 days and until must equal the latest window end. Table lines must
start and end with "|", a header needs a matching separator row, every row
must have as many cells as its header, and a header must not hold a
timestamp. Code fences are not allowed in cooling records, so no table can
be hidden from these checks.

Residual-findings exceptions (*-residual-findings-exception.md) need:

  status        open or closed
  recheck       YYYY-MM-DD, when status is open
  closed        YYYY-MM-DD, when status is closed

Any other *-exception.md name fails: the kind decides which rules apply.

--release adds the checks that depend on today's date (UTC): an open
residual-findings exception whose recheck date has passed fails until it is
rechecked. FULMEN_TOOLBOX_EXCEPTIONS_TODAY=YYYY-MM-DD overrides today for
tests; release-tag.sh clears it.
"""

import os
import re
import sys
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

COOLING = timedelta(days=7)
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
STAMP_RE = re.compile(r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}(:\d{2})?Z$")
HANDLE_RE = re.compile(r"^@[A-Za-z0-9](?:-?[A-Za-z0-9])*$")


def parse_date(value):
    if not DATE_RE.match(value):
        return None
    try:
        return date.fromisoformat(value)
    except ValueError:
        return None


def parse_stamp(value):
    if not STAMP_RE.match(value):
        return None
    fmt = "%Y-%m-%dT%H:%M:%SZ" if value.count(":") == 2 else "%Y-%m-%dT%H:%MZ"
    try:
        return datetime.strptime(value, fmt).replace(tzinfo=timezone.utc)
    except ValueError:
        return None


def front_matter(lines):
    """Return (fields, body_lines) or raise ValueError."""
    if not lines or lines[0].strip() != "---":
        raise ValueError("does not start with a front matter block (---)")
    for end in range(1, len(lines)):
        if lines[end].strip() == "---":
            break
    else:
        raise ValueError("front matter block is not closed (---)")
    fields = {}
    for line in lines[1:end]:
        if not line.strip() or line[0] in " \t#":
            continue
        key, sep, value = line.partition(":")
        if not sep:
            raise ValueError(f"front matter line is not 'key: value': {line!r}")
        value = value.strip()
        if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
            value = value[1:-1]
        key = key.strip()
        if key in fields:
            raise ValueError(f"front matter key {key!r} is repeated")
        fields[key] = value.strip()
    return fields, lines[end + 1 :]


def plain(cell):
    """A table cell without Markdown emphasis or code marks."""
    return re.sub(r"[*_`]", "", cell).strip()


def table_rows(body, errors):
    """Yield (header_cells, row_cells) for every Markdown table row.

    Header cells are normalized (emphasis and backticks removed, lowercased).
    A table line without leading and trailing pipes, or a row whose cell
    count differs from its header, is an error: an unrecognized table must
    not hide a row from the checks.
    """
    header = None
    need_separator = False
    for line in body:
        s = line.strip()
        # Code fences could hide a table from these checks, and no record
        # needs one: a fence line anywhere is an error and nothing is skipped.
        if "```" in s or "~~~" in s:
            errors.append(f"code fences are not allowed in cooling records: {s!r}")
        if "|" not in s:
            if need_separator:
                errors.append(f"table header has no separator row: {header!r}")
            header = None
            need_separator = False
            continue
        if not (s.startswith("|") and s.endswith("|") and len(s) > 1):
            errors.append(f"table line must start and end with '|': {s!r}")
            header = None
            need_separator = False
            continue
        cells = [c.strip() for c in s[1:-1].split("|")]
        is_separator = all(re.fullmatch(r":?-+:?", c) for c in cells)
        if header is None and is_separator:
            errors.append(f"table separator row without a header: {s!r}")
            continue
        if header is None:
            # A table starts with a header followed by a separator row; a
            # line that does not open a table that way is a data row whose
            # table header was lost (for example after a blank line).
            header = [plain(c).lower() for c in cells]
            need_separator = True
            # A header holding a date is a data row that lost its table.
            # Count digits rather than match a timestamp, so no markup,
            # escape or invisible character inside the value can hide it;
            # column names hold at most a few digits (for example SHA256).
            if any(len(re.findall(r"\d", c)) >= 6 for c in cells):
                errors.append(f"table header holds a timestamp (a data row?): {s!r}")
        elif need_separator:
            need_separator = False
            if not is_separator:
                errors.append(f"table header has no separator row: {header!r}")
                header = None
            elif len(cells) != len(header):
                errors.append(
                    f"table separator has {len(cells)} cells, header has {len(header)}: {s!r}"
                )
                header = None
        elif is_separator:
            errors.append(f"unexpected table separator row: {s!r}")
        elif len(cells) != len(header):
            errors.append(
                f"table row has {len(cells)} cells, header has {len(header)}: {s!r}"
            )
        else:
            yield header, [plain(c) for c in cells]
    if need_separator:
        errors.append(f"table header has no separator row: {header!r}")


def column(header, prefix, errors):
    found = [i for i, name in enumerate(header) if name.startswith(prefix)]
    if len(found) > 1:
        errors.append(f"table has more than one {prefix!r} column: {header!r}")
    return found[0] if found else None


def stamp_text(t):
    return t.strftime("%Y-%m-%dT%H:%M:%SZ")


def check_cooling(fields, body, errors):
    """Each pin's window comes from a table row (Published and Until columns)
    or, for single-pin records, front matter published_at. At least one window
    is required, each must be exactly 7 days, and until must be the latest."""
    until_raw = fields.get("until", "")
    until = parse_stamp(until_raw)
    if until is None:
        errors.append(
            f"until must be a UTC timestamp YYYY-MM-DDTHH:MM[:SS]Z (got {until_raw!r})"
        )
    else:
        start = parse_date(fields.get("date", ""))
        if start is not None and until.date() < start:
            errors.append(f"until {until_raw} is before date {fields['date']}")

    ends = []
    if "published_at" in fields:
        published = parse_stamp(fields["published_at"])
        if published is None:
            errors.append(
                f"published_at must be a UTC timestamp (got {fields['published_at']!r})"
            )
        else:
            ends.append(published + COOLING)

    for header, cells in table_rows(body, errors):
        u = column(header, "until", errors)
        p = column(header, "published", errors)
        if u is None and p is None:
            continue
        label = cells[0] or "?"
        if u is None or p is None:
            errors.append(
                f"row {label!r}: a cooling table needs both Published and Until columns"
            )
            continue
        row_until = parse_stamp(cells[u])
        published = parse_stamp(cells[p])
        if row_until is None:
            errors.append(f"row {label!r}: Until {cells[u]!r} is not a UTC timestamp")
        if published is None:
            errors.append(
                f"row {label!r}: Published {cells[p]!r} is not a UTC timestamp"
            )
        if row_until is None or published is None:
            continue
        if row_until - published != COOLING:
            errors.append(
                f"row {label!r}: Until {cells[u]} is not 7 days after Published {cells[p]}"
            )
        ends.append(row_until)

    if not ends:
        errors.append(
            "no cooling window: add a table with Published and Until columns,"
            " or published_at for a single pin"
        )
    elif until is not None and max(ends) != until:
        errors.append(
            f"front matter until {until_raw} does not match the latest window end"
            f" {stamp_text(max(ends))}"
        )


def check_residual(fields, errors, today):
    status = fields.get("status", "")
    if status not in ("open", "closed"):
        errors.append(f"status must be open or closed (got {status!r})")
        return
    key = "recheck" if status == "open" else "closed"
    value = fields.get(key, "")
    when = parse_date(value)
    if when is None:
        errors.append(
            f"{key} must be YYYY-MM-DD when status is {status} (got {value!r})"
        )
        return
    if today is not None and status == "open" and when < today:
        errors.append(
            f"recheck {value} has passed: recheck the findings, log it, and move recheck"
        )


def check_file(path, today):
    errors = []
    try:
        fields, body = front_matter(path.read_text(encoding="utf-8").splitlines())
    except (ValueError, UnicodeDecodeError, OSError) as exc:
        return [str(exc)]

    if not fields.get("title"):
        errors.append("title is missing or empty")
    d = fields.get("date", "")
    if parse_date(d) is None:
        errors.append(f"date must be YYYY-MM-DD (got {d!r})")
    elif not path.name.startswith(d + "-"):
        errors.append(f"date {d} does not match the file name date")
    approver = fields.get("approved_by", "")
    if not approver:
        errors.append("approved_by is missing or empty: the exception is not approved")
    elif not HANDLE_RE.match(approver):
        errors.append(
            f"approved_by must be a GitHub handle like @name (got {approver!r})"
        )

    if path.name.endswith("-cooling-exception.md"):
        check_cooling(fields, body, errors)
    elif path.name.endswith("-residual-findings-exception.md"):
        check_residual(fields, errors, today)
    else:
        errors.append(
            "unknown exception kind: name it *-cooling-exception.md or"
            " *-residual-findings-exception.md"
        )
    return errors


RECORD_RE = re.compile(r"^\d{4}-\d{2}-\d{2}-[a-z0-9.-]+-exception\.md$")


def symlinked_component(root, directory):
    """Return the first path from root (exclusive) down to directory
    (inclusive) that is a symlink, or an error string if directory is not
    inside root. Paths are compared without resolving symlinks."""
    if ".." in Path(root).parts or ".." in Path(directory).parts:
        return "paths must not contain '..' components"
    root = Path(os.path.abspath(root))
    directory = Path(os.path.abspath(directory))
    try:
        rel = directory.relative_to(root)
    except ValueError:
        return f"{directory} is not inside {root}"
    path = root
    for part in rel.parts:
        path = path / part
        if path.is_symlink():
            return f"{path} is a symlink (records must be inside the repository)"
    return None


def discover(directory, root=None):
    """Return (records, errors). Fails closed: the directory must be a real
    directory (with root, every component below root must also be a real
    directory); every entry whose name mentions an exception must be a
    regular, non-symlinked record file directly inside it with a recognized
    name."""
    errors = []
    if root is not None:
        problem = symlinked_component(root, directory)
        if problem:
            return [], [problem]
    if directory.is_symlink() or not directory.is_dir():
        return [], [f"{directory} is not a directory (symlinks are not followed)"]
    records = []

    def raise_error(exc):
        raise exc

    try:
        # os.walk skips unreadable directories unless onerror raises.
        for root, dirs, files in os.walk(
            directory, onerror=raise_error, followlinks=False
        ):
            here = Path(root)
            for name in sorted(dirs + files):
                path = here / name
                if "exception" not in name.lower():
                    continue
                rel = path.relative_to(directory)
                if path.is_symlink():
                    errors.append(f"{rel}: symlinked exception records are not allowed")
                elif here != directory:
                    errors.append(
                        f"{rel}: exception records must be directly in {directory.name}"
                    )
                elif not path.is_file():
                    errors.append(f"{rel}: not a regular file")
                elif not RECORD_RE.match(name):
                    errors.append(
                        f"{rel}: not a recognized record name"
                        " (YYYY-MM-DD-<slug>-exception.md, lowercase)"
                    )
                else:
                    records.append(path)
    except OSError as exc:
        return [], [f"cannot read {directory}: {exc}"]
    return records, errors


def main(argv):
    args = list(argv)
    release = "--release" in args
    args = [a for a in args if a != "--release"]
    root = None
    if "--root" in args:
        i = args.index("--root")
        if i + 1 >= len(args):
            print(__doc__.strip().splitlines()[2], file=sys.stderr)
            return 2
        root = Path(args[i + 1])
        del args[i : i + 2]
    if len(args) > 1 or any(a.startswith("-") for a in args):
        print(__doc__.strip().splitlines()[2], file=sys.stderr)
        return 2
    if args:
        directory = Path(args[0])
    else:
        root = Path(__file__).resolve().parent.parent
        directory = root / "docs" / "operations"

    today = None
    if release:
        override = os.environ.get("FULMEN_TOOLBOX_EXCEPTIONS_TODAY", "")
        today = parse_date(override) if override else datetime.now(timezone.utc).date()
        if today is None:
            print(
                f"FULMEN_TOOLBOX_EXCEPTIONS_TODAY must be YYYY-MM-DD (got {override!r})",
                file=sys.stderr,
            )
            return 2

    files, problems = discover(directory, root)
    if problems:
        print(f"Cannot validate the exception records in {directory}:")
        for e in problems:
            print(f"  ❌ {e}")
        return 1
    if not files:
        print(f"No exception records in {directory}.")
        return 0

    print(
        "Validating exception records"
        + (" (release checks)" if release else "")
        + "..."
    )
    failed = 0
    for path in files:
        errors = check_file(path, today)
        if errors:
            failed += 1
            print(f"  ❌ {path.name}")
            for e in errors:
                print(f"       {e}")
        else:
            print(f"  ✓ {path.name}")
    if failed:
        print(f"\n{failed} of {len(files)} exception record(s) failed validation.")
        return 1
    print(f"All {len(files)} exception records are valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
