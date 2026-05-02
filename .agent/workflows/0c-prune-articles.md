# 0c · Prune Articles

Quarterly review of `articles/`. Mark stale, mark superseded, **never silently delete**. Without this workflow the lessons folder rots: contradictory advice across model versions, library quirks that no longer apply, "best practices" superseded by ADRs nobody linked.

## Mental model

Articles are the agent's persistent memory. Memory that isn't curated misleads. Three failure modes:

1. **Drift** — a library/runtime/model behavior changed; the article still says the old thing.
2. **Contradiction** — two articles disagree because each was right at the time it was written.
3. **Bloat** — `INDEX.md` grows past the point an agent will actually read it at session start.

`0c-prune-articles` is the maintenance pass. Run it on a quarterly cadence, or when `INDEX.md` exceeds ~50 entries, or when an article was clearly relied on and turned out to be stale.

## Inputs to load

- `articles/INDEX.md` — full list.
- Every article whose `review_by:` falls in or before the current quarter.
- Recent ADRs that may have superseded older guidance.
- Recent `articles/` of category `agent-workflow` or `negative-result` (most likely to drift).

## Procedure

1. **Build the candidate list:**
   - Articles with `review_by` ≤ today.
   - Articles whose stated `model:` is no longer the project's primary model.
   - Articles older than 12 months without a review.
   - Articles flagged by users or by other articles' `supersedes:` chains.
2. **For each candidate, classify:**
   - **Confirm-and-extend** — still correct. Update `review_by` to 2 quarters out. No content change. Note the confirmation date in the front-matter (`last_reviewed:`).
   - **Supersede** — partially or fully wrong, but the lesson is still recoverable. Write a *new* article that `supersedes:` the old one; the old one stays (append-only) but gains a `superseded_by:` field and a banner at the top: *"Superseded by `<new-slug>` on YYYY-MM-DD. Kept for historical context."*
   - **Retire** — wrong, harmful, or obsolete. Add a `retired: YYYY-MM-DD` field and a top-of-file banner: *"RETIRED YYYY-MM-DD: <one-line why>. Do not act on this article."* Update the index entry to strike through and tag `RETIRED`. **Do not delete the file.** Lessons-about-being-wrong are themselves lessons.
3. **For superseded / retired articles, file a meta-article** (`category: process`) only when the *reason* is generalizable: a recurring article-rot pattern, a model-behavior shift, a library version that broke many articles at once. One meta per pruning pass max.
4. **Resolve contradictions.** For any pair of `INDEX.md` entries whose categories and `applies_to` overlap, read both. If they disagree, pick the newer (or the one with more evidence in current ADRs), supersede the loser. Surface unresolvable disagreements as `Q-NNN`.
5. **Re-grade the index format.** If `INDEX.md` exceeds ~50 entries, split it by category (`articles/INDEX-bug-pattern.md`, etc.) and keep the top-level `INDEX.md` as a category index. Agents lazy-load by category.
6. **Write the pruning summary** at the bottom of `INDEX.md` (overwritten each quarter):
   ```
   ## Last pruned — YYYY-Qn
   - Reviewed: N
   - Confirmed-and-extended: N
   - Superseded: N — slugs: <list>
   - Retired: N — slugs: <list>
   - Unresolved Q-NNN: <list>
   - Next review due: YYYY-Qn
   ```
7. **Run `tools/audit.sh --articles`** (or the manual equivalent) to confirm no `articles/*.md` is missing from `INDEX.md` and no index entry points at a missing file.

## Heuristics

- **Default to confirm-and-extend** when in doubt. Articles aren't expensive to keep.
- **Supersede over edit.** The original is dated context; the new one is current guidance. Both are useful.
- **A retired article is more valuable than a deleted one** for the next agent that encounters the same wrong intuition.
- **Quarterly is enough.** More often = busy work. Less often = drift compounds.

## Anti-patterns

- Deleting articles. Always retire-in-place.
- Editing the body of past articles. They are dated lessons; supersede instead.
- Skipping a quarter because "no articles changed". The articles didn't change; the world did.
- Treating `0c` as `0b`'s inverse. They're complements: `0b` writes; `0c` curates.
- Mass-retiring on a model upgrade without re-reading. Many lessons survive model changes.

## Done criteria

- Every candidate (per Step 1) has been classified and its front-matter updated.
- Superseded articles have `superseded_by:` and a banner; new superseding article exists.
- Retired articles have `retired:` and a banner; index entry struck-through.
- Contradictions resolved or filed as `Q-NNN`.
- `## Last pruned` summary updated in `INDEX.md`.
- Audit confirms index ↔ files match.
- Next review date set.
