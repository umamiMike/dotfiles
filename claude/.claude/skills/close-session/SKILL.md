---
name: close-session
description: Make the current Claude Code session safe to delete. Updates the CLAUDE.md files, skills and memory of every repo the session touched, writes one session record to the vault's sessions folder, adds one index line to today's daily note, and checks the PR branch and its worktrees for work that would be lost. Load on /close-session, or when asked to wrap up, close, clean up or delete a session without losing context.
---

# Close a session

The aim: after this runs, the session can be deleted and nothing important is only in the conversation. There is one record, in one place, and one index line in the daily note. The user should never have to remember where something was logged.

## Rules

- **The vault is edited only. Never commit in it.** A sync tool commits it.
- **Never commit in any repo.** The user commits. Leave every edit uncommitted and list it.
- **Do not invent.** Record only what was done, decided or established this session. Cross-check the conversation against `git status` and `git log`, which are ground truth.
- **Built is not verified.** Built means committed. Say what was seen working, by whom, and what was only tested in code. Never write "works" for the latter.
- No em-dashes, no tables, no secrets, tokens or personal identifiers.
- No `Co-Authored-By` trailer or line crediting Claude.

## Workflow

The user works on a PR branch, makes worktrees derived from it, commits back to the PR branch, and merges to main once when the work is complete. So "not on main" is never a problem. Unmerged work between a worktree and its PR branch is.

### 1. Find where the session ran

- The working directory, and `git rev-parse --show-toplevel` for the repo and project name (the basename). Outside a repo, use the basename of the working directory.
- `git worktree list` and the current branch. Name the PR branch (the branch the worktrees derive from) and the worktree path the session ran in.
- Every other repo the session touched: the paths it read or changed outside that repo. For each, repeat this step.

### 2. Update skills and memory in each touched repo

Edit in the worktree the session ran in, so the edits travel back to the PR branch with the rest of the work. Never edit on main or in the main checkout.

For each touched repo, check what the session established against:

- its `CLAUDE.md` files, for the directory hierarchy touched
- its `.claude/skills/`
- its Claude memory: `~/.claude/projects/<encoded project path>/memory/` (`MEMORY.md` and its files)

Update only what the session actually established: a convention, a decision, a fact, or a procedure that changed. A memory that is now wrong is corrected or removed. If nothing was established, change nothing. Keep a list of every edit made (file and what) for the record and the report.

### 3. Write the one record

Write `/Users/mikew/repos/refuge/pipeline-docs/sessions/<project>-<YYYY-MM-DD>-<HH-MM-SS>.md`, with the timestamp of when it is written. Create `sessions/` if it is missing. If that vault path does not exist, stop and tell the user. Do not use `$CLAUDE_SESSION_SUMMARIES_DIR`.

```markdown
# Session: <project> - <YYYY-MM-DD HH:MM>

## Where
- Repo: <path>
- PR branch: <branch>
- Worktree: <path, or "main checkout">
- Branch the session was on: <branch>

## Done
- <outcome, one line each; commit hash when there is one>

## Seen working, and not
- <what someone saw working, who and when>
- <what was only tested in code, or not tested>

## Decisions
- <decision, and what was ruled out>

## In progress and not done
- <what is left, why, and what is waiting on the user>

## Skills and memory updated
- <repo>: <file> - <what changed>
(or "None.")

## Files touched
- `path` - why

## Open questions
- <unresolved questions, deferred decisions, anything marked "later">
(or "None.")
```

Leave out nothing a fresh reader would need to resume. Skip back-and-forth and dead ends unless they changed the outcome.

### 4. Add one index line to today's daily note

In `/Users/mikew/repos/refuge/pipeline-docs/daily-journal/<YYYY-MM-DD>.md`, under `### Sessions` inside the `## Work log` block:

```
- <one-line outcome> - [session](../sessions/<file name>.md)
```

Create the heading, and the block if it is missing, and create the note with just the block when the day's note is missing. Touch nothing else in the note. Do not add the same line twice.

### 5. Check that deleting is safe

For the repo and each of its worktrees (`git worktree list`), check and report:

- uncommitted or untracked changes, including the edits made in step 2
- commits on a worktree branch not yet merged back into the PR branch
- commits on the PR branch not pushed
- background processes or jobs the session started that are still running
- anything open that exists only in the conversation and is not in the record

### 6. Report

- The record path and the daily note line.
- Every skill, memory and `CLAUDE.md` edit, by repo and file, left uncommitted.
- Either "safe to delete", or the list of what blocks it and what to do about each.
- Do not print the whole record in chat. The file is the record.
