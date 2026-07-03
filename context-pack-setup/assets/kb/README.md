---
type: Guide
title: Knowledge Base Contract
description: How this knowledge base is structured, and the conventions every skill follows.
tags: [meta, contract, okf]
timestamp: 2026-01-01
---

# Knowledge Base Contract

This is the **contract** for this knowledge base (KB). It is the single source of truth
for how the KB is organized and maintained. **Every `context-pack-*` skill reads this file first.**
If you are an agent operating on the KB, follow these rules exactly; if you are a human, this is
the map.

The KB is a **Karpathy-style "LLM wiki"**: humans curate sources, the LLM does the bookkeeping
(summaries, interlinked pages, cross-references, health checks). Guiding principle:

> A knowledge base of 50 pages you trust beats 5,000 you have never read.

Capture is driven by **explicit human intent** — nothing is ingested automatically.

The on-disk format is **Google's Open Knowledge Format (OKF) v0.1**: plain markdown files with YAML
frontmatter, one concept per file, cross-linked into a graph. Querying is **plain markdown + grep +
the index** — there is deliberately no vector DB / RAG.

## Domain

<!-- CONTEXT-PACK-SETUP:DOMAIN -->
The KB is scoped to **{{DOMAIN_SENTENCE}}**.
<!-- /CONTEXT-PACK-SETUP:DOMAIN -->

## The three layers

| Layer | Directory | Mutability | What it holds |
|-------|-----------|------------|---------------|
| **Raw** | `raw/` | Immutable | Source payloads exactly as fetched. The LLM reads, never edits. |
| **Sources** | `sources/` | Append/refine | One **literature note** per source — faithful to what *that* source says. |
| **Wiki** | `wiki/` | Compiled truth | **Synthesized**, cross-source concepts. Rewritten as understanding grows. |

The key distinction: a `sources/` page answers *"what does this one source claim?"*; a `wiki/` page
answers *"what do we know about X?"*, citing many sources. The OKF `type` field is what tells them
apart.

## Directory layout

```
kb/
├── README.md   ← this contract (type: Guide)
├── index.md    ← OKF index (reserved, NO frontmatter): catalog of every concept
├── log.md      ← OKF log (reserved, NO frontmatter): KB-wide activity, newest-first
├── inbox/      ← staging for untriaged drops (urls.txt, dropped PDFs). Trends empty. Not a concept.
├── raw/<slug>/ ← immutable payloads: content.md (type: Raw Source) + meta.yaml [+ original.pdf/.html]
├── sources/    ← literature notes (type: Article|Paper|Repo|Video|Talk|Docs) + index.md
└── wiki/       ← synthesized concepts + index.md
    ├── concepts/   (type: Concept)
    ├── patterns/   (type: Pattern)
    └── tools/      (type: Tool)
        ↑ EXTENSIBLE: add categories (agents/, people/, decisions/, …) when a real need appears.
```

## `type` vocabulary

`type` is **required** on every non-reserved `.md` file (OKF conformance). Use these values; add new
ones only when an existing one genuinely doesn't fit, and record the addition in `log.md`.

- **Sources** (`sources/`): `Article`, `Paper`, `Repo`, `Video`, `Talk`, `Docs`
- **Wiki** (`wiki/`): `Concept`, `Pattern`, `Tool`
- **Special**: `Guide` (this file), `Raw Source` (`raw/*/content.md`)

## Slugs & identity

- Slugs are **lowercase kebab-case**, derived from the title: `Building Effective Agents` →
  `building-effective-agents.md`.
- A concept's OKF identity is its bundle path minus `.md` (e.g. `wiki/concepts/augmented-llm`).
- One concept per file. Keep slugs stable; if you must rename, update every inbound link.

## Links

Use **bundle-absolute markdown links** (paths from the `kb/` root, leading `/`):

```markdown
[Augmented LLM](/wiki/concepts/augmented-llm.md)
```

Not Obsidian `[[wikilinks]]`. Bundle-absolute links render on GitHub, are portable, and are
viewer-agnostic. Link liberally — links are how the KB becomes a graph.

## Page conventions

### Source page — `sources/<slug>.md`

```markdown
---
type: Article                  # required
title: Building Effective Agents
description: One sentence describing the source.
resource: https://…           # the original URL/DOI
tags: [agents, patterns]
timestamp: 2026-06-19          # last meaningful change (ISO 8601)
status: ingested              # custom: captured | ingested
raw: /raw/building-effective-agents/content.md   # custom: pointer to the immutable payload
---

# <Title>

## Summary
2–5 sentences, faithful to what *this* source actually claims (no synthesis with other sources).

## Key takeaways
- specific, reusable points
```

