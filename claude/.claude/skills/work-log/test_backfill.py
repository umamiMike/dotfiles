import backfill

CHANGELOG = """# Changelog

## 2026-10-21

### comfy-refuge (app)

- [Add users from the logs](changelog/app-add-users.md)

### Planning (requirements and issues)

- [Three ideas logged](changelog/planning-ideas.md)

## Built, not committed

### comfy-workflows

- [Not dated](changelog/skip.md)
"""


def make(tmp_path):
    app = tmp_path / "apps" / "x"
    (app / "changelog").mkdir(parents=True)
    (app / "changelog.md").write_text(CHANGELOG)
    (app / "changelog" / "app-add-users.md").write_text("# T\n\nRepo: app. Commit: e5a608e, 9de0f05.\n")
    (app / "changelog" / "planning-ideas.md").write_text("# T\n\nRepo: dev_docs. Commit: none.\n")
    return tmp_path


def test_the_dated_sections_are_read_with_their_headings_and_the_undated_ones_skipped():
    days = backfill.parse_changelog(CHANGELOG)
    assert days == {"2026-10-21": {
        "comfy-refuge (app)": [("Add users from the logs", "changelog/app-add-users.md")],
        "Planning": [("Three ideas logged", "changelog/planning-ideas.md")],
    }}


def test_the_commit_is_read_from_the_entry_and_none_means_no_commit(tmp_path):
    make(tmp_path)
    app = tmp_path / "apps" / "x" / "changelog"
    assert backfill.commit_of(app / "app-add-users.md") == "e5a608e, 9de0f05"
    assert backfill.commit_of(app / "planning-ideas.md") is None
    assert backfill.commit_of(app / "missing.md") is None


def test_a_missing_note_is_made_with_just_the_block_and_a_second_run_adds_nothing(tmp_path):
    make(tmp_path)
    assert backfill.backfill(tmp_path, "apps/x") == {"2026-10-21": 2}
    text = (tmp_path / "daily-journal" / "2026-10-21.md").read_text()
    assert text.startswith("## Work log\n\n### comfy-refuge (app)\n\n- Add users from the logs (e5a608e, 9de0f05) - [detail](../apps/x/changelog/app-add-users.md)")
    assert "### Planning\n\n- Three ideas logged - [detail]" in text
    assert backfill.backfill(tmp_path, "apps/x") == {}


def test_an_existing_note_keeps_its_own_text_and_an_existing_block_keeps_its_lines(tmp_path):
    make(tmp_path)
    note = tmp_path / "daily-journal" / "2026-10-21.md"
    note.parent.mkdir()
    note.write_text("My own text.\n\n## Work log\n\n### comfy-refuge (app)\n\n- Mine - [detail](../apps/x/changelog/other.md)\n\n## After\n\nkept\n")
    backfill.backfill(tmp_path, "apps/x")
    text = note.read_text()
    assert text.startswith("My own text.\n\n## Work log\n\n### comfy-refuge (app)\n\n- Mine - [detail](../apps/x/changelog/other.md)\n- Add users")
    assert "\n## After\n\nkept\n" in text and "### Planning" in text.split("## After")[0]


def test_a_line_already_in_the_block_with_another_title_is_not_added_again(tmp_path):
    make(tmp_path)
    note = tmp_path / "daily-journal" / "2026-10-21.md"
    note.parent.mkdir()
    note.write_text("## Work log\n\n### comfy-refuge (app)\n\n- My own words, tagged v0.1.0 - [detail](../apps/x/changelog/app-add-users.md)\n")
    backfill.backfill(tmp_path, "apps/x")
    text = note.read_text()
    assert text.count("app-add-users.md") == 1 and "My own words" in text and "Add users from the logs" not in text
