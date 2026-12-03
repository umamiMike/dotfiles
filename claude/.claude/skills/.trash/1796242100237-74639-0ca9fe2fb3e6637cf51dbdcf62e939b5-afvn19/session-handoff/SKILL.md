---
name: "session-handoff"
description: "taking context from an ongoing work project, have a verbal design session and round trip back to my claude-code"
---

name: session-handoff

description: When the user says "session handoff", produce one Markdown planning file from the session for pasting into the dev docs repo.

body:

Trigger: the user says "session handoff".

Output: one Markdown file, using the file-writing tool, then send it to the user.

Required sections, in order:

Header: title, date, sources (emails, voice session, files).
Rules for the reader: propose plan and file list first and wait for "go"; no unprompted scope; open questions are not decisions; stop and surface anything surprising; no personal identifiers in logs or commits; no repo-specific implementation steps.
Kanban list, paste-ready for Obsidian Kanban, one short card per item with a #easy, #hard, or #unknown tag.
What sits underneath each request.
Findings, in a table with a source column.
Decisions and positions, with the user's views labeled as the user's.
Diagrams (Mermaid) and schemas, if the session produced any.
Other items, in a table with tags.
Open questions, written as questions.

Rules:

Separate what the user said from what Claude found. Never present a Claude suggestion as the user's decision.
Mark anything not verified as unverified.
Say which tags were confirmed by the user and which are first-pass.
Leave out health information and anything the user did not want shared.
Short table rows and short cards; no prose walls.
If the session is unclear on an item, list it under open questions instead of guessing.
Skill 2: session-briefing

name: session-briefing

description: Run in the dev docs repo before a voice session. Produces a short context pack to paste into the Claude chat.

body:

Trigger: the user says "session briefing" and gives a topic for the call.

Output: one Markdown context pack, a few pages at most. The exact context limit of the voice session is not known, so shorter is safer.

Contents, ranked by relevance to the stated topic:

Topic and goal of the call, in one line.
Current decisions that affect the topic, each with date.
Open questions on the topic, written as questions.
The specific Kanban cards in play, with tags.
Relevant repo state: branch names and what is in progress, only if it bears on the topic.
People involved and their role in one phrase each.
One-line pointers to older notes ("ask me about X"), not full content.

Rules:

Include only what changes the conversation. Leave out the rest of the vault.
Plain language, no jargon the user did not already use.
No secrets, keys, tokens, or personal identifiers.
Mark anything stale or unverified.
Do not include implementation instructions; this pack is for conversation, not execution.
End with the three questions most worth settling in the call.

Pairing: session-briefing runs before a voice session; session-handoff runs after it.