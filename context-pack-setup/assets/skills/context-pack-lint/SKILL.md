---
name: context-pack-lint
description: >
  Health-check the knowledge base in kb/ and report (optionally fix) problems — broken or missing
  links, orphan pages, OKF conformance violations, sources stuck at status: captured, stale pages,
  contradictions, and knowledge gaps. Use when the user wants to "lint", "health check", "audit",
  "clean up", or "find problems in" the KB.
disable-model-invocation: true
---

# context-pack-lint — health check the knowledge base

Find and report the bookkeeping problems that accumulate in a wiki. By default **report** a
punch-list; only fix items the user approves (mechanical fixes can be offered up front).

## First: the contract

Read `kb/README.md` once for the conventions you check against (conformance, link style, page shapes).

## Checks

Run these across `kb/` (use `grep`/`find`; read pages where judgment is needed):

1. **OKF conformance.** Every non-reserved `.md` (under `sources/`, `wiki/`, plus `README.md` and
   `raw/*/content.md`) has parseable YAML frontmatter with a **non-empty `type`**. `index.md` /
   `log.md` have **no** frontmatter. Flag violations.
2. **Broken links.** Every bundle-absolute markdown link (`](/…)`) resolves to a file that exists.
   Resolve paths against the `kb/` root. List each broken link with its source file.
3. **Orphans.** `wiki/` and `sources/` pages with no inbound links and not listed in any `index.md`.
4. **Index drift.** Pages missing from `index.md`, or index bullets pointing at moved/deleted pages,
   or descriptions that no longer match the page's frontmatter `description`.
5. **Un-ingested sources.** Sources with `status: captured` (raw exists but never compiled).
6. **Staleness.** Pages whose `timestamp` is old relative to sources that have since changed, or
   `status: stub` pages that were never fleshed out.
7. **Contradictions.** Pages making claims that conflict with each other; surface both with links.
8. **Gaps.** Concepts referenced (linked) but with no page, or obvious missing neighbors. Optionally
   suggest a web search or a `/context-pack-add` to fill them.

## Output

A grouped report: **Conformance**, **Links**, **Structure** (orphans/index), **Freshness**, and
**Gaps**. For each finding give the file path and a one-line fix. End with the count per category and
a short "safe to auto-fix vs needs-judgment" split.

## Rules

- Fix mechanical issues (index bullets, broken-link paths, missing frontmatter keys) only with the
  user's go-ahead; never silently rewrite synthesized prose.
- When you fix something, append a `**Update**` entry to `kb/log.md`.
- Don't delete pages; recommend deletion and let the human decide.
