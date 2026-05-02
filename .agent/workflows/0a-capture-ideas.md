# 0a · Capture Ideas

Soak up raw ideas without committing to structure. This is the **most common entry point in vibe coding** — you have a mixture of features, examples, intuitions, and constraints, and you want them recorded before they slip.

## Mental model
Ideas are cheap. Structure is expensive. Capture first, structure later. `IDEAS.md` is a graveyard *and* a feeder: most entries die there; the survivors get promoted into `PRODUCT.md` / `REQUIREMENTS.md` / `docs/features/` when they prove worth it. **No ID is assigned at this stage.**

## Inputs to load
- The user's brain dump (chat, voice memo, scratch file).
- `IDEAS.md` (existing).
- Optionally: existing `PRODUCT.md` and `REQUIREMENTS.md` to detect duplicates.

## Procedure
1. Append a dated section to `IDEAS.md`: `## YYYY-MM-DD — <one-line topic>`.
2. Capture each idea as a single bullet. Do **not** classify, prioritize, or design yet. One sentence per bullet is fine.
3. For each bullet, optionally tag it with a single keyword in square brackets to aid later promotion: `[ux]`, `[data]`, `[arch]`, `[risk]`, `[example]`, `[constraint]`.
4. If an idea is clearly a feature (concrete, scoped, user-visible), add a separate `→ promote candidate` marker. Do not promote here; that is workflow `04`.
5. If an idea is a question with no decision yet, add `→ Q?` — agent will lift it into `open-questions.md` next time workflow `02` runs.
6. **Do not delete ideas.** If something is rejected later, mark it `~~struck~~` with a one-line reason. The graveyard is the value.

## Heuristics
- **Don't ask the user to clarify during capture.** The point of capture is friction-free; clarification belongs to promotion.
- If an idea contradicts an earlier idea, keep both and add `[conflicts with: <ref>]`.
- If an idea is actually a *constraint* (e.g. "must run offline"), tag `[constraint]` — these tend to become pillars or architecture rules.
- Ideas often repeat across sessions. Tolerate dups; promotion is when you de-dup.

## Anti-patterns to refuse
- Drafting a `PRODUCT.md` from raw ideas in one shot. Always go through `IDEAS.md` first; promote selectively.
- Assigning behavior IDs (`R-*`, `F-*`) at this stage.
- Editing prior dated sections. Append-only.

## Decay
Ideas older than ~6 months that were never promoted are noise. During the next `0c-prune-articles` pass, archive them by moving the dated section into `IDEAS-archive.md` with a one-line "never promoted" note. Don't delete — the graveyard remains the value, but the active file should fit on one screen.

## Done criteria
- New ideas appended under today's date, no duplication of structure.
- Promotion candidates and open questions flagged inline.
- `IDEAS.md` is no larger than necessary; no premature reorganization.
