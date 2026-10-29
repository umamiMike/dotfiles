import datetime as dt
import importlib.machinery
import importlib.util
import zipfile
from pathlib import Path

import pytest

SCRIPT = Path(__file__).parent.parent / ".local" / "bin" / "seedfiles-snapshot"
loader = importlib.machinery.SourceFileLoader("seedfiles_snapshot", str(SCRIPT))
snap = importlib.util.module_from_spec(importlib.util.spec_from_loader("seedfiles_snapshot", loader))
loader.exec_module(snap)


@pytest.fixture(autouse=True)
def _no_log(monkeypatch, tmp_path):
    monkeypatch.setattr(snap, "LOG", tmp_path / "state" / "log.txt")


def seed(tmp_path):
    source = tmp_path / "seedfiles"
    (source / "Templates").mkdir(parents=True)
    (source / "Readme.md").write_text("hello")
    (source / "Templates" / "a.nk").write_text("nuke")
    (source / "Thumbs.db").write_text("cache")
    (source / "Templates" / "THUMBS.DB").write_text("cache")
    dest_parent = tmp_path / "snapshots"
    dest_parent.mkdir()
    return source, dest_parent / "seedfiles"


def test_a_snapshot_zips_the_files_with_relative_names_and_leaves_out_thumbs_db(tmp_path):
    source, dest = seed(tmp_path)
    assert snap.run(source, dest, 8, dt.date(2026, 11, 1)) == 0
    with zipfile.ZipFile(dest / "seedfiles_2026-11-01.zip") as archive:
        assert sorted(archive.namelist()) == ["Readme.md", "Templates/a.nk"]
        assert archive.read("Templates/a.nk") == b"nuke"
    assert not list(dest.glob("*.partial"))


def test_a_second_run_in_the_same_iso_week_does_nothing_and_a_new_week_makes_a_new_zip(tmp_path):
    source, dest = seed(tmp_path)
    snap.run(source, dest, 8, dt.date(2026, 11, 1))           # a Sunday, the end of ISO week 44
    assert snap.run(source, dest, 8, dt.date(2026, 10, 28)) == 0   # a Wednesday of the same week
    assert [p.name for _, p in snap.snapshots(dest)] == ["seedfiles_2026-11-01.zip"]
    snap.run(source, dest, 8, dt.date(2026, 11, 8))
    assert len(snap.snapshots(dest)) == 2


def test_only_the_newest_keep_snapshots_are_kept_and_other_files_are_left_alone(tmp_path):
    source, dest = seed(tmp_path)
    dest.mkdir()
    for day in ("2026-10-04", "2026-10-11", "2026-10-18", "2026-10-25"):
        (dest / f"seedfiles_{day}.zip").write_text("old")
    (dest / "notes.txt").write_text("mine")
    (dest / "seedfiles_2026-10-04.zip.bak").write_text("mine")
    snap.run(source, dest, 3, dt.date(2026, 11, 1))
    assert [p.name for _, p in snap.snapshots(dest)] == ["seedfiles_2026-10-18.zip", "seedfiles_2026-10-25.zip", "seedfiles_2026-11-01.zip"]
    assert (dest / "notes.txt").exists() and (dest / "seedfiles_2026-10-04.zip.bak").exists()


def test_a_missing_or_empty_source_and_a_missing_destination_parent_are_errors_that_write_nothing(tmp_path):
    source, dest = seed(tmp_path)
    assert snap.run(tmp_path / "nope", dest, 8, dt.date(2026, 11, 1)) == 1
    empty = tmp_path / "empty"
    empty.mkdir()
    assert snap.run(empty, dest, 8, dt.date(2026, 11, 1)) == 1
    assert snap.run(source, tmp_path / "no_parent" / "seedfiles", 8, dt.date(2026, 11, 1)) == 1
    assert not dest.exists() and not (tmp_path / "no_parent").exists()


def test_a_failed_write_leaves_no_partial_file_and_a_dry_run_writes_nothing(tmp_path, monkeypatch):
    source, dest = seed(tmp_path)
    assert snap.run(source, dest, 8, dt.date(2026, 11, 1), dry_run=True) == 0
    assert not dest.exists()

    def boom(self, *a, **k):
        raise OSError("disk full")
    dest.mkdir()
    monkeypatch.setattr(zipfile.ZipFile, "write", boom)
    assert snap.run(source, dest, 8, dt.date(2026, 11, 1)) == 1
    assert list(dest.iterdir()) == []
