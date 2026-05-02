# 02 · Requirements

Turn product intent into IDed, testable behaviors. **The spine that prevents features from going missing.**

## Mental model
A requirement is a **stable, named behavior**. Each behavior gets an id that survives renames, refactors, and rewrites of every other artifact. The id is a **tracking number**, not a name. Every test, every commit, every feature file references back to it. If a requirement isn't tracked, it doesn't exist.

Acceptance criteria are not all the same shape. There are at least three legitimate forms:

- **Action / outcome** (Given / When / Then) — for user-triggered behaviors.
- **Invariant / property** ("the system maintains X under conditions Y") — for properties that don't have a single user trigger (e.g. "spouse line auto-preserved while children depend on it").
- **Allow/deny matrix** — for combinatoric rules with many input pairs (e.g. parent-child kind compatibility). Render as a table; each cell is one test case.

Forcing every behavior into Given/When/Then is wrong. Pick the form that minimizes test ambiguity.

## Inputs to load
- `PRODUCT.md` (pillars; every requirement must link one).
- `IDEAS.md` (look for promotion candidates).
- Existing `REQUIREMENTS.md` and `ID-LEGEND.md` if present.
- Any prior product plan (e.g. a sprawling `PRODUCT-PLAN.md`) — extract behaviors verbatim before rewriting.

## Procedure
1. **Pick the id scheme** (flat or namespaced). Record at the top of `REQUIREMENTS.md`. Don't change later.
2. **Detect / extend the legend.** If namespaced, every prefix lives in `ID-LEGEND.md` with one owner file. New prefix → new legend entry in the same change.
3. **Extract atomic behaviors.** One behavior = one id. A behavior is atomic if you can imagine writing one or more tests that pass/fail it independently.
4. For each behavior, fill the row:
   - **ID** — stable, never reused.
   - **Statement** — one sentence, user-visible behavior or system property. **Not implementation** ("uses Postgres" → reject).
   - **Priority** — MoSCoW (Must / Should / Could / Won't-this-cycle).
   - **Pillar(s)** — link from `PRODUCT.md`. If none → move to `docs/backlog.md`.
   - **Acceptance** — pick the form (G/W/T, invariant, or matrix). 1–N entries; do not cap arbitrarily.
   - **Cross-refs** — list ids this behavior depends on or is co-owned with. If co-owned, declare it explicitly: `Co-owned with: V-29a, R-42`.
   - **Notes** — optional; rationale, edge cases, deferrals.
5. **Park parked items.** Anything not Must/Should this cycle → `docs/backlog.md` with a one-line reason.
6. **Open questions.** Whenever you hit a "we'll decide later" → file a `Q-NNN` in `docs/open-questions.md` with `Status: open`. Reference it from the requirement: `Depends on Q-014`.
7. **Audit pillars.** Each pillar in `PRODUCT.md` must be exercised by ≥1 Must-have requirement. If not → either the pillar is decorative (fix `PRODUCT.md`) or you missed a Must (fix here).
8. **Split the file at scale.** When `REQUIREMENTS.md` exceeds ~600 lines or ~50 behaviors, split into `requirements/<area>.md` (one file per prefix) plus an `ID-LEGEND.md` index. Imitate the `family-tree-studio` structure for reference.

## Heuristics
- **Atomicity test:** can you write a failing test for this behavior alone? If you'd need to also implement five others first, you're describing a feature, not a requirement — split.
- **Implementation smell:** verbs like *use*, *via*, *implemented as* indicate implementation leakage. Rephrase to user-visible outcome.
- **Suffix letters** (`R-12a`, `R-12b`) are for inserting closely-related rows after id stabilization without renumbering. Use sparingly.
- **Retired ids:** mark `RETIRED → see R-NNN` in place. Never delete; never reuse.
- **Cross-ref direction:** prefer pointing newer ids at older ids. If an old id needs to point forward, that's a smell — usually a co-ownership case. Mark it.
- **The "single source of truth" rule:** when two requirements would say overlapping things, pick one as authoritative and have the other defer to it. Example: `R-42` defines spouse labeling; `SM-12`, `CTX-02`, `CA-02` all defer to `R-42`.

## Anti-patterns to refuse
- Acceptance criteria like "works correctly" / "is fast." Replace with measurable form.
- Behaviors phrased as solutions ("add a Redis cache").
- Reusing a retired id.
- Letting the file grow past ~600 lines without splitting.
- Inventing requirements not grounded in `PRODUCT.md` or `IDEAS.md`.

## Done criteria
- Every behavior has a stable id, a priority, an acceptance section, and a pillar link.
- Every pillar links to ≥1 Must-have.
- All open decisions appear as `Q-NNN` in `open-questions.md`.
- Legend is consistent (if namespaced).
- File size manageable (split at scale).
