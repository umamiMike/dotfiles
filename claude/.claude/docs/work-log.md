# Work log

- The user keeps one daily work log, in the `## Work log` block of `dev_docs/daily-journal/YYYY-MM-DD.md`, for work in every repo, not only the one open now.
- After a commit, or after other work worth keeping (a meeting, a plan, an issue), follow the `work-log` skill: add one line to today's block under the repo's heading, linking the Kanban card note the work belongs to.
- Each Kanban card is one note in the vault. After a commit, follow the `dev-docs-update` skill: append a dated section to that card's note. The repo's own changelog still happens in the repo. The vault changelog entry files and requirement notes are the earlier method and are not added to.
- The vault is edited, never committed. A sync tool commits it.
- The user meets on Wednesdays about pipeline work. The log from one Wednesday meeting to the next (Thursday to Wednesday) is built from the daily notes by the skill's `weekly.py`, on request.
