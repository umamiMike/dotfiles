---
name: commit-message
description: How to write a git commit message. The title states the new capability as a positive ("Can now ..."), and the body outlines the problem and how it was solved. Load before writing any commit message, running git commit, or amending one.
---

# Commit messages

Applies to every commit written from now on. Do not rewrite history to match it.

## Write it for the squash

- Assume the branch will be squash merged. Describe what a user gets compared with main or the last release, not the steps taken on the branch.
- Back and forth inside a branch does not matter: a tab renamed twice, a bug found and fixed in the same unreleased feature, a retry. Say the end result once.
- If a change only repairs or reshapes something added earlier on the same branch, fold it into that feature's wording. Do not give it its own claim.
- Leave out intermediate details such as what was tried first, error codes hit along the way, or why an earlier attempt failed.

## Title

- Exception: a branch's first commit is titled with the plain name of the work; see "First commit on a new branch".
- One line that says what can be done now. Write it the way a person would, and vary the wording from commit to commit. Do not use the same opener every time.
- Pick any one of these shapes:
  - `Can now open the Task Manager from the Refuge menu`
  - `Now starts on the Default connection tab`
  - `A user can see which build is running`
  - `You can open the workflows folder from the menu`
  - `Opens the workflows folder from the menu` (just the verb, no "now")
- Positive. It never complains about what was missing or broken.
- A fix is worded as the capability that works again, not as the bug.
- Keep the how (routes, files, mechanism) out of the title and out of the body.
- Do not copy the examples word for word. They show the range, not a template.

| Bad | Good |
|---|---|
| `ComfyUI had no way to open the Task Manager - answer /__launcher/task-navigator in the proxy and start standalone.py with the pipeline's own Python` | `Can now open the Task Manager from the ComfyUI Refuge menu` |
| `Open Workflows Folder got a 405 from ComfyUI - the frontend sends it as /api/__launcher/open-folder` | `Opens the workflows folder from the Refuge menu` (a defect in an unreleased feature is not a bugfix) |
| `The running build could not be told apart - show the commit it was built from in a badge` | `A user can see which build is running from a badge on every page` |

## Bugfix

- Only something that worked for users before and broke is a bugfix. Call it out in the title with a `Bugfix:` prefix, then any of the shapes above.
- Not a bugfix: a defect found while building a feature that has not shipped, or functionality that never existed. That is the feature itself, so word it as the feature ("Opens the workflows folder from the Refuge menu"), and do not label it a bugfix or give it a separate line.
- The body's one line states the new behavior first, positively, then what it did before in as few words as possible: "The button can now call what was expected. Previously it only ...".

```
Bugfix: The Open button starts the tool you picked

It now starts the tool you picked. Previously it always started the first one.

See apps/launcher/open_button.py
```

## Body

- Brief and user focused. As few words as possible.
- Leave one blank line after the title.
- One short line on the purpose, from the user's side, stated positively. Vary the opener like a person would: "To allow a user to ...", "Now a user can ...", "So you can ...", "This lets a user ...". Never "had no way to" or "could not".
- Then point at the code: the files that changed, as paths. No explanation of how it works. On a branch's first commit these are links instead; see "First commit on a new branch".
- No mechanism detail (routes, headers, flags, function names). A reader who wants it opens the code.
- **Changelog link.** Gitea fills a pull request's description from the branch's commit message, so when the branch has a changelog fragment, the body includes its full URL on its own line, as `Changelog: <url>`. A path or filename is not clickable. The form is `https://dev.rocketchat.app/<org>/<repo>/src/branch/<branch>/docs/changelog/<fragment>.md`, with the org and repo from `git remote get-url origin` (this Pipeline repo: `refuge/Pipeline`) and `<fragment>` the branch name with `/` replaced by `-`. Put the link in the first commit of the branch, since that commit's message becomes the PR text. The fragment must be pushed for the link to open.

Example:

```
Can now open the Task Manager from the ComfyUI Refuge menu

To allow a user to open the Task Manager from the Refuge menu.

See internal/shell/app.go, web/js/rfg_workflows_directory.js

Changelog: https://dev.rocketchat.app/refuge/Pipeline/src/branch/comfy-task-manager/docs/changelog/comfy-task-manager.md
```

## First commit on a new branch

In any repo, the first commit of every new branch of work is titled with the plain name of the work and lists the branch's files and documentation as links to that branch on the repo's host. Gitea opens a PR with that commit's title and message, so it is what a reviewer sees first.

**Title:** the short, plain name of the feature or fix, what you would call the branch's work if asked. A few words, lowercase, no full stop, no prefix (`Bugfix:`, `Tests:`), no "Can now ...". It names the work, not this one commit: when the first commit is failing tests, the title still names the fix and the body says "failing tests". Example: `dedupe env vars on update`. Every later commit follows the Title rules above.

**Links:**

- Build each link from `git remote get-url origin` and the **branch name**, never a commit SHA, so it keeps showing the file as the branch moves on. Turn an SSH remote (`git@host:org/repo.git`) into `https://host/org/repo`, and drop the `.git`.
  - Gitea or Forgejo: `https://<host>/<org>/<repo>/src/branch/<branch>/<path>`
  - GitHub: `https://github.com/<org>/<repo>/blob/<branch>/<path>`
  - GitLab: `https://<host>/<org>/<repo>/-/blob/<branch>/<path>`
  - Another host: ask once which form it uses.
- **Files:** the code and tests the work changes or adds.
- **Documentation:** the docs for the work: the changelog fragment first if the repo keeps one (see the changelog link rule above), then readmes, feature docs or specs. List them even when a later commit writes them, since a branch link opens once the file is pushed.
- Add `Issue: #N` when the work has an issue.
- These links replace the plain "See <paths>" line for that commit, and include the changelog link. Later commits keep plain paths.
- If the first commit went in without this title or the links and nothing is pushed, reword it. Once pushed, set the PR title to the plain name and put the links in the PR description instead of rewriting history.
- A repo whose own `commit-message` skill says more about this (such as the Pipeline repo's) adds to these rules.

```
dedupe env vars on update

Failing tests first: a user's PATH should keep one copy of each entry however often the update runs.

Files:
- https://dev.rocketchat.app/refuge/Pipeline/src/branch/fix-user-path-duplicates/python/libraries/features/apply.py

Documentation:
- https://dev.rocketchat.app/refuge/Pipeline/src/branch/fix-user-path-duplicates/docs/changelog/fix-user-path-duplicates.md

Issue: #1124
```

## Never

- A complaint or a problem statement, in the title or the body.
- A `Co-Authored-By` trailer, or any line crediting Claude.
- Em-dashes.
