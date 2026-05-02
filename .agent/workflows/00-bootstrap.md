# 00 · Bootstrap

Lay down the artifact scaffold. **Run once per project.** Idempotent — safe to re-run.

## Mental model
A new project has no spine. Without the spine, AI edits drift. Bootstrap is purely structural: it creates files with `TODO:` markers and **never invents content**. Real content comes from later workflows.

## Inputs to load
- The repo root.
- A one-line description of the project (from the user).
- Any existing artifacts the user already has (e.g. an `idea.md`, prior plan, half-written README).

## Procedure
1. Detect existing state. List what is already present:
   - `IDEAS.md`, `PRODUCT.md`, `ARCHITECTURE.md`, `REQUIREMENTS.md` (or `requirements/`), `CHANGELOG.md`.
   - `docs/features/`, `docs/adr/`, `docs/open-questions.md`, `docs/backlog.md`, `docs/SPINE-MAP.md`.
   - `articles/` and `articles/INDEX.md`.
   - `tools/audit.sh` and any pre-push / CI hook wiring the audit.
2. **Do not overwrite anything that exists.** For missing files only, create them from the matching template under `.agent/workflows/templates/`.
3. If the user supplied a rough idea or prior plan, copy it verbatim into `IDEAS.md` under a dated heading. Do **not** restructure it yet — that is workflow `0a`.
4. Pick the id scheme (flat vs namespaced) — ask the user if unclear. Record the choice in a one-line note at the top of `REQUIREMENTS.md`.
5. Create `docs/adr/0001-record-architecture-decisions.md` declaring "we use ADRs from this point forward" if no ADR exists.
6. Create `articles/INDEX.md` from the canonical scaffold (header, table headers, categories, conventions) if missing. Do not pre-populate rows.
6a. **Seed the articles folder.** Copy each file from `vibe-coding/articles/seed/` into the project's `articles/` directory if a same-named article does not already exist. These are the canonical AI-failure-mode lessons (`additive-drift`, `hallucinated-apis`, `fabricated-done`, `snapshot-test-theatre`, `mock-the-thing-under-test`). Append matching rows to `articles/INDEX.md`. They survive `0c-prune-articles` until a project-specific lesson supersedes them.
7. Create `docs/SPINE-MAP.md` from `templates/SPINE-MAP.template.md` if missing — the one-page entry-point index for new contributors.
8. Copy `tools/audit.sh` from this framework into the project root if not present, mark executable, and suggest wiring it into pre-push / CI.
9. Print a checklist of next-step workflows the user should run, ordered by their actual entry point (idea-pile → `0a`; vision-first → `01`; feature-first → `04`).

## Heuristics
- "How big is this app?" → flat scheme below ~50 behaviors, namespaced above.
- If `package.json` / `Cargo.toml` / etc. exists, also note tech stack at the top of `ARCHITECTURE.md` (just the fact, no opinions yet).

## Anti-patterns to refuse
- Filling in vision / pillars / requirements during bootstrap. That is workflow 01–02.
- Overwriting an existing artifact even if it looks unstructured. Move it to `IDEAS.md` if needed, but preserve the original.
- Creating directories the project doesn't yet need (e.g. `docs/features/` empty when there are no features).

## Done criteria
- Every spine artifact either pre-existed or has been created from template.
- The user has a printed list of "what to fill in next."
- No fabricated content.
