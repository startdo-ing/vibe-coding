# 01 · Product

Draft / refine `PRODUCT.md`. Stable for months; edit rarely.

## Mental model
`PRODUCT.md` is the **veto document**. Its job is not to describe the app — that's `REQUIREMENTS.md`. Its job is to give every future feature decision a yes/no test: "does this strengthen one of the pillars?" If a pillar can't veto anything concrete, it's decoration.

## Inputs to load
- `IDEAS.md` (especially `[constraint]`-tagged items — they often become pillars).
- The user's idea description, if PRODUCT.md is still empty.
- Existing `PRODUCT.md` if updating.

## Procedure
1. If `PRODUCT.md` is empty: interview the user with **at most 5 questions**, derived from gaps in the template:
   - Who is the **primary** user? Anti-persona?
   - Top 3 jobs-to-be-done (concrete sentences, not adjectives).
   - The **3 pillars**.
   - Hard non-goals for v1.
   - Glossary terms the project will use repeatedly.
2. For each pillar, write a **one-paragraph veto test**: "A feature strengthens pillar X if it does Y. A feature violates pillar X if it does Z." If you can't write Z concretely, the pillar is too vague — push back.
3. Fill the glossary. Every term that appears in `REQUIREMENTS.md` but is not standard English/tech vocabulary belongs here.
4. **Length cap: one page.** If it grows, push detail into `REQUIREMENTS.md` or `docs/backlog.md`.
5. After the first concrete feature ships, return to `PRODUCT.md` and tighten the pillars based on what you actually built. Often the real pillar is different from the originally claimed one.

## Heuristics
- "Fast, flexible, easy" → reject. Force concrete tradeoffs ("fast for cron, slow for first-run is OK").
- If pillars overlap with a competitor's, you're describing the category, not the product. Restate.
- A pillar should be **falsifiable on review**: "did the last 3 features strengthen this pillar?" If you can't answer, it's vague.
- Anti-persona is mandatory. "We do not serve K8s operators" / "we do not serve casual users." Forces clarity.

## Anti-patterns to refuse
- Marketing copy. This file is for engineering decisions.
- Feature lists in `PRODUCT.md`. Those go in `REQUIREMENTS.md`.
- Pillars without veto tests. Decoration.

## Done criteria
- 3 pillars, each with a veto test.
- Anti-persona explicitly named.
- Glossary covers every domain term used elsewhere.
- One page or less.
