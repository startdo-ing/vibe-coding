# Vibe Coding Workflows

A small set of agent workflows that turn an idea into a maintainable codebase **with traceability from requirement → test → code**.

> **Single entry point:** [`vibe-coding/AGENT.md`](../../AGENT.md). Point Copilot there and state your request in plain English. This README is the index of workflows; `AGENT.md` is the dispatcher.

> **Workflows vs skills.** Workflows are the **sequenced loop** (spec → test → implement → prune → audit). [Skills](../skills/README.md) are **on-demand techniques** invokable inside any workflow.

## Artifacts (the "spine")

| File / dir                  | Cadence       | Purpose                                                     |
| --------------------------- | ------------- | ----------------------------------------------------------- |
| `IDEAS.md`                  | always open   | raw, unstructured ideas                                     |
| `PRODUCT.md`                | rare          | vision, pillars, target user, anti-persona, glossary        |
| `ARCHITECTURE.md`           | rare          | layers, dependency rules, conventions, test determinism     |
| `REQUIREMENTS.md`           | per release   | IDed behaviors with acceptance criteria                     |
| `docs/features/F-*.md`      | per feature   | design + contract + impl checklist + test list + status     |
| `docs/features/_abandoned/` | as-needed     | features that died; ids retained, lessons captured          |
| `docs/adr/NNNN-*.md`        | per decision  | context, decision, alternatives, consequences (immutable)   |
| `docs/open-questions.md`    | always open   | `Q-NNN` items with `Status: open / decided → ADR-NNNN`      |
| `docs/backlog.md`           | always open   | anything not P0/P1 in current cycle                         |
| `CHANGELOG.md`              | per merge     | entries keyed to `F-*` ids                                  |
| `articles/*.md` + `INDEX.md`| trigger-driven| short educational lessons; persistent agent memory          |
| `tools/audit.sh`            | per PR / push | mechanical traceability audit                               |

## The flow is non-linear

The numbers are **artifact-dependency precedence**, not a temporal sequence.

```
                         ┌──────────────┐
                         │   IDEAS.md   │  ← capture-first
                         └──────┬───────┘
                                │
         ┌──────────────────────┼──────────────────────┐
         ▼                      ▼                      ▼
   ┌───────────┐         ┌──────────────┐       ┌──────────────┐
   │ PRODUCT   │◄───────►│ REQUIREMENTS │◄─────►│ ARCHITECTURE │
   └─────┬─────┘         └──────┬───────┘       └──────┬───────┘
         │                      │                      │
         └──────────────────────┼──────────────────────┘
                                ▼
                       ┌─────────────────┐
                       │  FEATURE  F-NNN │  ← unit of execution
                       └────────┬────────┘
                                ▼
                ┌──────── test-first (05) ───────┐
                │  implement-slice (06)          │
                │  refactor-prune (07)           │
                │  adr (08, if needed)           │
                │  review-traceability (09) ─────┘
                ▼
                done → CHANGELOG entry
```

### Legitimate entry points

| You start with…                         | First workflow         |
| --------------------------------------- | ---------------------- |
| A vague vision                          | `01-product`           |
| A concrete feature in mind              | `04-feature-spec`      |
| A pile of mixed-shape ideas             | `0a-capture-ideas`     |
| A bug or regression                     | `06b-fix-bug`          |
| A non-trivial lesson worth keeping      | `0b-write-article`     |
| Stale lessons folder / quarterly review | `0c-prune-articles`    |
| Empty repo                              | `00-bootstrap`         |

## The consistency invariant

**Before any code is written for a feature, all four upstream artifacts must agree.** That is the only invariant.

For an `F-NNN` to enter `05-test-first`, the agent must verify:

- [ ] The feature has a stable `F-*` id and a written contract (signatures / flags / routes / schema).
- [ ] Every behavior the contract introduces has a matching requirement id with acceptance criteria.
- [ ] Every architectural choice the feature relies on is documented or has an ADR.
- [ ] Every requirement links to a pillar in `PRODUCT.md`.
- [ ] Every open question the feature depends on (`Q-NNN`) is `decided`.

Any check fails → don't write code. Fix the artifact gap first.

## Rules of the road

1. Every commit message references a feature id (`F-014: …`).
2. Every test name references a behavior id.
3. A feature is not done without passing tests derived from acceptance criteria.
4. Refactor with a deletion budget after every slice (workflow 07).
5. If a real decision was made, write an ADR. Two paragraphs is enough.
6. Behavior ids are stable forever. Retire, don't reuse.
7. Open questions are tracked, not buried (`Q-NNN` in `open-questions.md`).
8. Verify, don't claim. No "done" without a Reality Check transcript with a fingerprint.
9. On the second failed fix, write a retro before attempt #3.
10. Capture lessons. When a fix takes >1 attempt or reveals a misunderstanding, file an article.
11. Tests are deterministic. No wall-clock, no unseeded RNG, no live network.
12. Spine enforcement is mechanical. Run `tools/audit.sh` on PR / pre-push.
13. Slice = one invariant pass + one Reality Check. Calendar days are a smell, not the unit.

## ID conventions

The framework is id-scheme-agnostic. Pick one and stick with it:

- **Flat scheme** (small projects): `R-001`, `F-001`, `Q-001`, `ADR-0001`.
- **Namespaced scheme** (medium-large projects): prefixes scoped by domain — `SEL-08`, `NAV-12`, `R-06`. Required when count exceeds ~50 behaviors.

Whichever scheme: ids are stable, never reused. Suffix letters (`-01a`, `-01b`) allowed to insert closely-related rows. Mark deletions `RETIRED` in place.

## How to invoke a workflow

Each file is a self-contained prompt for the agent. Two ways:

1. **Reference by path:** "follow `.agent/workflows/04-feature-spec.md` for `<feature>`".
2. **Paste inline:** copy the body into chat.

Each workflow is structured the same way:

- **Mental model** — what the agent should believe before acting.
- **Inputs to load** — exact files to read first.
- **Procedure** — numbered steps.
- **Heuristics** — decision rules for ambiguity.
- **Anti-patterns to refuse** — what *not* to do.
- **Done criteria** — verifiable exit conditions.

The discipline lives in the procedures, not in the diagram.
