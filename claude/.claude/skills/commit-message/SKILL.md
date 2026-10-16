---
name: commit-message
description: How to write a git commit message. The title states the new capability as a positive ("Can now ..."), and the body outlines the problem and how it was solved. Load before writing any commit message, running git commit, or amending one.
---

# Commit messages

Applies to every commit written from now on. Do not rewrite history to match it.

## Title

- One line that says what can be done now, starting with "Can now ..." or the simpler "Now opens ...", "Now shows ...". Either is fine.
- Positive. It never complains about what was missing or broken.
- A fix is worded as the capability that works again, not as the bug.
- Keep the how (routes, files, mechanism) out of the title and out of the body.

| Bad | Good |
|---|---|
| `ComfyUI had no way to open the Task Manager - answer /__launcher/task-navigator in the proxy and start standalone.py with the pipeline's own Python` | `Can now open the Task Manager from the ComfyUI Refuge menu` |
| `Open Workflows Folder got a 405 from ComfyUI - the frontend sends it as /api/__launcher/open-folder` | `Can now open the workflows folder from the Refuge menu` |
| `The running build could not be told apart - show the commit it was built from in a badge` | `Can now see which build is running from a badge on every page` |

Both forms are fine: `Can now open the workflows folder from the Refuge menu` or `Now opens the workflows folder from the Refuge menu`.

## Bugfix

- A bugfix is called out in the title: `Bugfix: Can now ...` or `Bugfix: Now opens ...`.
- The body's one line states the new behavior first, positively, then what it did before in as few words as possible: "The button can now call what was expected. Previously it only ...".

```
Bugfix: Can now open the workflows folder from the Refuge menu

The menu entry can now reach the app. Previously it only reached ComfyUI.

See internal/shell/proxy.go
```

## Body

- Brief and user focused. As few words as possible.
- Leave one blank line after the title.
- One short line on the purpose, from the user's side, stated positively. Vary the opener: "To allow a user to ...", "Now a user can ...", "So a user can ...". Never "had no way to" or "could not".
- Then point at the code: the files that changed, as paths. No explanation of how it works.
- No mechanism detail (routes, headers, flags, function names). A reader who wants it opens the code.

Example:

```
Can now open the Task Manager from the ComfyUI Refuge menu

To allow a user to open the Task Manager from the Refuge menu.

See internal/shell/app.go, web/js/rfg_workflows_directory.js
```

## Never

- A complaint or a problem statement, in the title or the body.
- A `Co-Authored-By` trailer, or any line crediting Claude.
- Em-dashes.