### Wiki page — `wiki/<category>/<slug>.md`

```markdown
---
type: Concept                  # required (Concept | Pattern | Tool)
title: Context Engineering
description: One sentence.
tags: [context, agents]
timestamp: 2026-06-19
status: drafted               # custom: stub | drafted | reviewed
sources: [/sources/building-effective-agents.md]   # custom: provenance (links into sources/)
---

# <Title>

## Summary
Cross-source synthesis, **rewritten** as understanding grows. Cite sources inline and cross-link
other wiki pages liberally.

## Open questions / gaps
- what we still don't know

## Timeline
- 2026-06-19 **Creation** seeded from [<source>](/sources/<slug>.md)
```

### Two history mechanisms (don't confuse them)

- **Per-page `## Timeline`** — append-only history of *that one concept* ("Wikipedia article +
  changelog"). Never rewrite past entries; only append.
- **Bundle `log.md`** — the KB-wide activity stream (ingests, lints, promotions), newest-first.

## Granularity (reuse over create)

Wiki pages are **concepts, shared across sources** — they are not created per source. When ingesting,
prefer **updating an existing page** (rewrite its summary, append a timeline entry, add to its
`sources:` list) over creating a new one. Create a new page only for a concept that is genuinely new,
**reusable across sources, and substantial** enough to stand alone; keep one-off details in the
source's `## Key takeaways`. The wiki's page count then grows **sublinearly** and converges on the
number of distinct concepts in the domain — not sources × concepts-each. The "50 pages you trust"
principle is about avoiding pages nobody curated, not a cap on how many sources you ingest.

## Reserved files

### `index.md` (no frontmatter)

Sectioned catalog. One bullet per concept, with its `description`:

```markdown
# Knowledge Base Index

## Concepts
* [Augmented LLM](/wiki/concepts/augmented-llm.md) - an LLM augmented with retrieval, tools, memory.

## Sources
* [Building Effective Agents](/sources/building-effective-agents.md) - Anthropic's agent patterns guide.
```

Top-level `kb/index.md` is the routing table the `context-pack-ask` skill reads first. Subdirectory
`index.md` files (e.g. `wiki/index.md`) are optional and may be regenerated by skills.

### `log.md` (no frontmatter)

Date-grouped, **newest-first**, ISO date headings. Entries are prose with bold prefixes
(`**Creation**`, `**Update**`, `**Deprecation**`):

```markdown
# Log

## 2026-06-19
**Creation** Ingested [Building Effective Agents](/sources/building-effective-agents.md); seeded
[Augmented LLM](/wiki/concepts/augmented-llm.md).
```

## OKF conformance

A bundle is conformant when every non-reserved `.md` file has parseable YAML frontmatter with a
**non-empty `type`**. Therefore: `README.md`, `sources/*`, `wiki/**`, and `raw/*/content.md` all
carry frontmatter; `index.md`/`log.md` never do; `inbox/` is out-of-band staging kept near-empty.

## Workflow

```
CAPTURE → ADD (/context-pack-add) → INGEST (/context-pack-ingest) → USE (/context-pack-ask) →
MAINTAIN (/context-pack-lint)
```

1. **Capture** — drop a link/PDF in `inbox/` or paste it to the agent. Human intent is the gate.
2. **Add** — convert the source into `raw/<slug>/` with a deterministic converter (docling /
   trafilatura — never summarize), create a `sources/<slug>.md` stub (`status: captured`). No synthesis.
3. **Ingest** — write the literature note, then create/update `wiki/` pages, wire links, refresh
   `index.md`, append `log.md`, set source `status: ingested`.
4. **Use** — route via `index.md`, grep/read, answer with citations back to `sources/`.
5. **Maintain** — health checks: broken links, orphans, staleness, contradictions, un-ingested
   sources, conformance, gaps.

## Skills

| Skill | Phase | Purpose |
|-------|-------|---------|
| `/context-pack-add` | ingest | Register a source into `raw/` + a `sources/` stub. No synthesis. |
| `/context-pack-ingest` | ingest | Compile raw → literature note → wiki pages + links + index + log. |
| `/context-pack-ask` | use | Answer a question from the KB, with citations. |
| `/context-pack-lint` | maintain | Health-check the bundle and report (optionally fix) issues. |
| `/context-pack-digest` | use | Roll up "what's new/changed since `<date>`" from `log.md`. |

Setup is provided by the standalone `/context-pack-setup` skill (see the `context-pack` repo).
