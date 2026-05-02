---
name: split-feature
description: Break a too-large `F-NNN` into 2–4 vertical slices, each independently shippable in 1–3 days. Invoke when `04-feature-spec` produces a checklist that doesn't fit a single slice.
---

A feature that doesn't fit 1–3 days is a planning bug, not a delivery bug. This skill splits one `F-NNN` into 2–4 child features, each a vertical slice (end-to-end thin path), each with its own id, contract, and acceptance criteria.

## When to invoke

- `04-feature-spec` produced a checklist longer than ~3 days of work.
- The feature spec has ≥6 acceptance criteria spanning ≥3 modules.
- User says "this is too big", "split it", "vertical slices", "break this down".
- Mid-`06-implement-slice` you realise the slice won't fit. Stop and split.

## Inputs

- The oversized `docs/features/F-PARENT-*.md`.
- `docs/PRODUCT.md` (pillars — to ensure each slice carries product value).
- `docs/REQUIREMENTS.md` — to map requirement IDs to slices.
- `docs/backlog.md` — destination for anything that doesn't make the cut.

## Procedure

1. **Identify the spine of value.** The smallest end-to-end path through the feature that a real user could exercise. This is slice 1.
2. **List independent capability axes.** Each axis is something the spine could grow along (more inputs, more outputs, more validation, more transports). One axis = one slice.
3. **Draft 2–4 child features:**
   - `F-CHILD-1`: the spine. Acceptance criteria = the minimum behaviors that make slice 1 shippable.
   - `F-CHILD-2..N`: one axis each.
   - Anything that doesn't fit → `docs/backlog.md` with a one-line note pointing back to `F-PARENT`.
4. **Each child gets:**
   - Its own `F-NNN` id (next free integers; suffix letters allowed).
   - Its own contract (narrower than the parent's).
   - Its own acceptance criteria (subset of parent's, plus any new ones the slice introduces).
   - Its own out-of-scope list — explicitly listing the *other* slices.
5. **Update the parent file:**
   - Status → `superseded by F-CHILD-1, F-CHILD-2, …`.
   - Keep the original contract for traceability. Do not delete.
6. **Sanity check.** For each child, ask: "Could a user notice this was shipped?" If no, it's not a vertical slice — it's horizontal. Re-split.
7. **Run the Consistency Invariant Check** on `F-CHILD-1` (the next-up slice). Report PASS/FAIL.
8. **Order the slices.** Recommend an order based on `(value × learning) / risk`. The first slice should be the one that teaches you the most.

## Heuristics

- **Vertical, not horizontal.** Don't split into "frontend" / "backend" / "tests". Each slice must touch all layers.
- **2–4 children, never more.** If you'd produce 5+, the parent is actually two parents. Re-frame as `F-PARENT-A` and `F-PARENT-B`.
- **Slice 1 should be embarrassing.** The spine often looks too thin to ship. Ship it anyway. That's the point.
- If a slice depends on another slice's API not yet shipped, **mock it explicitly** in the spec.

## Anti-patterns

- Horizontal splits ("write the schema first, then the API, then the UI"). Useless — each piece can't be shipped.
- Renaming `F-PARENT` and pretending it's smaller. Don't reuse ids.
- Putting >50% of the parent's behaviors into slice 1. That's not a slice; that's the whole feature.
- Splitting without updating the parent's status. Orphan parents corrupt traceability.

## Done criteria

- 2–4 child `F-NNN-*.md` files exist, each with contract + acceptance criteria + out-of-scope.
- Parent `F-NNN-*.md` is marked `superseded by …`.
- A recommended slice order exists, with one-sentence rationale per slice.
- Consistency Invariant Check on `F-CHILD-1` reports PASS or names the artifact gap.
- Anything cut sits in `docs/backlog.md` with a backlink to the parent.
