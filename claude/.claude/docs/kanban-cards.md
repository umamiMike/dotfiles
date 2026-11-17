# Kanban cards and agents

When I say to start agents on the cards of a board list, in any project:

- One agent per card in the list I name, and only that list. Read the list first and say how many cards. If the list changed while I was working, say so and ask.
- Each card becomes its own note, the way the Kanban plugin does it, in the board's new-note folder. The note begins with the card's full original text, which is mine: never edit it, add below it. The board line becomes a relative markdown link to the note.
- Name the note with a short title of about four words that says what the work is, for example `Snapshot model folder sync`. Not the issue title, a URL or a sentence. When renaming, change the board link's label and path together and check nothing else links to the old name.
- The agent's work log lives in the same note, under `## Work log` with `### Log` and `### Messages`. Never a separate work log file, and no work log links on the board.
- The agent's report goes in the same note: `## What I found`, `## Changes made (date)`, `## Not done`. Say what was not seen working. Built is not verified.
- Open questions are one bullet each ending ` #ask`. The agent decides none of them.
- Cards stay in the list I named unless I say to move them. If a process moves them, tell me, and put them back when I ask.
- Agents work in their own worktree and branch from remote main, commit locally, and do not push or open a PR unless told. No Co-Authored-By.
- Board edits: check the file's modification time, wait 2 seconds, abort if it changed, change only the card lines, and tell me to reload the board if it may be open.
- My Obsidian vault has the detailed process at `/mnt/c/Users/mikew/repos/dev_docs/docs/agent-card-process.md`. Where it differs from this file, this file wins.
