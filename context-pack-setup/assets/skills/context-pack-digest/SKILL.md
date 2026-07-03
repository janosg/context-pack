---
name: context-pack-digest
description: >
  Summarize what changed in the knowledge base in kb/ since a given date — a "what's new" rollup from
  log.md and recent timestamps. Use when the user asks "what's new in the KB", "what did we add this
  week", or wants a digest/changelog of recent knowledge-base activity. Takes an optional since-date.
---

# context-pack-digest — what's new in the KB

Produce a readable rollup of recent knowledge-base activity.

## First: read the contract

Read `kb/README.md` for the log/timeline conventions.

## Input

An optional `since` date (ISO). If none given, default to the most recent 7 days present in
`kb/log.md`, or ask.

## Steps

1. Read `kb/log.md` and collect all date groups on/after `since` (it is newest-first).
2. Cross-check with frontmatter `timestamp`s under `sources/` and `wiki/` to catch pages updated
   without a log line; note these as "undocumented changes" (a `/context-pack-lint` candidate).
3. Group the digest by **Added sources**, **New wiki pages**, and **Updated wiki pages**, each as a
   short bulleted list with bundle-absolute links and one-line descriptions.
4. Close with a one-paragraph synthesis of the themes that grew, and any obvious next sources to add.

## Rules

- Read-only by default. This skill summarizes; it does not modify the KB.
