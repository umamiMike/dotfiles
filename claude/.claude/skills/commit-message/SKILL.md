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
- Then point at the code: the files that changed, as paths. No explanation of how it works.
- No mechanism detail (routes, headers, flags, function names). A reader who wants it opens the code.
- **Changelog link.** Gitea fills a pull request's description from the branch's commit message, so when the branch has a changelog fragment, the body includes its full URL on its own line, as `Changelog: <url>`. A path or filename is not clickable. The form is `https://dev.rocketchat.app/<org>/<repo>/src/branch/<branch>/docs/changelog/<fragment>.md`, with the org and repo from `git remote get-url origin` (this Pipeline repo: `refuge/Pipeline`) and `<fragment>` the branch name with `/` replaced by `-`. Put the link in the first commit of the branch, since that commit's message becomes the PR text. The fragment must be pushed for the link to open.

Example:

```
Can now open the Task Manager from the ComfyUI Refuge menu

To allow a user to open the Task Manager from the Refuge menu.

See internal/shell/app.go, web/js/rfg_workflows_directory.js

Changelog: https://dev.rocketchat.app/refuge/Pipeline/src/branch/comfy-task-manager/docs/changelog/comfy-task-manager.md
```

## Never

- A complaint or a problem statement, in the title or the body.
- A `Co-Authored-By` trailer, or any line crediting Claude.
- Em-dashes.
