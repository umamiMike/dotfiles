# Paths

Where things live on disk. Use these absolute paths; do not guess or search for them.

- `$wh` is a shell variable in my interactive zsh for `/mnt/c/Users/mikew` (my Windows home). Other tools may not have it set, so use the full path.

## Names I use

- **videos**: `/mnt/c/Users/mikew/Videos` (`$wh/Videos`). My screen recordings and demo videos. New recordings land in `Videos/Screen Recordings`. Other subfolders: `Captures`, `Openshot`, `Sharex`, `lucifer`, `timelogger`, `cache-tool`, `old`.
- **dev_docs**: `/mnt/c/Users/mikew/repos/dev_docs`. My Obsidian vault (remote `mike/pipeline-docs`). Edited by Claude, never committed by Claude; a sync tool commits it.
  - `daily-journal/YYYY-MM-DD.md` is the daily note, with the `## Work log` block.
  - `worklogs/` holds the weekly logs.
  - `apps/<app>/` holds per-app changelogs and entry files.
  - `work-log-repos.md` maps each repo to its work log heading.
- **the vault**: same as dev_docs.

## Repos in WSL (`/home/mikew/repos`)

- `pipeline`: the Refuge VFX pipeline monorepo. Remote `refuge/pipeline`.
- `Lucifer`: remote `refuge/Lucifer`.
- `timelogger`: remote `refuge/timelogger`.
- `comfy-workflows`: remote `refuge/comfy-workflows`.
- `Refuge-HQ-Image-Saver`: ComfyUI node. Remote `ml/Refuge-HQ-Image-Saver`.
- `Refuge-MetaData`: remote `ml/Refuge-MetaData`.
- `seeker`: remote `refuge/seeker`.
- `gitea-docker`: remote `refuge/gitea-docker`.
- `ai-toolkit` and `open-webui`: third-party clones.

## Worktrees

- Layout: `/home/mikew/repos/worktrees/<repo>/<branch>`. A slash in a branch name becomes a dash.
- The main checkout stays at `/home/mikew/repos/<repo>`.
- Commands (in `~/.dotfiles/aliases/.aliases`): `gwcd` picks a worktree and `cd`s into it, `gwadd <branch>` creates one at the inferred path, and `gw-conform` (in `~/.local/bin`) moves existing worktrees into the layout.

## Repos on Windows (`/mnt/c/Users/mikew/repos`)

- `Pipeline`: the Windows clone of pipeline.
- `dev_docs`: see above.
- `2025-reports`, `binary_sources`, `seeker`, `sg-explorer`, `pdf-splitter`, `ddp-control-panel`.

## Other

- `/mnt/e/comfy-refuge`: the Comfy Refuge app. Remote `ml/comfy-refuge`.
- `~/.dotfiles`: my dotfiles, stowed into `$HOME`. Claude config and these docs are in `~/.dotfiles/claude/.claude`.

## Gitea

- Host `dev.rocketchat.app`. Orgs and users: `refuge`, `ml`, `mike`, `mikew`.
