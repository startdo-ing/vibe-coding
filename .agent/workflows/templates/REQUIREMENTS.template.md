# Requirements

> Stable, IDed, prioritized, testable. The spine that links `PRODUCT.md` to tests and code.

## Conventions

- **ID scheme:** `FLAT (R-NNN)` | `NAMESPACED (XXX-NN per ID-LEGEND.md)`. *Pick one; record at top.*
- IDs are **stable** and **never reused**. Suffix letters (`-01a`, `-01b`) are allowed for inserting closely related rows without renumbering.
- Mark deletions `RETIRED → see X-NN` in place. Do not delete entries; do not reuse numbers.
- Each requirement has a **Priority** (MoSCoW: Must / Should / Could / Won't-this-cycle).
- Each requirement links **≥1 pillar** from `PRODUCT.md`. None → move to `docs/backlog.md`.
- **Acceptance form** must be one of:
  - `G/W/T` — Given / When / Then bullets, for user-triggered actions.
  - `INVARIANT` — system property statements, for properties without a single trigger.
  - `MATRIX` — table of input combinations, each cell a test case, for combinatoric rules.
- **Co-ownership:** when a requirement governs a topic shared with other requirements, list `Co-owned with: X-NN, Y-NN`. All co-owners must update together.
- **Cross-references** point at the authoritative requirement (e.g. "label rule per R-42"). Avoid duplicate rules — pick a single source of truth and have others defer to it.
- **Open questions** that block this requirement are tracked as `Q-NNN` in `docs/open-questions.md` and listed under `Depends on Q-…`.

When this file exceeds ~600 lines or ~50 requirements, **split** into `requirements/<area>.md` plus an `ID-LEGEND.md` index.

---

## R-001 — <one-sentence statement>

- **Priority:** M
- **Pillar(s):** TODO
- **Co-owned with:** *(optional)* TODO
- **Depends on:** *(optional)* Q-NNN
- **Statement:** TODO. User-visible behavior or system property. Not implementation.
- **Acceptance form:** `G/W/T`
- **Acceptance:**
  - **AC1.** Given <state>, when <action>, then <observable outcome>.
  - **AC2.** Given <state>, when <action>, then <observable outcome>.
- **Notes:** *(optional)* TODO.

## R-002 — <one-sentence statement>

- **Priority:** M
- **Pillar(s):** TODO
- **Statement:** TODO.
- **Acceptance form:** `INVARIANT`
- **Acceptance:**
  - **INV1.** The system maintains <property> under <conditions>.
  - **INV2.** TODO.
- **Notes:** TODO.

## R-003 — <one-sentence statement>

- **Priority:** S
- **Pillar(s):** TODO
- **Statement:** TODO.
- **Acceptance form:** `MATRIX`
- **Acceptance:**

  Each non-empty cell is one test case.

  |               | input-B-1   | input-B-2   | input-B-3   |
  | ------------- | ----------- | ----------- | ----------- |
  | **input-A-1** | outcome     | outcome     | outcome     |
  | **input-A-2** | outcome     | outcome     | outcome     |
  | **input-A-3** | outcome     | outcome     | outcome     |

- **Notes:** TODO.

## R-004 — <co-ownership example>

- **Priority:** M
- **Pillar(s):** P1
- **Co-owned with:** R-042, V-29a *(authoritative source: R-042; this row defers for the rendering aspect)*
- **Statement:** TODO.
- **Acceptance form:** `G/W/T`
- **Acceptance:**
  - **AC1.** Defers to `R-042` for label rule. Given R-042 holds, when <action>, then <observable outcome consistent with R-042 plus this row's contribution>.
- **Notes:** Any change to label rule must update R-042 first; this row tracks consequences.
