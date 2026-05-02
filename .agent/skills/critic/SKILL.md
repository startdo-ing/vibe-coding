---
name: critic
description: Spawn a fresh-context reviewer that re-runs the Consistency Invariant + acceptance-criteria mapping against the slice's diff and tests, without seeing the implementing chat history. Catches the blind spots `red-team-self` can't, because the same context that wrote the bug can't reliably review it.
---

The agent that wrote the code is the worst reviewer of it. Self-critique inside the same context inherits the same wrong assumptions, the same anchor points, and the same "this looks fine" bias. `critic` is a controlled fresh-context pass: load only the artifacts that should justify the diff (`F-NNN.md`, the diff itself, the test files, linked ADRs) and verify the chain end-to-end as if encountering the slice for the first time.

> Different from `red-team-self`: red-team generates failure modes from the same context. `critic` re-derives the *expected* behavior from the spec alone and compares against the diff. Run **both** for `Security Impact ≥ Boundary` or any user-visible slice.

## When to invoke

- Before declaring an `06-implement-slice` complete on `Security Impact ≥ Boundary` or any user-visible feature.
- Before merging any slice >200 net LOC or touching >10 files.
- Before closing `09-review-traceability` on a Critical-impact feature.
- When a feature touches code the implementing agent did not load with `zoom-out` first.
- User says "second pair of eyes", "review this", "did I miss something".
## Inputs

Load **only** these. Do not load chat history from the implementing session.

- `docs/features/F-NNN-*.md` — the spec and acceptance criteria.
- `git diff <slice-start>..HEAD` — the change under review.
- The test files referenced in the F-NNN test list (full bodies).
- Linked ADRs and any `R-*` rows referenced in the F-NNN.
- `articles/*.md` whose category matches the slice's domain.
- `ARCHITECTURE.md` layer rules.

Do not load: prior chat turns, prior Reality Check transcripts, the implementing agent's hypothesis notes. Those bias the review toward the same conclusions.

## Procedure

Use a sub-agent or a clean session. If neither is available, hand the user the checklist below and ask them to run it.

1. **Re-derive the expected contract from `F-NNN.md` alone.** Without looking at the diff, write down: signatures, flags, routes, schema, error cases. One bullet each.
2. **Diff against the implementation.** For every item in step 1, locate the line in the diff that satisfies it. Missing → finding. Extra surface in the diff not in the spec → finding (probable scope creep).
3. **Acceptance-criteria → test mapping.** For every acceptance criterion in `F-NNN.md`, locate the test name that asserts it (must contain the requirement id). Missing → finding. Multiple tests for one AC is fine; zero is not.
4. **Assertion check.** For each test located in step 3, read the assertions. Reject tests that:
   - Assert only on absence of exception (no behavioral check).
   - Mock the unit under test instead of its collaborators.
   - Assert against constants imported from the same module under test (tautology).
   - Snapshot-only with no scrutable assertion on the snapshot.
5. **Layer-rule check.** Walk imports added in the diff against `ARCHITECTURE.md` layer rules. Cross-layer import → finding (must be ADR'd or reverted).
6. **Deletion-pass check.** Read `07-refactor-prune` commit (if any). For each net-new export / interface / abstraction in the diff, justify why it has ≥2 consumers or is on a documented seam. Single-use → finding.
7. **Reality-Check fingerprint check.** The transcript pasted in the F-NNN must contain a fingerprint (`date -Is` / `git rev-parse HEAD` / pid / fixture id) per `AGENT.md` § Behavioral rules D. Missing or fabricated-looking → finding.
8. **Output the report** in this shape:
   ```
   ## Critic Report — F-NNN — <ISO timestamp>
   ### Spec → diff
   - <ok | finding>: <line>
   ### Acceptance → tests
   - <R-NNN>: <test name | MISSING>
   ### Assertion quality
   - <test name>: <ok | weak: reason>
   ### Layer rules
   - <ok | finding>
   ### Deletion pass
   - <ok | finding>
   ### Reality Check
   - fingerprint: <value | MISSING>
   ### Audit
   - `tools/audit.sh F-NNN` exit: <0 | N findings: list>
   ### Verdict
   - <approve | block: top-3 findings>
   ```
9. **Block on any finding under "Spec → diff", "Acceptance → tests", "Layer rules", or "Reality Check".** Weak assertions and deletion findings are non-blocking but must be filed as `Q-NNN` or addressed before `09-review-traceability` closes.

## Heuristics

- **Re-derive before diffing.** If you read the diff first, you'll rationalize what you see. Spec → expected → diff is the only ordering that catches scope creep.
- **One critic per slice.** Don't run critic twice on the same slice with the same model — second run inherits the first's framing.
- **Different model if available.** If the implementing model was Claude, run critic on a different model (or at least a different temperature). Diversity catches more.
- **Fresh-context budget.** Critic should fit in <30% of the implementing session's token spend. If it doesn't, the spec is too vague — fix that first.

## Anti-patterns

- Running critic in the same chat as the implementer. Defeats the purpose.
- Loading the implementing agent's "rationale" notes. Those are the bias you're trying to escape.
- Treating critic findings as nitpicks. Spec/test/layer findings block merge by definition.
- Running critic without fresh disk reads of the F-NNN. The on-disk spec is the contract; chat-only specs don't count.

## Done criteria

- Critic Report block written into `F-NNN.md` under `## Critic Pass`.
- Verdict is `approve`, or all blocking findings have a follow-up commit / `Q-NNN` / explicit waiver with rationale.
- If critic ran in a sub-agent, the sub-agent's loaded-paths list is in the report (proves it didn't read chat).
