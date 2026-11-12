---
name: readme-standards
description: >
  Requirements for a good README in refuge/comfy-workflows and what it must contain: purpose, warnings, layout,
  commands, a one-line what-and-why for every tool, defined terminology, conventions and links. Use BEFORE writing,
  updating or reviewing any README or readme.md in this repo, including tools/README.md and tools/twins/README.md.
  Trigger phrases: "update the readme", "write a readme", "document the tools", "readme review", "glossary".
---

# README standards

A README is for the person who opens the folder cold. Write for them, not for whoever wrote the code.

## What every README must contain

- **What this is and why it exists**, in the first lines. Say what problem it solves.
- **The warnings a reader needs before they act**, up front. For this repo: merging is not publishing, and generated files are never hand-edited.
- **Layout**: what each path or file is, one bullet each.
- **Commands**: how to run the main workflows. One code block per goal, with a one-line label above it.
- **Every tool or script gets a why-it-is-needed line first, then a what-it-does line.** The reader learns the reason before the mechanics.
  - Why it is needed (first): the ongoing reason it exists, meaning what breaks or what you would have to do by hand without it.
  - What it does (second): the action.
  - Format: under the tool's name, a `Why:` bullet, then the what-it-does bullet, then flags and notes.
  - Good: "Why: regenerating a hand-arranged twin destroys it, so you check which kind you have first. Says whether a twin was authored in the editor or generated."
  - Bad: a bare command, or a past incident standing in for the reason.
- **Terminology defined** (see below).
- **Conventions and known issues.** Date every count and claim ("81 nodes across 15 passes, re-measured 2026-09-17"). An undated number is stale by default.
- **Links** to deeper docs instead of copies: the standard skill, `tools/README.md`, `changelog.md`.

## Terminology

- Define every term of art in plain words where it first appears, or in a glossary the README links to. Examples here: pass, API format, UI format, twin, phase node, RFG title.
- A reader should never have to guess what a word means or search the repo for it.
- Define a term once. Other READMEs link to that definition instead of redefining it. A short gloss of the one or two terms a page leans on is fine.
- If you catch yourself using a word the README never defined, add the definition in the same change.

## Writing rules

- Put the most useful information first.
- Show, don't tell: a command or an example beats a paragraph.
- Short bullets, one idea each. No tables in new text unless asked, and no em-dashes. Do not convert existing tables.
- Link, don't duplicate.
- Generated sections (the passes table) are never typed by hand. Say which command regenerates them.

## Keeping it current

- Update the README in the same PR as any change that affects documented behaviour, layout or commands.
- Add the changelog entry on the branch before the PR merges.
- Outdated docs are worse than none: remove a statement that is no longer true instead of leaving it.

## Checklist before committing a README change

- The first lines say what this is and why it exists.
- Every tool or script listed has why-it-is-needed first, then what-it-does.
- Every term of art is defined or linked to its definition.
- Every count or claim carries a date.
- Commands run as written, from the directory the README says.
- Links resolve.
- No hand edits inside generated sections.
- No new tables, no em-dashes.
