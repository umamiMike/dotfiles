"""Fill the daily notes' `## Work log` blocks from a changelog in the dev_docs vault.

    python3 backfill.py comfy-refuge                 # the vault folder (an epic or an app), relative to the vault
    python3 backfill.py comfy-refuge --vault PATH

Reads `<folder>/changelog.md`: each `## YYYY-MM-DD` section, its `### <heading>` groups and their `- [title](changelog/x.md)`
lines. For each, a line goes into `daily-journal/YYYY-MM-DD.md` under the same heading (a heading ending "(requirements and
issues)" becomes "Planning"), with the commit read from the entry file. A note that is missing is made with just the block.
Nothing outside the block is touched, and a line whose link is already in the block is not added again. Sections that are
not dates, such as "Built, not committed", are skipped.
"""
from __future__ import annotations

import argparse
import re
from pathlib import Path

DEFAULT_VAULT = Path("/mnt/c/Users/mikew/repos/dev_docs")
BLOCK = "## Work log"
DATE = re.compile(r"^## (\d{4}-\d{2}-\d{2})\s*$")
LINK = re.compile(r"^- \[(?P<title>[^\]]+)\]\((?P<href>[^)]+)\)")
TRAILING_LINK = re.compile(r"\]\(([^)]+)\)\s*$")
COMMIT = re.compile(r"Commit:\s*((?:[0-9a-f]{6,40})(?:\s*,\s*[0-9a-f]{6,40})*)")


def heading_name(heading: str) -> str:
    return "Planning" if heading.lower().startswith("planning") else heading


def parse_changelog(text: str) -> dict[str, dict[str, list[tuple[str, str]]]]:
    """{date: {heading: [(title, href)]}} for the dated sections of a changelog.md, in file order."""
    days: dict[str, dict[str, list[tuple[str, str]]]] = {}
    date = None
    heading = ""
    for line in text.splitlines():
        match = DATE.match(line)
        if match:
            date, heading = match.group(1), ""
            days.setdefault(date, {})
        elif line.startswith("## "):
            date = None
        elif date and line.startswith("### "):
            heading = heading_name(line[4:].strip())
        elif date:
            link = LINK.match(line)
            if link:
                days[date].setdefault(heading, []).append((link.group("title"), link.group("href")))
    return days


def commit_of(entry: Path) -> str | None:
    """The commit hashes an entry file names on its first lines, such as "c91eac4" or "a1b2c3d, 4e5f6a7", else None."""
    if not entry.is_file():
        return None
    head = "\n".join(entry.read_text(encoding="utf-8").splitlines()[:6])
    match = COMMIT.search(head)
    return re.sub(r"\s*,\s*", ", ", match.group(1)) if match else None


def href_of(bullet: str) -> str | None:
    """The link target a work log bullet ends with, such as `../apps/x/changelog/y.md`, else None."""
    match = TRAILING_LINK.search(bullet)
    return match.group(1) if match else None


def merge_block(text: str, groups: dict[str, list[str]]) -> str:
    """The note text with `groups` ({heading: [bullet lines]}) added to its `## Work log` block, which is made at the end when
    there is none. A bullet whose link target is already in the block is skipped."""
    lines = text.split("\n") if text else []
    start = next((i for i, l in enumerate(lines) if l.strip().lower() == BLOCK.lower()), None)
    if start is None:
        if lines and lines[-1].strip():
            lines.append("")
        if lines:
            lines.append("")
        lines += [BLOCK, ""]
        start = len(lines) - 2
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    block = lines[start + 1:end]
    present = "\n".join(block)
    for heading, bullets in groups.items():
        fresh = [b for b in bullets if b not in block and not (href_of(b) and href_of(b) in present)]
        if not fresh:
            continue
        marker = f"### {heading}"
        at = next((i for i, l in enumerate(block) if l.strip() == marker), None)
        if at is None:
            while block and not block[-1].strip():
                block.pop()
            block += ["", marker, "", *fresh, ""]
        else:
            after = at + 1
            while after < len(block) and not block[after].startswith("### "):
                after += 1
            while after > at + 1 and not block[after - 1].strip():
                after -= 1
            block[after:after] = ["", *fresh] if after == at + 1 else fresh
        present = "\n".join(block)
    while len(block) > 1 and not block[-1].strip() and not block[-2].strip():
        block.pop()
    if end < len(lines) and block and block[-1].strip():
        block.append("")
    return "\n".join(lines[:start + 1] + block + lines[end:]).rstrip("\n") + "\n"


def backfill(vault: Path, app: str) -> dict[str, int]:
    """Fill the daily notes from `<app>/changelog.md`; returns {date: lines added}."""
    vault = Path(vault)
    days = parse_changelog((vault / app / "changelog.md").read_text(encoding="utf-8"))
    added: dict[str, int] = {}
    for date, groups in days.items():
        built: dict[str, list[str]] = {}
        for heading, items in groups.items():
            for title, href in items:
                commit = commit_of(vault / app / href)
                built.setdefault(heading or "Other", []).append(
                    f"- {title}{f' ({commit})' if commit else ''} - [detail](../{app}/{href})")
        note = vault / "daily-journal" / f"{date}.md"
        old = note.read_text(encoding="utf-8") if note.is_file() else ""
        new = merge_block(old, built)
        if new != old:
            note.parent.mkdir(parents=True, exist_ok=True)
            note.write_text(new, encoding="utf-8")
            added[date] = new.count("\n- ") - old.count("\n- ")
    return added


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("app", help="the vault folder, such as comfy-refuge or apps/timelogger")
    parser.add_argument("--vault", type=Path, default=DEFAULT_VAULT)
    args = parser.parse_args(argv)
    added = backfill(args.vault, args.app)
    for date, count in added.items():
        print(f"{date}: {count} line(s) added")
    if not added:
        print("Nothing to add.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
