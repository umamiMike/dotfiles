---
name: link-external-docs
description: Procedure for keeping a code repo's dev, design, and requirements docs in the Obsidian vault (project-hub) while the code lives in a separate repo, using an untracked symlink plus .git/info/exclude so neither a second vault nor a monorepo is needed. Load on /link-external-docs, or a request to keep a project's docs in the vault, link a code repo to its docs in project-hub, or set up docs the way haskell-ffmpeg was.
---

# Link a code repo to its docs in the vault

The vault is the only repo that versions the docs. The code repo gets an untracked symlink so tools and Claude sessions there can reach them. Implemented behaviour stays documented in the code repo's `CHANGELOG.md` and `README.md`. Messy design docs live in the vault.

Why not the alternatives: a committed symlink stores only the path, hardlinks break on checkout, a submodule is heavy, and a second vault or a monorepo is not wanted.

Reference example: `projects/software/haskell-ffmpeg/docs-linking.md` in project-hub.

## Before touching anything

Present the plan and stop for "go". Confirm these first, one question at a time:

- Code repo path.
- Vault folder for the project (usually `projects/<category>/<name>/`), and its `status` (`active`, `on-hold`, `someday`, or unset).
- Which existing repo docs move to the vault. Default: `docs/requirements.md` and any specs or design docs. `CHANGELOG.md` and `README.md` always stay in the repo.

Check `git status` in the code repo first. Report anything unrelated that is already staged or modified and leave it alone.

## Steps

1. **Vault folder.** Create `<vault>/projects/<category>/<name>/`. If a flat note `<name>.md` already exists, move it into the folder as `<name>/<name>.md`. Prefer the Obsidian CLI (`obsidian vault="<name>" move path=... to=...`). If the CLI is not on PATH, stop and ask before using a plain `mv`. A plain move is only reasonable when the note is empty or nothing links to it.
2. **Main note.** Frontmatter with `title`, `status`, `category: "[[<category>]]"`, and `repo: <code repo path>`. Add a Docs section linking the docs and an empty Tasks section.
3. **Move the docs.** Copy each chosen doc into the vault folder (`requirements.md`, `design.md`, and so on). Then remove it from the repo: `git rm` if tracked, plain `rm` if untracked. Do not commit. Leave the deletions staged for the user.
4. **Add `dev.md`** with headings only (Setup, Build, Test, Troubleshooting) unless the user has content for it. Do not invent content.
5. **Symlink.** In the code repo, from the repo root: `ln -s <vault folder absolute path> docs`. The `docs` directory must be gone first (empty after step 3). If the repo has other tracked files under `docs/`, stop and ask.
6. **Exclude.** Append `docs` to the repo's `.git/info/exclude`. Do not edit `.gitignore`, because that is committed and shared.
7. **Claude access.** Add the vault folder to `permissions.additionalDirectories` in the repo's `.claude/settings.local.json`. Confirm the file is gitignored with `git check-ignore -v`. The auto-mode classifier may deny the write as self-modification. If it does, do not work around it. Give the user the JSON line and the alternative `claude --add-dir <vault folder>`.
8. **Write `docs-linking.md`** in the vault folder describing what was done, the limits, and how to redo it.

## Verify

- `ls -la docs/` in the code repo shows the vault files.
- `git status --short` in the code repo shows only the intended deletions and nothing about `docs`.
- `git status --short` in the vault shows the new folder.

## Limits to tell the user

- A code change and its doc change land in two repos, so they cannot be one atomic commit. Put the code commit hash in the doc when they need to be tied together.
- A fresh clone of the code repo on another machine has no `docs`. Recreate the symlink and the exclude entry there.
- If the vault is missing, the link dangles and nothing else breaks.
- `docs/requirements.md` rules (such as a global "add requirements to docs/requirements.md") still work through the symlink.

## Privacy

Use real paths only in the user's own notes. Do not put names, emails, or tokens into the skill, commits, or outbound requests.
