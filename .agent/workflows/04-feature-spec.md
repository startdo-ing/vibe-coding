# 04 · Feature Spec

Open one `docs/features/F-NNN-<slug>.md` per vertical slice. **The realistic entry point in vibe coding** — most projects start here.

## Mental model
A feature is the **unit of execution**. It is the only artifact heavily edited *during* implementation. Its job is to:

1. Bind a slice of work to one or more requirement ids (the "what").
2. Pin down a concrete public contract (the "how, externally").
3. List every test that proves the slice works.
4. Be small enough to ship in 1–3 days.

A feature spec is also the place where **gaps in upstream artifacts surface**. While drafting it, you will inevitably notice missing requirements, missing architectural rules, or unanswered questions. The agent's job is to **promote those gaps upstream** before writing tests, not to paper over them in the feature file.

## Inputs to load
- `PRODUCT.md` (pillars).
- `REQUIREMENTS.md` (or `requirements/`) and `ID-LEGEND.md`.
- `ARCHITECTURE.md`.
- `docs/open-questions.md`.
- Existing `docs/features/F-*.md` to avoid duplicate scope.
- The user's intent for this feature (chat, scratch, or `IDEAS.md` entry).

## Procedure
1. **Pick the next feature.** Scope = 1–3 requirements that ship together as a vertical slice. If you need >3, split into multiple features.
2. **Allocate the next `F-NNN` id.** Sequential, no reuse.
3. **Create `docs/features/F-NNN-<slug>.md`** from the template.
4. **Link requirements.** List the `R-*` (or namespaced) ids this feature implements.
5. **Run the consistency invariant** (from README). For each unmet check, **stop and fix the upstream artifact**:
   - Behavior in scope but no requirement id? → run `02-requirements` first.
   - Architectural choice unaccounted for? → update `ARCHITECTURE.md` or write an ADR (`08-adr`).
   - Pillar missing? → update `PRODUCT.md`.
   - Decision deferred? → file a `Q-NNN` and resolve before proceeding.
6. **Write the public contract.** Concrete, no TBDs:
   - CLI: exact flag spelling, exit codes, output schema.
   - Functions: full signatures with types.
   - HTTP: route, method, request/response schema, error codes.
   - DB: schema delta (DDL or migration name).
   - Events: payload schema.
7. **Write the test list.** One bullet per acceptance criterion from each linked requirement, plus edge cases the requirement implies but doesn't enumerate. Each bullet states the form (`G/W/T` test, invariant test, table-driven test).
8. **Write the impl checklist.** Ordered, small commits. Each checklist item should map to one commit.
9. **Write "out of scope" explicitly.** This is the single best defense against AI scope creep. List what this slice intentionally does not do, with a pointer to where it lives instead (later feature, backlog).
10. Set status: `drafting`.

## Heuristics
- **The "three layers" rule:** if a feature touches more than three layers from `ARCHITECTURE.md`, it's probably two features. Split.
- **Co-owned requirements** (e.g. `PRF-*` ↔ `V-40..V-57`): a feature touching the topic must list **all** co-owners under linked requirements; it's a hard signal that other parts will need updates.
- **Contract before tests.** Tests reference the contract; the contract must be concrete first.
- **Vertical, not horizontal.** Implement one user-visible behavior end-to-end (DB → service → CLI → UI). Do not implement "all schema first, all services next."
- **A feature without a `docs/features/F-NNN.md` file does not exist.** No silent work.

## Anti-patterns to refuse
- Features without linked requirement ids.
- "Out of scope" left blank.
- Vague contracts ("returns appropriate response") — replace with the actual schema.
- Test list that doesn't cover every linked acceptance criterion.
- Features that combine unrelated requirements just because they touch the same file.

## Aborting a feature (don't silently delete)

If during drafting or implementation it becomes clear the feature should not ship:

1. Set `Status: abandoned` in `F-NNN.md`.
2. Fill the `## Abandonment` block: reason (what made it wrong, not just unwanted), what `R-*` survive, what `R-*` retire, the article slug.
3. Move the file to `docs/features/_abandoned/` (don't delete — the id is permanent and the lesson is durable).
4. Mark superseded `R-*` as `RETIRED` in `REQUIREMENTS.md`. **Do not reuse the F-NNN id.**
5. Run `0b-write-article` — abandonment is a high-signal lesson by definition.
6. Update `CHANGELOG.md` with one line: `F-NNN: abandoned — <one-sentence reason>`.

## Done criteria
- File exists with all sections filled.
- Linked requirement ids cover the feature's full surface.
- Consistency invariant from README passes.
- Status set to `drafting`; ready for `05-test-first`.
