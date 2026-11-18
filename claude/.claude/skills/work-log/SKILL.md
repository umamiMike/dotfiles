---
name: work-log
description: Keep the daily work log in the dev_docs vault across every repo, and build the weekly log from it. After a commit or any piece of work in any repo, add a line to today's daily note under "Work log". Load after a commit, when work with no commit is worth logging (a meeting, a plan, an issue), or when asked for a daily or weekly log.
---

# Work log

The user's daily work log is the `## Work log` block of the day's note in the dev_docs vault, `/mnt/c/Users/mikew/repos/dev_docs/daily-journal/YYYY-MM-DD.md`. Work in any repo, not only Comfy Refuge, goes there, so one note shows the whole day. The weekly log is built from the daily notes.

## Rules

- **Edit the vault only. Never commit in it.** A sync tool commits it.
- **Only touch the `## Work log` block.** The rest of a daily note is the user's own writing. Create the note with just the block when the day's note is missing.
- No em-dashes. Links are standard Markdown, relative to `daily-journal/` (so `../<folder>/changelog/<slug>.md`, where `<folder>` is the repo's vault folder from `work-log-repos.md`).
- Say what is built and what was seen working. Never write "works" for something only tested in code.
- Keep each line short: the capability, the commit hash, and the detail link. No branch names, rebase or push state, test methods, or lists of what was and was not run. A line that needs more than that belongs in the card note.

## After a commit, or other work worth keeping

1. Find the repo in `dev_docs/work-log-repos.md`. It gives the heading to use and the vault folder. That is either an epic folder at the vault root, such as `comfy-refuge/`, which holds the changelog and requirements for work across several repos, or an app folder `apps/<app>/`. A repo that is not there: ask the user for the heading and the folder (or "none"), then add it to that note.
2. Add a line under the repo's `### <heading>` in today's block, creating the heading and the block if they are missing:

```
## Work log

### comfy-refuge (app)

- A user can see a release tag in the version badge (4c12434) - [detail](../apps/comfy%20standalone/cards/version%20badge.md)
```

The text is the commit's title, the capability in the commit-message style. The parentheses hold only the short commit hash, and the PR number once it is merged (`2b0f4523, #1087`), or are left out for work with no commit. Nothing else goes in them. The detail link points at the Kanban card note the work belongs to, and is there only when there is one.
   **Pipeline tool sub-headings.** The `### Pipeline` repo holds many tools, so do your best to group its lines under a `#### <tool>` sub-heading, named as the user names the tool:

```
   ### Pipeline

   #### Event Log Viewer

   - The Event Log Viewer user list can now be searched by typing ([2b0f4523](https://dev.rocketchat.app/refuge/pipeline/commit/2b0f4523f4d9a3fc81b5d1e03ef120e65b36fa2b), #1087)

   #### Update Local Pipeline

   - Each finished sync shows its own toast ([e86108a7](https://dev.rocketchat.app/refuge/pipeline/commit/e86108a744142550ab3c69b9a77afc7b3ff6e972))

   #### Task Navigator

   - Max Task Navigator events log under dcc "max" again ([62d3ec19](https://dev.rocketchat.app/refuge/pipeline/commit/62d3ec19df773a9a6d69d001b76f1629a642cba4), #1089)
   ```

   - Take the tool from the commit's scope (`feat(TaskManager)`), the files it touched (`apps/TaskManager` is Task Navigator, `python/utilities/update_local_pipeline.py` and `python/libraries/features` are Update Local Pipeline, `apps/EventLogViewer`, `libraries/shared_event_log` and the viewer dialog are Event Log Viewer), or what the work was about.
   - Reuse a sub-heading that is already in the note, and add a new one only when a tool has a line to put under it. Name a new tool the way the repo's folder or the user calls it.
   - A line that fits no tool goes at the top of the repo's section, above its sub-headings.
   - Other repos have one app each, so they get no sub-headings.
   - `weekly.py` ignores `####` lines. The weekly log still groups by repo and day, and each bullet keeps its text.
3. Also follow the `dev-docs-update` skill: append a dated section to the card note the work belongs to. The work log line is the index, and the card note is the detail. The vault changelog entry files and requirement notes are not added to.
=======
- A user can see a release tag in the version badge (4c12434) - [detail](../comfy-refuge/changelog/app-version-badge-tag.md)
```

   The text is the commit's title, the capability in the commit-message style. The parentheses hold the short commit hash, or are left out for work with no commit. The detail link is there only when a detail entry exists.
3. If the repo has a vault folder with a changelog, also follow the `dev-docs-update` skill (the entry file, the changelog link, the requirement files). The work log line is the index, and the changelog entry is the detail.
4. Work with no commit (a meeting, a plan, a requirement logged) goes under `### Planning`, or the repo's heading if it belongs to one.
   The Gitea issues the user creates go under `### Issues created`, one line each. Run `python3 ~/.claude/skills/work-log/issues.py` (or `--date YYYY-MM-DD`). It is read-only on Gitea, asks for the issues created by the signed-in account, adds the lines to that day's block, and can be run again without adding twice.
5. Do not add the same line twice. Check the block first, by the commit hash or the title.

## Weekly log

The user meets on Wednesdays to talk about pipeline work, so the log runs from one Wednesday meeting to the next. A period is the seven days Thursday to Wednesday, ending on the Wednesday meeting, so a Wednesday's own work is in the log that ends on it. When asked for the weekly log, or before a Wednesday meeting, run:

```
python3 ~/.claude/skills/work-log/weekly.py                      # the period ending on the next Wednesday (today, if it is one)
python3 ~/.claude/skills/work-log/weekly.py --date 2026-10-28    # the period that day is in
python3 ~/.claude/skills/work-log/weekly.py --since 2026-10-21   # everything from that day to the end of the period, in one file
```

It writes `dev_docs/worklogs/YYYY-MM-DD.md`, named for the Wednesday it ends on (a `--since` file is `<since>_to_<end>.md`), grouped by repo and then by day, from the daily notes' blocks. It only reads the daily notes. Say where it wrote the file, and that it is edited only, not committed.

## Backfilling from a changelog

To fill past days from a changelog (`<folder>/changelog.md`, such as `comfy-refuge/changelog.md`), run `python3 ~/.claude/skills/work-log/backfill.py <folder>`. It adds each dated entry to that day's block, with the commit read from the entry file, makes a note that is missing with just the block, never touches text outside the block, and skips a line whose link is already there, so it can be run again.

## Never

- Rewrite a daily note outside the `## Work log` block.
- Put credentials, tokens or personal data in a line.
- A `Co-Authored-By` trailer or a line crediting Claude.
