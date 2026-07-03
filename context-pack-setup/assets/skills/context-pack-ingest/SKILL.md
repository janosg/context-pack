---
name: context-pack-ingest
description: >
  Compile captured sources in kb/ into the wiki — write the literature note, create/update synthesized
  wiki concept pages with cross-links, and refresh the index and log. Use when the user wants to
  "ingest", "compile", "process", or "digest into the wiki" a source previously added with
  /context-pack-add. Takes a slug, or --all to process every source still marked status: captured.
disable-model-invocation: true
---

# context-pack-ingest — compile raw → wiki

Turn captured raw sources into durable, synthesized knowledge. This is the **compile** step and the
heaviest skill: it writes the faithful literature note, then folds its content into cross-linked
`wiki/` pages.

## First: the contract

Read `kb/README.md` once at the start for the conventions (two history mechanisms, bundle-absolute
links, page shapes, `type` vocabulary, the granularity rule). This skill orchestrates; the contract
decides.

## Input

A source slug (e.g. `building-effective-agents`), or `--all` to process every source with
`status: captured`. If none given, list captured sources and ask which to ingest.

## Steps

For each target source:

1. **Read the raw payload** `raw/<slug>/content.md` (and `meta.yaml`). Read the actual source, not
   just the title.
2. **Write the literature note** in `sources/<slug>.md` — faithful to *this* source only:
   - `## What problem does it solve` — lead with this for any source presenting a method, tool, or
     technique (skip for pure surveys/opinion). A 100–200-word natural-language statement of the
     problem the source addresses, optimized for one job: letting a reader decide *"do I have a problem
     like this?"* So:
     - State the problem **abstractly enough to pattern-match**, then give the source's concrete
       instance explicitly marked as *just an example* — not as the problem itself.
     - Say whether the method is **domain-agnostic or tied to its domain**, and distinguish what the
       source *claims* generalizes from what it actually *validated*.
     - Name any **hard prerequisite** for the method to apply (e.g. a single, clearly measurable
       metric to optimize against).
     - **Exclude** "why the problem is hard" and "how it was solved before" — those belong in
       `## Summary` / `## Key takeaways`, not here.
   - `## Summary` (2–5 sentences) and `## Key takeaways` (specific, reusable).
   - Do not blend in other sources here; synthesis happens in the wiki.
3. **Create/update wiki pages — reuse over create.** For each concept/pattern/tool the source
   meaningfully covers, first check whether a page already exists (search `index.md`, grep `wiki/`):
   - **Prefer updating an existing page:** rewrite its `## Summary` to integrate the new information
     (compiled truth) and **append** a dated `## Timeline` entry (`**Update**`) — never rewrite past
     timeline entries.
   - **Create a new page only** for a concept that is genuinely new, **reusable across sources, and
     substantial** enough to stand alone. One-off details stay in the source's `## Key takeaways`,
     not as their own page. New pages get full frontmatter (`status: stub` or `drafted`), a
     synthesized `## Summary`, `## Open questions / gaps`, and a `## Timeline` `**Creation**` entry.
   - Cite the source inline and add it to each page's `sources:` frontmatter list. Cross-link related
     wiki pages liberally with bundle-absolute links.
   - Add a new category directory under `wiki/` only when an existing one genuinely doesn't fit, and
     note the new category in `log.md`.
4. **Refresh the index.** Update `kb/index.md` (and the relevant `wiki/index.md` / `sources/index.md`)
   so every new/changed page has an accurate one-sentence bullet.
5. **Set status.** Update the source frontmatter to `status: ingested` and bump its `timestamp`.
6. **Log it.** Append an entry to today's date group in `kb/log.md` naming the source and the pages
   created/updated.
7. **Report** what was created vs updated, and any concepts you deliberately did *not* promote to a
   page (with why), so the user can correct course.

## Rules

- **Faithfulness:** `sources/` stays true to the single source; `wiki/` is where cross-source
  synthesis lives, always with citations back to `sources/`.
- **Reuse over create:** most sources should mostly *enrich* existing concept pages. A new page is a
  deliberate choice, not a default — this keeps the wiki converging on the domain's distinct concepts
  rather than ballooning by source. (See "Granularity" in the contract.)
- **Append, don't overwrite, timelines.** Summaries are rewritten; timelines only grow.
- Prefer **fewer, trusted pages** over many shallow ones (50 > 5,000).
- Leave broken-link cleanup and orphan detection to `/context-pack-lint`, but don't knowingly create
  either.
