# F-NNN — <slug>

- **Status:** drafting | tests-failing | implementing | refactoring | done | abandoned
- **Owner:** TODO
- **Linked requirements:** R-NNN, R-NNN
- **Linked ADRs:** *(if any)* ADR-NNNN
- **Depends on Q:** *(if any — must be `decided` before workflow 05)* Q-NNN
- **Estimated slices:** 1 *(re-estimate if `split-feature` fires)*
- **Actual slices:** TODO *(filled at done)*

## Goal
One paragraph: what user-visible thing changes when this ships.

## Consistency Invariant Check
*Run before workflow 05. All must be ✅.*

- [ ] Every behavior in the public contract has a matching requirement id with acceptance criteria.
- [ ] Every architectural choice is in `ARCHITECTURE.md` or has an ADR.
- [ ] Every linked requirement links a pillar in `PRODUCT.md`.
- [ ] Every `Q-*` listed above is `decided`.

## Design Notes
- Layers touched (per `ARCHITECTURE.md`): TODO.
- Approach: TODO.
- Risks / unknowns: TODO.

## Public Contract
*Concrete, no TBDs.*

- **CLI / UI:** exact flags, exit codes, output schema, key bindings.
- **Function signatures / HTTP routes:** signatures with types, methods, request/response schemas, error codes.
- **DB / event schema deltas:** DDL / migration name / payload schema.

## Test List
*One bullet per acceptance criterion (or matrix cell). State the test form.*

- [ ] R-AAA AC1 — `G/W/T`: given …, when …, then …
- [ ] R-AAA AC2 — `INVARIANT`: assert that … holds across {…}
- [ ] R-BBB MATRIX — table-driven, N rows
- [ ] edge: TODO (timeouts, empty input, concurrency, idempotency, …)

## Implementation Checklist
*Ordered, small commits. One item → one commit.*

- [ ] write failing tests (workflow 05)
- [ ] domain types
- [ ] adapter wiring
- [ ] service logic
- [ ] CLI / UI entry
- [ ] docs (`--help`, README snippet, `CHANGELOG` draft)
- [ ] refactor & prune (workflow 07)
- [ ] `red-team-self` pass before declaring done
- [ ] traceability review (workflow 09)

## Out of Scope (deferred)
*Explicit list. The single best defense against AI scope creep.*

- TODO — moved to F-NNN / `docs/backlog.md`.

## Lessons / Surprises (filled during implementation)
- TODO.

## Red-Team Pass *(filled by `red-team-self` skill before declaring done)*
- FM1: TODO — experiment / result.
- FM2: TODO.
- FM3: TODO.

## Reality Check (final)
*Verbatim transcript: command, stdout/stderr, observed state, fingerprint (`date -Is` / `git rev-parse HEAD` / pid / fixture id).*

```
TODO
```

## Abandonment *(filled only if `Status: abandoned`)*
- **Reason:** one paragraph — what we learned that made the feature wrong.
- **What we keep:** any `R-*` that survive into a different feature.
- **What we retire:** ids that no longer apply (mark `RETIRED` in `REQUIREMENTS.md`).
- **Article:** abandonment is high-signal — file via `0b-write-article`.

## Changelog Entry (draft)
*One-line user-facing summary, lands in `CHANGELOG.md` on done.*

- TODO
