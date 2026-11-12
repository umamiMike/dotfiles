---
name: wrap-up
description: One procedure to record a session's work in every place it belongs: the repo's changelog and docs on the branch, the dev_docs vault (work log, the Kanban card note, open threads), memory, and the repo's own skills or CLAUDE.md for reusable gotchas. Routes each fact to one home and calls the skills that already do each part. Load on /wrap-up, or when asked to wrap up, record this session, close out, or "update the docs, memory and skills".
---

# Wrap up

Record what this session produced, once, in the right place. This skill routes. It does not
replace the skills it calls: use them for the format of each write.

## Rules

- **Plan first.** Step 1 ends with the full list of proposed writes. Wait for "go" before writing anything.
- **One home per fact.** A fact goes to the first destination below that fits. Do not copy it into the others.
- **Built is not verified.** Built means committed. Verified means someone saw it work, with who, when and what. Anything only tested in code is written as unverified. Never write "works" for it.
- **The vault is edited, never committed.** A sync tool commits it.
- **Commit repo docs only when asked.** Writing the files on the branch is part of this skill; committing is not.
- No em-dashes. No tables. Each write is brief.
- Never put names, emails, tokens or the contents of a user's files into any destination.

## 1. Gather, then propose

1. Read the state: `git branch --show-current`, `git status --short`, `git log origin/main..HEAD --oneline`, and the PRs or merges the user mentioned. A merged branch is read from `origin/main`.
2. Go back over the session and list, one line each:
   - **Done:** what was built or changed, with commit hashes or PR numbers.
   - **Seen working:** only what someone watched work. Everything else is unverified.
   - **Decided:** choices the user made and what was ruled out.
   - **Open:** unresolved items, who is waiting on whom, and what is still needed from the user.
   - **Corrections and preferences:** how the user wants Claude to work, including a confirmed approach.
   - **Gotchas:** a quirk, command or recipe that cost time to find and would again.
3. Assign each line to a destination (section 2) and show the list grouped by destination, with the exact file for each. Say which lines have no destination and why. Then ask "go?".

## 2. Where each kind of fact goes

First match wins.

1. **A change to this repo's behaviour** goes to the repo's changelog, through the repo's own changelog skill when it has one (this Pipeline repo: `docs/changelog/<branch>.md` and one index line in `docs/changelog.md`). A changed readme or spec the change affects is edited on the branch too. Do not use a generic root `CHANGELOG.md` when the repo's `CLAUDE.md` says the repo does not have one.
2. **What was done today, in any repo** goes to the `work-log` skill (one line in the `## Work log` block of today's daily note, linking the card), then the `dev-docs-update` skill for the dated section in the Kanban card note the work belongs to. The vault changelog entry files and requirement notes are the earlier method and are not added to.
3. **Open threads, decisions and unverified items for an app** go in the card note's `## Not done` and `## Changes made (YYYY-MM-DD)` sections (`apps/<app>/cards/`). Open items are written as who is waiting for what. For the Pipeline repo, which still uses requirement notes, they go as `Update YYYY-MM-DD:` lines in the relevant requirement note, newest last.
4. **How the user wants Claude to work** (a correction, or an approach they confirmed) goes to memory as a `feedback` file, with a **Why:** and a **How to apply:** line.
5. **Who the user is, a project constraint, or where something lives outside the repo** goes to memory as `user`, `project` or `reference`. Convert relative dates to absolute ones.
6. **A reusable recipe or gotcha for one tool or area of a repo** goes in that repo's skill that already covers the area (this Pipeline repo: `troubleshooting-pipeline-issues`, `gitea` and similar), or in the repo's `CLAUDE.md` when it applies to the whole repo. If no skill covers the area, say so in the report and do not invent one without asking.
7. **For the Pipeline repo only, the status of a requirement** goes on the kanban board, `/mnt/c/Users/mikew/repos/dev_docs/apps/pipeline/requirements.md`, as well as in its note (item 3). This is the one exception to "one home per fact": the board is the index, so a card carries only a one-line capability, its status tags and a link to the note, never the detail. See "The Pipeline kanban" below.
8. **Anything the repo or git history already records** (what the code does, past fixes, a commit's content) is not written anywhere. Say so in the report.

## The Pipeline kanban

`dev_docs/apps/pipeline/requirements.md` is an Obsidian Kanban board. Each `## Heading` is a column and each `- [ ]` or `- [x]` line is a card. Read the whole file first, since the user reorganises it by hand. Propose card changes in step 1 like any other write.

- **Find the card before adding one.** Match on the note link or the capability's words. Update the card that is there. Never add a second card for the same thing.
- **Tick and tag by what is true.** `- [x]` with `#done #unverified` when it is built and merged but nobody has seen it work. `#done` alone only when someone saw it work, which the note says. `#partial` when part is built. `#open` when none is.
- **A new open item** (an unresolved problem, a question waiting on the user, a thing still to try) is a new `- [ ]` card with `#open`, in the column for its area.
- **Link the note.** A card for a capability that has a note links it: `[text](requirements/<note>.md)` or `capabilities/<note>.md`, with spaces written `%20`.
- **Columns:** use the existing ones (`Update Local Pipeline`, `Capabilities`, `Features`, `Event Log`, `Task Navigator`, `Done` and the others in the file). Put a card in the column for its area. A card the user already placed stays where they put it, even when it is now done. Do not add, rename, reorder or collapse a column, and do not move cards between columns on your own.
- **Leave the footer alone.** The block from `%% kanban:settings` to the closing `%%` is rewritten by Obsidian. Never edit it.
- **Edit only, never commit.** Keep card text short and in the board's voice, with no em-dashes.

## 3. Write

After "go", in this order: repo docs on the branch, vault (the daily note, the card note, then the Pipeline kanban), memory, repo skills.

- **Memory.** Memory is `~/.claude/projects/<project>/memory/`. Check for an existing file that covers the fact and update it instead of adding a duplicate. Delete a memory that turned out to be wrong. One fact per file, with the frontmatter from the memory instructions, and one line added to `MEMORY.md` per new file.
- **Repo skills.** Edit the existing `SKILL.md`. Keep the same voice and keep it short. A recipe states the command and the one thing that is easy to get wrong.
- Re-read each file you edited only when the edit could have missed. Do not re-read to confirm a write that reported success.

## 4. Report

Finish with brief bullets, no summary of the whole session:

- **Written:** each file and what went in it, including each kanban card added or changed and its column.
- **Not written:** each line with no destination, and the reason.
- **Unverified:** what was built and never seen working.
- **Still open:** what is waiting on the user.
- **Uncommitted:** repo files written on the branch, and the vault edits that the sync tool will pick up.
