---
name: context-pack-add
description: >
  Register a source (URL, local file path, or DOI) into the knowledge base under kb/ — convert it
  into raw/ and create a sources/ stub. Use when the user wants to "add", "save", "capture", or
  "drop" a blog post, paper, repo, video, or doc into the KB. Does NOT synthesize; run
  /context-pack-ingest afterward to compile it into the wiki.
disable-model-invocation: true
---

# context-pack-add — capture a source

Register one source into the knowledge base. This is the cheap, reversible **capture** step: it
stores the faithful raw material and creates a placeholder note, but performs **no synthesis** (that
is `/context-pack-ingest`).

## First: the contract

Read `kb/README.md` once at the start for the conventions (layers, `type` vocabulary, slugs,
bundle-absolute links, frontmatter shapes). It is the source of truth; this skill only orchestrates.

## Input

A URL, a local file path, or a DOI — passed as the argument or pasted by the user. If the user
pointed at something in `kb/inbox/`, use that. If no source is given, ask for one.

## Steps

1. **Identify & slug.** Determine the source's title and `type` (`Article` | `Paper` | `Repo` |
   `Video` | `Talk` | `Docs`). Make a lowercase kebab-case slug from the title. If a source with that
   slug already exists, stop and tell the user (offer to re-fetch or pick a new slug).
2. **Capture the faithful original into `raw/<slug>/`.** Use a **deterministic converter** — never
   summarize or paraphrase here; `raw/` must hold the full original.
   - **Web articles (URLs)** → extract main content to markdown with `trafilatura`:
     `uv run --group kb python -c "import trafilatura as t; d=t.fetch_url('<url>'); print(t.extract(d, output_format='markdown', include_links=True, include_formatting=True))"`
     Save the output as `raw/<slug>/content.md`, prepended with minimal frontmatter (`type: Raw
     Source`, `title`, `resource`, `timestamp`).
   - **Documents (PDF/DOCX/PPTX/HTML/images), incl. papers** → `docling`:
     `uv run --group kb docling <path-or-url> --to md --output raw/<slug>/`. Keep the original file
     alongside as `original.*` when you have it, and ensure the produced markdown carries the
     `type: Raw Source` frontmatter.
   - Write `raw/<slug>/meta.yaml`: `slug`, `url`/path, `retrieved` (today, ISO), `source_type`,
     `content_type`, `payload`, and `sha256` of the payload (`shasum -a 256 <file>`).
3. **Create the source stub** `sources/<slug>.md` with full frontmatter and `status: captured`, a
   `raw:` pointer to the payload, and empty `## Summary` and `## Key takeaways` sections
   (placeholders).
4. **Register it.** Add a bullet to `kb/index.md` (Sources section) and `kb/sources/index.md` with
   the one-sentence `description`. Append a `**Creation**` entry to today's date group in `kb/log.md`
   (newest-first).
5. **Report.** Tell the user the slug, where the raw payload landed, and that it is `captured` and
   ready for `/context-pack-ingest <slug>`.

## Rules

- Never write into `wiki/` here — that is ingestion.
- `raw/` is the **immutable, faithful original**: convert deterministically, write once, never edit
  or summarize it. Summaries belong in `sources/` (written by `/context-pack-ingest`).
- Keep the source `type` faithful; don't invent metadata you can't verify.
- If conversion/fetch fails (network, unsupported format), still create the stub and `meta.yaml` with
  the URL, and note that the payload must be added manually.
