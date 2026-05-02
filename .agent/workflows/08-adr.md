# 08 · Architecture Decision Record

Capture a decision in two paragraphs. Highest-ROI artifact when working with AI agents — they lose the *why* between sessions; the ADR is what you paste back in.

## Mental model
ADRs are **immutable history**. You never edit an accepted ADR's body — to reverse a decision, write a new ADR that supersedes the old one. The chain of supersessions is the value. A team / agent reading the codebase three months later can replay the reasoning without you in the room.

Tests of "real decision" (worth an ADR):

- Reversing it later requires non-trivial work.
- A future agent would otherwise re-litigate it.
- It picks among ≥2 viable alternatives.

Examples: runtime choice, ORM, auth strategy, error model, layer boundaries, deployment target, testing framework, naming convention that affects many files, library replacement.

**Categories** (front-matter `category:`): `architecture` (default) · `security` · `data` · `process` (workflow / skill tuning — e.g. *"we tried doing X mid-spec for F-021 and it didn't fit because…"*). Process ADRs are how the playbook itself learns; without them, the same workflow misfit recurs.

## Inputs to load
- The decision context (feature file, bug report, refactor plan).
- `docs/adr/*` to find the next number and any related ADRs.
- `ARCHITECTURE.md` (the ADR may update this).

## Procedure
1. **Allocate the next number.** `docs/adr/NNNN-<slug>.md`. Zero-padded to 4 digits. Monotonic.
2. **Fill the four sections.** Total length ≤ 1 page:
   - **Context** — what is the problem; what constraints, prior decisions, and forces apply.
   - **Decision** — what we chose, in one declarative sentence, then a short paragraph if needed.
   - **Alternatives** — ≥2 alternatives we did *not* choose, with one-line "why it loses". Include "do nothing."
   - **Consequences** — positive, negative, what becomes easier, what becomes harder.
3. **Status line:** `accepted` (default). Other valid: `proposed` (under discussion), `superseded by ADR-NNNN`, `deprecated`. Never `draft`/`wip` in the committed file.
4. **Cross-link.** Add links to related ADRs, requirements, and feature files. If the ADR changes a rule in `ARCHITECTURE.md`, update `ARCHITECTURE.md` in the same change with `(see ADR-NNNN)`.
5. **Never edit an accepted ADR's body.** To reverse: write a new ADR; mark old one `superseded by ADR-NNNN`.

## Heuristics
- **No alternatives → not an ADR.** That's a memo or a comment.
- **>1 page → split.** Two decisions disguised as one.
- **Decided before the ADR was written → still write it.** The ADR is for the next reader, not for you.
- **Trivial choice ("we use kebab-case file names") → put it in `ARCHITECTURE.md` conventions instead.** ADR is for *real* decisions.

## Anti-patterns to refuse
- ADRs without alternatives.
- ADRs > 1 page.
- Editing past ADR bodies in place.
- "Deciding" something then implementing the alternative without updating the ADR.
- Vague decisions ("we will be careful about X"). Decisions are concrete commitments.

## Done criteria
- File numbered, dated, statused.
- Four sections present and concrete.
- Cross-links in place.
- `ARCHITECTURE.md` updated if the decision changed a rule there.
