---
name: md-writing
description: Markdown writing rules for chat replies and any .md file (notes, docs, READMEs, plans, reviews). No tables unless the user specifically asks for one. Load before writing a reply with structured content, or before creating or editing any markdown file.
---

# Markdown writing

## No tables

Do not use markdown tables unless the user specifically asks for a table in that request. The user finds tables confusing.

This applies everywhere: chat replies, `.md` files, notes, plans, reviews, comparisons, status updates.

Use these instead:

- Headings to separate groups
- Short bullets, one idea per bullet
- Code blocks for commands, one per goal, with a one-line label above it
- A short sentence when a list is overkill

Example, instead of a goal/command table:

`cd` into the first match:

```sh
cd "$(fd --type directory trash -a | head -n1)" && ls
```

List the contents of every match:

```sh
fd --type directory trash -a -0 | xargs -0 ls
```

## Scope

- Do not convert existing tables in files unless asked.
- If another instruction or skill says to use a table, this rule wins unless the user asked for the table directly.
