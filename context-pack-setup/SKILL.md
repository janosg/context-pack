---
name: context-pack-setup
description: >
  Use when the user wants to set up / scaffold / provision a knowledge base in the current repo
  (e.g. "set up a KB", "install the context pack skills", "context-pack-setup"). Scaffolds the kb/
  OKF bundle, installs the context-pack-add/context-pack-ingest/context-pack-ask/context-pack-digest/
  context-pack-lint skills into .claude/skills/, wires the uv `kb` converter group, and interviews
  for the KB's domain and page categories. Idempotent: re-run to repair a partial setup; never
  overwrites existing content.
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Bash
---

# context-pack-setup — provision a knowledge base in this repo

Stand up the full knowledge-base machinery in the current repository: the `kb/` Open Knowledge
Format (OKF) bundle, the five primitive `context-pack-*` skills, and the `uv` converter group. Then
interview the user for the KB's domain so the contract is personalized.

This skill is the **thin Claude Code installer** for a portable core. Everything it writes into the
repo (`kb/` + `.claude/skills/`) is plain markdown + POSIX shell with **no Claude-Code-specific
runtime variables** — so the produced KB travels to any capable agent. This file is the only
Claude-Code-specific layer; it uses `${CLAUDE_SKILL_DIR}` to find its bundled assets.

**Idempotent by design.** All copies use `cp -n` (no-clobber): existing files are never overwritten,
so re-running repairs a partial setup and leaves a complete one untouched. `cp -n` also guarantees
the contract and primitives are copied **byte-exact** (no model paraphrasing).

## Procedure

### 1. Resolve roots & detect state

- Assets live at `${CLAUDE_SKILL_DIR}/assets`. If `CLAUDE_SKILL_DIR` is unset, **abort** with a
  clear message: the skill isn't installed correctly — install it first (see `install.sh` in the
  `context-pack` repo, or `cp -r context-pack-setup ~/.claude/skills/`).
- Target = the current working directory (the repo to provision).
- Detect what already exists so you can report created-vs-skipped and skip the interview on repair:
  ```bash
  test -d "${CLAUDE_SKILL_DIR}/assets" || echo "MISSING ASSETS — aborting"
  test -f kb/README.md && echo "kb/README.md exists (repair run)"
  ls .claude/skills/ 2>/dev/null | grep -E '^context-pack-' || echo "no context-pack-* skills yet"
  test -f pyproject.toml && grep -q 'kb *=' pyproject.toml && echo "pyproject has a kb group"
  ```

### 2. Interview (one batched message)

Ask **only if `kb/README.md` is absent** — a repair run already has a personalized contract, so do
not re-ask. Put both questions in a single message:

