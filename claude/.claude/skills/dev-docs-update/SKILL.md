---
name: dev-docs-update
description: How to keep the dev_docs Obsidian vault up to date as work is done in a repo: a changelog that is also the daily work log, one entry file per change, requirement files with built and verified fields, and never committing the vault. Load after a commit, when asked to update or log to the dev_docs, or when starting the same pattern for another repo.
---

# Updating dev_docs

The vault is `/mnt/c/Users/mikew/repos/dev_docs`, an Obsidian vault. Each app or repo has a folder at `apps/<app>/`. Comfy Refuge (`apps/comfy-refuge/`) is the model for the pattern; read its `process.md` before the first update in a session.

## Rules

- **Add the day's work log line first**, with the `work-log` skill (a line in the `## Work log` block of today's daily note). The changelog entry below is the detail that line links to.

- **Edit files only. Never commit in the vault.** A sync tool commits it as "vault backup" commits. Skip the commit step even when commits were asked for in the other repos in the same turn.
- **The changelog is the user's daily work log**, not only the app's implemented changes. A commit that is not strictly the app's own work, or a planning item (a requirement logged, a Gitea issue filed), still gets an entry.
- **Add the entry after every commit** in a repo that has a vault folder, and when work is logged that has no commit.
- Say what is built and what was seen working. **Built** means committed. **Verified** means someone saw it work, with who, when and what. `no` is the default. Never write "works" for something only tested in code.
- No em-dashes. No `<br/>` in a mermaid chart. Links between vault pages are standard Markdown links, because the user reads them on Gitea.
- Dates in a requirement note are written `Update YYYY-MM-DD:`, newest last.

## The changelog

`apps/<app>/changelog.md` lists entries under a `## YYYY-MM-DD` heading, oldest first, and inside each date under a `### <codebase>` heading. Comfy Refuge's order: comfy-refuge (app), Refuge-HQ-Image-Saver (node), Pipeline, ComfyUI-WorkflowOrganizer-Refuge, comfy-workflows, then `### Planning (requirements and issues)` for items with no commit. Each line is a link, with no repo suffix: `- [Title](changelog/<slug>.md)`.

Work that is built but not committed goes under `## Built, not committed`, and moves to its date once committed.

Each change is a file `apps/<app>/changelog/<slug>.md`, the slug starting with the codebase (`app-`, `node-`, `pipeline-`, `planning-`):

```
# <Title: the capability, as in the commit title>

Repo: <repo>. Commit: <hash, hash>.
Requirements: [C2.18](../requirements/C2.18-....md)

### UI Changes

- What the user sees or does now. Say if it has not been seen working.

### Technical Changes

- Files and the mechanism, what is not done, and what is unchecked.
```

For a change with no commit, write `Commit: none` and say why. `### UI Changes` comes before `### Technical Changes`, always.

## Requirements

Each requirement is a file in `apps/<app>/requirements/<ID>-<slug>.md`, with front matter `id`, `type` (UI or Non-UI), `status` (Gap, Partial, Built), `tags`, `built` (repo and commit hashes, or "none"), `verified` ("no" or who, when, what), `issue` (a link or "none") and `changelog` (the entry slugs). The body has the one-line requirement, a Type/Status/Group/Note list, and `Delivered by`, `Depends on` and `Needed by` lists. New IDs continue their group (C2.18 follows C2.17). Add a line for it to `requirements.md` by hand, since the map script does not add lines.

After a commit: add the hash to `built`, the entry to `changelog`, set the status, set `verified` only when seen working, then run `python3 visualizations/requirements-map.py` in the app's vault folder. That rebuilds the map and the board and fixes the index checkboxes.

## In a repo with no vault folder yet

Ask the user for the folder name, then create `apps/<app>/changelog.md`, `changelog/` and, if the repo has requirements, `requirements/`, copying the Comfy Refuge layout. Do not copy its content.

## Gitea issues

An issue is filed only when the user says so. When one is filed, put its URL in the requirement's `issue` field and log it as a planning entry. The `submit-gitea-issue` skill files it, after the title, body and repo are confirmed.
