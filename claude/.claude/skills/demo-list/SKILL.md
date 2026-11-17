---
name: demo-list
description: Generates a markdown checklist of what to demo in a screencast recording of the current branch's changes, ordered Setup → Happy Path → Edge Cases. Sourced primarily from docs/changelog/ fragments added on this branch, falling back to the git diff/commit log against main where the changelog is thin or missing. Load on /demo-list, or when asked to prepare a demo/screencast list for the current branch.
---

# Generating a branch demo list

Produces a markdown bulleted list of what to show when recording a
screencast demoing the current branch's changes, grouped under headers
in user-facing-flow order: Setup, Happy Path, Edge Cases.

## Procedure

1. **Determine the branch.**
   - `git branch --show-current`. If it's `main`, stop and tell the
     user there's nothing to diff — this skill is for feature/fix
     branches.

2. **Check staleness against `main`.**
   - `git fetch origin main` (if a remote exists) then
     `git rev-list --count HEAD..main` to see how far behind the
     branch is.
   - If the count is greater than 0, include a note at the top of the
     generated output reminding the user they may want to rebase onto
     `main` before recording, since the diff may not reflect the
     latest `main`.

3. **Gather the primary source: `docs/changelog/` fragments added on
   this branch.**
   - Lucifer's changelog is one fragment file per branch/entry under
     `docs/changelog/<name>.md`, linked from the `docs/changelog.md`
     index (see the `changelog` skill). Find fragments this branch
     added: `git diff main...HEAD --name-only --diff-filter=A --
     docs/changelog/`.
   - Read each one. Entries follow the fragment template: a title
     `H1`, then `### UI Changes` and `### Technical Changes` sections.
     Prefer `### UI Changes` content for demo-worthy items — that's
     what's visible on screen. Pull from `### Technical Changes` only
     when there's nothing else to describe a change to demo.

4. **Gather the supplementary/fallback source.**
   - `git diff main...HEAD` (full code diff, excluding `docs/` and
     `.claude/` — see step 4b) and `git log main..HEAD --oneline`
     (commit messages).
   - Use these to fill in demo items the changelog fragments don't
     cover in enough detail, or as the sole source per step 5.

4b. **Sanity-check the changelog fragments against the real code diff
    — watch for a bulk changelog migration/reorg bundled into this
    branch.**
   - If a changelog restructuring (e.g. splitting one monolithic file
     into per-entry fragments) ever happens on the same branch as real
     feature work, step 3 will surface far more "added" fragments than
     this branch actually introduced — most of them describing
     already-shipped history that just moved to a new file path, not
     new work.
   - Sign this has happened: the fragment count from step 3 is much
     larger than `git log main..HEAD --oneline | wc -l`, or fragments
     reference files nothing in the real code diff touches.
   - If so, filter: keep only fragments whose own file-list (the
     parenthetical line under the title) names at least one path that
     also appears in `git diff main...HEAD --stat -- . ':!docs/changelog*'
     ':!docs/superpowers*' ':!.claude'` — i.e. the fragment's claimed
     change is actually reflected in the branch's real code diff.

5. **Handle a missing changelog entry.**
   - If step 3 produces no added fragments at all, build the list
     entirely from step 4's diff/commits instead, and add an explicit
     note in the output: `> **Changelog gap:** no docs/changelog/
     entry found for this branch — consider adding one (see the
     changelog skill).`

6. **Assemble the list.**
   - Group items under three headers, in this order:
     - `## Setup` — anything needed before the demo starts (state to
       set up, a pass/project to open, a flag to enable).
     - `## Happy Path` — the main new/changed behavior working as
       intended.
     - `## Edge Cases` — error handling, fallback behavior, edge
       conditions the branch's diff/changelog touches.
   - Each bullet is a single short line — no step-by-step instructions,
     just what to show (e.g., `- Show lazy loading of All Passes —
     only the current pass eager-loads`).
   - Omit a header entirely if nothing on this branch fits it (don't
     leave it as an empty section).

7. **Determine the destination path.**
   - Default: `.claude/demos/<branch-name>.md` in the current repo.
   - Ask the user to confirm this path or provide a different one
     (which may be outside the repo, e.g. a personal notes vault).
   - Create the destination directory if it doesn't exist.

8. **Write the file and report its path.**
   - Do not print the full list a second time in chat if it was just
     written to a file — report the path and a one-line summary of
     what it covers.

## What this skill does not do

- Never edits anything under `docs/changelog/` or `docs/changelog.md`.
  If the generated list looks wrong or incomplete, that's a signal for
  the user to go fix the changelog separately (see the `changelog`
  skill) — not something this skill does automatically.
- Never writes detailed click-by-click steps — one-liners only.
