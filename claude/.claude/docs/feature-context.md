# Feature context

Sessions share nothing except files. Claude Code sessions in different repos, and Claudian in the Windows vault, each start blank. Anything that must survive a session goes in a file.

- **Where it lives.** The vault folder for a repo is in `dev_docs/work-log-repos.md` (`apps/<app>/`). Repo-local feature docs are in `<repo>/.claude/features/YYYY-MM-DD-name.md`. Use these; do not create a new location.
- **Start of feature work.** Read the feature doc for the feature, then the notes it lists under Related, including those in other repos. If no feature doc exists, say so and ask whether to start one.
- **A feature doc has these sections:** Status (done, in progress, next), Decisions (what was chosen and why), Where (repos, branches, PRs), Related (paths to feature docs and vault notes in other repos), Open questions.
- **Cross-repo work.** When a feature touches more than one repo, list the other repo's feature doc under Related in both docs.
- **End of a session, or before a pivot.** Update Status and Decisions in the feature doc. The `work-log` skill still adds the one-line daily entry; this is the feature's own state, not the day's log.
- **Session names.** Name a session after the feature doc's name, so the session and the doc can be matched.
