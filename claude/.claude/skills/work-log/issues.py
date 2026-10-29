"""Add the Gitea issues the user created on a day to that day's `## Work log` block, under "### Issues created".

    python3 issues.py                      # today
    python3 issues.py --date 2026-10-28
    python3 issues.py --vault PATH         # default /mnt/c/Users/mikew/repos/dev_docs

Read-only on Gitea: one search for issues created by the account the pipeline's Gitea library is signed in as (the token is
read by that library, from its own .env, and is never printed). The host is the library's API_URL. Needs the same
REFUGEPIPELINE environment as the other Gitea tools (it falls back to /skynet/Pipeline). A line already in the block is not
added again, so it can be run more than once.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import platform
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import backfill  # noqa: E402

HEADING = "Issues created"


def format_issue(issue: dict, host_url: str) -> str:
    """`- refuge/Pipeline#1054 (closed): the title - [issue](https://host/refuge/Pipeline/issues/1054)`."""
    repo = issue["repository"]["full_name"]
    number = issue["number"]
    state = f" ({issue['state']})" if issue.get("state") and issue["state"] != "open" else ""
    return f"- {repo}#{number}{state}: {issue['title']} - [issue]({host_url}/{repo}/issues/{number})"


def created_on(issues: list[dict], day: dt.date) -> list[dict]:
    """The issues whose creation time falls on `day` in local time, oldest first."""
    kept = []
    for issue in issues:
        made = dt.datetime.fromisoformat(issue["created_at"].replace("Z", "+00:00")).astimezone()
        if made.date() == day:
            kept.append((made, issue))
    return [issue for _, issue in sorted(kept, key=lambda pair: pair[0])]


def fetch_created_since(day: dt.date) -> tuple[str, list[dict]]:
    """(the site's base url, the issues created by the signed-in account since the start of `day`). Read-only."""
    root = os.environ.get("REFUGEPIPELINE") or os.environ.get("refugepipeline") or (
        r"\\skynet\Pipeline" if platform.system() == "Windows" else "/skynet/Pipeline")
    sys.path.append(str(Path(root) / "python"))
    os.environ.setdefault("refugepipeline", root)
    from libraries.gitea.handlers.load_token_constants import load_api_url, load_token

    api, token = load_api_url().rstrip("/"), load_token()
    start = dt.datetime.combine(day, dt.time.min).astimezone().astimezone(dt.timezone.utc)
    params = {"type": "issues", "created": "true", "state": "all", "limit": "50",
              "since": start.strftime("%Y-%m-%dT%H:%M:%SZ")}
    found: list[dict] = []
    page = 1
    while True:
        url = f"{api}/repos/issues/search?{urllib.parse.urlencode({**params, 'page': page})}"
        request = urllib.request.Request(url, headers={"Authorization": f"token {token}", "Accept": "application/json"})
        with urllib.request.urlopen(request, timeout=30) as response:
            batch = json.load(response)
        found += batch
        if len(batch) < 50:
            break
        page += 1
    parts = urllib.parse.urlparse(api)
    return f"{parts.scheme}://{parts.netloc}", found


def add_issues(vault: Path, day: dt.date, issues: list[dict], host_url: str) -> int:
    """Add the issues to the day's note; returns how many lines were added."""
    note = Path(vault) / "daily-journal" / f"{day.isoformat()}.md"
    old = note.read_text(encoding="utf-8") if note.is_file() else ""
    new = backfill.merge_block(old, {HEADING: [format_issue(i, host_url) for i in issues]})
    if new == old:
        return 0
    note.parent.mkdir(parents=True, exist_ok=True)
    note.write_text(new, encoding="utf-8")
    return new.count("\n- ") - old.count("\n- ")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--vault", type=Path, default=backfill.DEFAULT_VAULT)
    parser.add_argument("--date", type=dt.date.fromisoformat, default=dt.date.today())
    args = parser.parse_args(argv)
    host_url, found = fetch_created_since(args.date)
    issues = created_on(found, args.date)
    added = add_issues(args.vault, args.date, issues, host_url)
    print(f"{host_url}: {len(issues)} issue(s) created on {args.date}, {added} line(s) added")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
