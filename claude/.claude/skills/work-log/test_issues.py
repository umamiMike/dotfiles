import datetime as dt

import issues

HOST = "https://git.example"


def issue(number, title, created, state="open", repo="refuge/Pipeline"):
    return {"number": number, "title": title, "created_at": created, "state": state, "repository": {"full_name": repo}}


def test_an_open_issue_is_a_line_with_its_repo_number_and_link_and_a_closed_one_says_so():
    assert issues.format_issue(issue(1056, "Failing Turnaround Draft", "x"), HOST) == (
        "- refuge/Pipeline#1056: Failing Turnaround Draft - [issue](https://git.example/refuge/Pipeline/issues/1056)")
    assert "#1054 (closed): " in issues.format_issue(issue(1054, "T", "x", state="closed"), HOST)


def test_only_issues_created_on_the_day_are_kept_oldest_first():
    day = dt.date(2026, 10, 28)
    noon = dt.datetime(2026, 10, 28, 12, 0).astimezone().astimezone(dt.timezone.utc).isoformat()
    morning = dt.datetime(2026, 10, 28, 8, 0).astimezone().astimezone(dt.timezone.utc).isoformat()
    before = dt.datetime(2026, 10, 27, 23, 0).astimezone().astimezone(dt.timezone.utc).isoformat()
    kept = issues.created_on([issue(2, "noon", noon), issue(1, "morning", morning), issue(0, "yesterday", before)], day)
    assert [i["number"] for i in kept] == [1, 2]


def test_the_issues_go_into_the_block_under_one_heading_and_a_second_run_adds_nothing(tmp_path):
    day = dt.date(2026, 10, 28)
    note = tmp_path / "daily-journal" / "2026-10-28.md"
    note.parent.mkdir()
    note.write_text("My text.\n\n## Work log\n\n### Pipeline\n\n- A commit (abc1234)\n")
    found = [issue(1055, "Draft script", "x"), issue(142, "No data logged", "x", repo="refuge/timelogger")]
    assert issues.add_issues(tmp_path, day, found, HOST) == 2
    text = note.read_text()
    assert text.startswith("My text.\n\n## Work log\n\n### Pipeline\n\n- A commit (abc1234)\n")
    assert "### Issues created\n\n- refuge/Pipeline#1055: Draft script - [issue]" in text
    assert "- refuge/timelogger#142: No data logged - [issue]" in text
    assert issues.add_issues(tmp_path, day, found, HOST) == 0
