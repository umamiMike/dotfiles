---
name: dev-docs-update
description: How to record work in the dev_docs Obsidian vault: one note per Kanban card, with a dated section appended after each commit, linked from the daily work log line, and never committing the vault. The repo's own changelog still happens in the repo. Load after a commit, when asked to update or log to the dev_docs, or when asked to update a card.
---

# Updating dev_docs

The vault is `/mnt/c/Users/mikew/repos/dev_docs`, an Obsidian vault. An app's folder at `apps/<app>/` has a Kanban board (`<app>-board.md` or similar) whose cards are notes in `apps/<app>/cards/`. Work is recorded in the card note it belongs to. The card note is the one place the user links other docs to.

## Rules

- **Add the day's work log line first**, with the `work-log` skill (a line in the `## Work log` block of today's daily note). Its detail link points at the card note.
- **Edit files only. Never commit in the vault.** A sync tool commits it as "vault backup" commits. Skip the commit step even when commits were asked for in the other repos in the same turn.
- **The repo's own changelog is separate and still required.** It is written in the repo, on the branch, by the repo's own skill or rule. The card note links to it and does not copy it.
- **The user names the card.** Use the card the user names, or the one the session or feature doc is named after. If none is named and none clearly fits, ask which card. Never create a card or move one on the board unasked.
- **Never edit the user's own text in a card.** Their notes, screenshots and links stay as written. Add below them.
- Say what is built and what was seen working. **Built** means committed. **Verified** means someone saw it work, with who, when and what. Anything only tested in code is written as not seen. Never write "works" for it.
- No em-dashes. No `<br/>` in a mermaid chart. No tables. Links between vault pages are standard Markdown links with spaces written `%20`, because the user reads them on Gitea.

## The card note

After a commit, or other work worth keeping, append to the card note a section headed `## Changes made (YYYY-MM-DD)`. If the card already has a section for that date, add to it. Keep it short, in this order:

- The commit hash, the branch and whether it is pushed, and a link to the repo's changelog fragment or entry.
- What the user sees or does now, as bullets. Say what was seen working and what was not.
- Decisions made and what was ruled out, when there were any.

Then a `## Not done` section (or add to the one there) with what is left, what was not checked, and what is waiting on the user. Link other vault notes or repo docs where they help.

A card note that does not exist yet is created only when the user asks for it. Its title is the card's text.

## Older notes

An app's `changelog.md`, its `changelog/` entry files and its `requirements/` notes are the earlier method. Leave them as they are. Do not add new entries to them and do not run `requirements-map.py` unless the user asks. A card that links to an older requirement note keeps the link.

## Gitea issues

An issue is filed only when the user says so. Link its URL from the card note and log it under `### Issues created` with the `work-log` skill. The `submit-gitea-issue` skill files it, after the title, body and repo are confirmed.