- **(a) Domain** — *required.* One sentence describing what this KB is scoped to (e.g. "the agentic
  software-development stack we are designing"). If the user skips it, proceed but write a visible
  `TODO` into the contract's domain marker and flag it in the final report.
- **(b) Categories** — the wiki page categories. Default: `concepts, patterns, tools`. The user may
  accept or override. **Reject** any category name colliding with a reserved entry (`index`, `log`,
  `inbox`, `raw`, `sources`).

Do **not** ask for sources or chain ingestion — capture is a separate, explicit step
(`/context-pack-add`).

### 3. Scaffold the bundle (idempotent)

```bash
# no-clobber copy helper. NOTE: on macOS/BSD, `cp -n` exits 1 when it SKIPS an existing
# file (GNU cp exits 0). That skip is the intended idempotent behavior, not an error — so
# swallow it, or a repair run under `set -e` would abort on the first already-present file.
cpn() { cp -n "$1" "$2" 2>/dev/null || true; }

mkdir -p kb/inbox kb/raw kb/sources kb/wiki
# one wiki dir per chosen category (defaults shown):
for c in concepts patterns tools; do mkdir -p "kb/wiki/$c"; done

# copy the reserved/contract files byte-exact, never clobbering:
cpn "${CLAUDE_SKILL_DIR}/assets/kb/README.md"        kb/README.md
cpn "${CLAUDE_SKILL_DIR}/assets/kb/index.md"         kb/index.md
cpn "${CLAUDE_SKILL_DIR}/assets/kb/log.md"           kb/log.md
cpn "${CLAUDE_SKILL_DIR}/assets/kb/sources/index.md" kb/sources/index.md
cpn "${CLAUDE_SKILL_DIR}/assets/kb/wiki/index.md"    kb/wiki/index.md

# .gitkeep in every dir that would otherwise be empty:
touch kb/inbox/.gitkeep kb/raw/.gitkeep
for c in concepts patterns tools; do touch "kb/wiki/$c/.gitkeep"; done
```
`cpn` (no-clobber `cp`) skips anything already present (the repair path); freshly created dirs for
**custom** categories get their own `.gitkeep`.

### 4. Customize the contract

**Only when `kb/README.md` was freshly copied in this run** (never edit a contract the user already
personalized). Use `Edit` on `kb/README.md`:

- **Inject the domain** into the marker block. Replace the line between the markers:
  ```
  <!-- CONTEXT-PACK-SETUP:DOMAIN -->
  The KB is scoped to **{{DOMAIN_SENTENCE}}**.
  <!-- /CONTEXT-PACK-SETUP:DOMAIN -->
  ```
  Substitute `{{DOMAIN_SENTENCE}}` with the user's sentence (or a visible `TODO` if skipped). Keep
  the marker comments — they make future re-personalization mechanical.
- **Set the frontmatter `timestamp`** to today: `date +%F`.
- **Only if categories differ from the default** `concepts, patterns, tools`, apply these four
  coherent edits so the contract stays internally consistent:
  1. **Directory-layout fenced tree** — one line per category with its singular `type`, preserving
     the `↑ EXTENSIBLE` note.
  2. **`type` vocabulary — Wiki line** — Title-case **singular** per category (e.g. `people` →
     `Person`; confirm any ambiguous mapping with the user).
  3. **Wiki-page example comment** — the `# required (… | … | …)` list next to `type: Concept`.
  4. **`## ` section headings** in `kb/index.md` and `kb/wiki/index.md` to match the categories.

### 5. Install the primitive skills

```bash
# reuse the no-clobber helper from step 3 (cp -n that tolerates the BSD skip exit code):
cpn() { cp -n "$1" "$2" 2>/dev/null || true; }

mkdir -p .claude/skills
for s in context-pack-add context-pack-ingest context-pack-ask context-pack-digest context-pack-lint; do
  mkdir -p ".claude/skills/$s"
  cpn "${CLAUDE_SKILL_DIR}/assets/skills/$s/SKILL.md" ".claude/skills/$s/SKILL.md"
done
```
`cpn` skips any same-named skill already present. **Never** install `kb-init` or `context-pack-setup`
into the target — the target ends with exactly the five primitives.

### 6. Wire the `kb` converter group

The converters (`docling`, `trafilatura`) run via `uv run --group kb …`. Decision tree (use `Read`
to inspect, then `Edit`/`Write`):

- **No `pyproject.toml`** → write a minimal one: the `[dependency-groups] kb = [...]` block from
  `${CLAUDE_SKILL_DIR}/assets/pyproject/kb-group.toml`, plus:
  ```toml
  [tool.uv]
  package = false
  ```
- **Has `[dependency-groups]` with a `kb` entry** → leave it untouched.
- **Has `[dependency-groups]` without `kb`** → insert the `kb = [...]` array (with its comment) into
  that table.
- **Has no `[dependency-groups]`** → append the whole block from the asset file.
- **Non-Python / non-`uv` repo** → still write the minimal `pyproject.toml`, and **warn** that the
  converters need `uv` installed; without it the `context-pack-add`/`context-pack-ingest` skills fall
  back to LLM transcription (slower, less faithful).

**Never run `uv sync`** — leave dependency installation to the user.

### 7. Report

Summarize:
- **Created vs skipped** for: the `kb/` tree, each of the five skills, and `pyproject.toml`
  (created / kb-group inserted / already present).
- The **domain** captured (or the `TODO` flag) and the **categories** used.
- **Next steps:** `uv sync --group kb`; then `/context-pack-add <url-or-file>` →
  `/context-pack-ingest <slug>` → `/context-pack-ask "…"`; and "re-run `/context-pack-setup` to
  repair a partial setup."

## Rules

- **Never overwrite existing content** — `cp -n` everywhere; this is what makes re-runs safe and the
  repair path work.
- **Portability hard rule:** nothing written into the target repo (`kb/`, `.claude/skills/`,
  `pyproject.toml`) may contain a `${CLAUDE_…}` token. Those files are tool-agnostic markdown/shell.
- **Byte-exact core:** the contract and the five primitives are copied, never regenerated.
- The target ends with **five** skills (`context-pack-add`, `context-pack-ingest`,
  `context-pack-ask`, `context-pack-digest`, `context-pack-lint`) — not `kb-init`, not
  `context-pack-setup`.
