"""Build the work log between two Wednesday meetings from the `## Work log` blocks of the daily notes in the dev_docs vault.

    python3 weekly.py                      # the period ending on the next Wednesday (today, if it is one)
    python3 weekly.py --date 2026-10-28    # the period that day is in
    python3 weekly.py --since 2026-10-21   # everything from that day to the end of the current period, in one file
    python3 weekly.py --vault PATH         # default /mnt/c/Users/mikew/repos/dev_docs

A period is the seven days Thursday to Wednesday, ending on the Wednesday meeting, so the Wednesday's own work is in the
log that ends on it. It is written to `worklogs/YYYY-MM-DD.md`, named for the Wednesday it ends on (a `--since` file is
`<since>_to_<end>.md`), grouped by repo and then by day. The daily notes are only read.
"""
from __future__ import annotations

import argparse
import datetime as dt
from pathlib import Path

DEFAULT_VAULT = Path("/mnt/c/Users/mikew/repos/dev_docs")
HEADING = "## Work log"
MEETING_WEEKDAY = 2  # Wednesday


def extract_work_log(text: str) -> dict[str, list[str]]:
    """The bullet lines of a daily note's `## Work log` block, by the `### repo` heading they are under.

    The block runs from `## Work log` to the next `##` heading or the end. Lines before the first `###` go under "".
    """
    repos: dict[str, list[str]] = {}
    inside = False
    repo = ""
    for line in text.splitlines():
        stripped = line.strip()
        if stripped.lower() == HEADING.lower():
            inside = True
            repo = ""
            continue
        if inside and stripped.startswith("## "):
            break
        if not inside:
            continue
        if stripped.startswith("### "):
            repo = stripped[4:].strip()
        elif stripped.startswith("- "):
            repos.setdefault(repo, []).append(stripped)
    return repos


def period_end(day: dt.date) -> dt.date:
    """The Wednesday on or after `day`: the meeting that ends the period `day` is in."""
    return day + dt.timedelta(days=(MEETING_WEEKDAY - day.weekday()) % 7)


def period_days(end: dt.date) -> list[dt.date]:
    """The seven days, Thursday first, of the period ending on the Wednesday `end`."""
    return [end - dt.timedelta(days=6 - i) for i in range(7)]


def span_days(first: dt.date, last: dt.date) -> list[dt.date]:
    return [first + dt.timedelta(days=i) for i in range((last - first).days + 1)]


def build_log(vault: Path, days: list[dt.date]) -> str | None:
    """The log text for `days`, or None when no day of them has a work log block."""
    by_repo: dict[str, dict[dt.date, list[str]]] = {}
    for d in days:
        note = Path(vault) / "daily-journal" / f"{d.isoformat()}.md"
        if not note.is_file():
            continue
        for repo, lines in extract_work_log(note.read_text(encoding="utf-8")).items():
            by_repo.setdefault(repo, {})[d] = lines
    if not by_repo:
        return None
    out = [f"# Work log {days[0].isoformat()} to {days[-1].isoformat()} ({days[0].strftime('%a')} to {days[-1].strftime('%a')})", ""]
    for repo, per_day in by_repo.items():
        out += [f"## {repo or 'Other'}", ""]
        for d in days:
            if d in per_day:
                out += [f"### {d.isoformat()} ({d.strftime('%a')})", "", *per_day[d], ""]
    return "\n".join(out).rstrip("\n") + "\n"


def write_log(vault: Path, day: dt.date, since: dt.date | None = None) -> Path | None:
    """Write the log of the period `day` is in (or everything since `since`); returns its path, or None when nothing was there."""
    end = period_end(day)
    days = span_days(since, end) if since else period_days(end)
    text = build_log(vault, days)
    if text is None:
        return None
    name = f"{since.isoformat()}_to_{end.isoformat()}" if since else end.isoformat()
    target = Path(vault) / "worklogs" / f"{name}.md"
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text, encoding="utf-8")
    return target


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--vault", type=Path, default=DEFAULT_VAULT)
    parser.add_argument("--date", type=dt.date.fromisoformat, help="any day in the period, YYYY-MM-DD")
    parser.add_argument("--since", type=dt.date.fromisoformat, help="start from this day instead, YYYY-MM-DD")
    args = parser.parse_args(argv)
    day = args.date or dt.date.today()
    target = write_log(args.vault, day, args.since)
    if target is None:
        print(f"No daily note in that period has a '{HEADING}' block, so nothing was written.")
        return 1
    print(target)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
