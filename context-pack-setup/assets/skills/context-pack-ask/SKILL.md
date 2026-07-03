---
name: context-pack-ask
description: >
  Answer a question using ONLY the knowledge base in kb/, with citations. Use only when the user
  explicitly wants a KB-grounded answer — e.g. "what does the KB say about…", "according to my
  notes…", "ask the knowledge base…". Do NOT trigger on general questions that aren't about the KB.
  Routes via the index, greps the markdown, and cites sources; can promote a good answer to a wiki page.
---

# context-pack-ask — query the knowledge base

Answer a question using only what the KB actually contains, with citations the user can verify.

## First: orient (don't read the whole contract)

A query doesn't need the full `kb/README.md`. Start from `kb/index.md` and grep `kb/`; consult
specific sections of `kb/README.md` (layout, link style) only if you actually need them.

## Steps

1. **Route.** Read `kb/index.md` (and `wiki/index.md` / `sources/index.md`) to find candidate pages
   by topic. Don't read everything — use the index as a routing table.
2. **Retrieve.** `grep -ri <terms> kb/` for the question's key terms to catch pages the index didn't
   surface. Read the most relevant `wiki/` pages first (synthesized truth), then `sources/` notes for
   detail/provenance.
3. **Answer with citations.** Synthesize a direct answer. Cite each claim with a bundle-absolute link
   to the `wiki/` or `sources/` page it came from. Prefer the wiki's compiled summary; drop to
   `sources/` or `raw/` when precision matters.
4. **Be honest about gaps.** If the KB doesn't cover it, say so plainly. Offer to `/context-pack-add`
   a source to fill the gap rather than answering from general knowledge. If you do add general
   knowledge, label it clearly as not-from-the-KB.
5. **Optionally promote.** If the answer is durable and reusable, offer to capture it: update an
   existing `wiki/` page (rewrite `## Summary`, append `## Timeline`) or create a new one, then
   refresh `index.md` and append to `log.md`. Only do this with the user's go-ahead.

## Rules

- Ground answers in the KB; never silently substitute general knowledge for what the notes say.
- Every non-trivial claim gets a citation.
- Reading is free; writing back requires explicit intent.
