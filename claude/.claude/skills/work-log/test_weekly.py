import datetime as dt

import weekly

MON = """Some free text.

## Work log

### comfy-refuge (app)

- Shows renders (c91eac4) - [detail](../apps/comfy-refuge/changelog/app-ml-task-renders.md)

### Planning

- Requirements updated

## Other heading

- not a work log line
"""
WED = """## Work log

### comfy-refuge (app)

- Badge shows a tag (4c12434)
"""
THU = """## Work log

### Pipeline

- Thursday work
"""


def vault(tmp_path):
    journal = tmp_path / "daily-journal"
    journal.mkdir()
    (journal / "2026-10-21.md").write_text(WED.replace("Badge shows a tag (4c12434)", "Previous Wednesday"))
    (journal / "2026-10-22.md").write_text(THU)
    (journal / "2026-10-26.md").write_text(MON)
    (journal / "2026-10-27.md").write_text("no block here\n")
    (journal / "2026-10-28.md").write_text(WED)
    return tmp_path


def test_the_block_is_read_by_repo_and_stops_at_the_next_heading():
    assert weekly.extract_work_log(MON) == {
        "comfy-refuge (app)": ["- Shows renders (c91eac4) - [detail](../apps/comfy-refuge/changelog/app-ml-task-renders.md)"],
        "Planning": ["- Requirements updated"],
    }
    assert weekly.extract_work_log("no block\n") == {}


def test_a_period_ends_on_the_wednesday_meeting_and_starts_on_the_thursday_before():
    assert weekly.period_end(dt.date(2026, 10, 28)) == dt.date(2026, 10, 28)  # a Wednesday is its own period's end
    assert weekly.period_end(dt.date(2026, 10, 29)) == dt.date(2026, 11, 4)   # the Thursday starts the next period
    assert weekly.period_end(dt.date(2026, 10, 26)) == dt.date(2026, 10, 28)
    days = weekly.period_days(dt.date(2026, 10, 28))
    assert (days[0], days[-1], len(days)) == (dt.date(2026, 10, 22), dt.date(2026, 10, 28), 7)


def test_the_log_groups_by_repo_then_day_and_leaves_out_the_previous_wednesday(tmp_path):
    text = weekly.build_log(vault(tmp_path), weekly.period_days(dt.date(2026, 10, 28)))
    assert text.startswith("# Work log 2026-10-22 to 2026-10-28 (Thu to Wed)")
    app = text.index("## comfy-refuge (app)")
    assert text.index("### 2026-10-26 (Mon)", app) < text.index("### 2026-10-28 (Wed)", app)
    assert "- Badge shows a tag (4c12434)" in text and "## Planning" in text and "- Thursday work" in text
    assert "Previous Wednesday" not in text and "not a work log line" not in text and "no block here" not in text


def test_since_makes_one_file_from_that_day_to_the_end_of_the_period(tmp_path):
    target = weekly.write_log(vault(tmp_path), dt.date(2026, 10, 28), since=dt.date(2026, 10, 21))
    assert target == tmp_path / "worklogs" / "2026-10-21_to_2026-10-28.md"
    assert "Previous Wednesday" in target.read_text()


def test_writing_names_the_file_for_the_wednesday_and_a_period_with_no_block_writes_nothing(tmp_path):
    target = weekly.write_log(vault(tmp_path), dt.date(2026, 10, 26))
    assert target == tmp_path / "worklogs" / "2026-10-28.md" and target.is_file()
    assert weekly.write_log(tmp_path, dt.date(2026, 12, 1)) is None
