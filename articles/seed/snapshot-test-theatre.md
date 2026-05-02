---
title: Snapshot-test theatre
date: 2025-01-15
category: failure-mode
tags: [tests, snapshots, verification]
status: seed
---

# Snapshot-test theatre

A snapshot test asserts that the output of a function matches a saved blob. When the output changes, the test fails; the developer regenerates the snapshot; the test passes. The test now passes against whatever the code currently produces — including the bug introduced by the change that just regenerated the snapshot.

Snapshot tests have legitimate uses (rendered HTML diffs, generated config). They become theatre when used as a substitute for behavioral assertions: "the test exists, therefore the code is verified." The test is theatre because the assertion is "the code outputs what the code outputs".

## The mechanism

LLMs love snapshot tests because they're cheap to write. Calling `expect(result).toMatchSnapshot()` requires no understanding of *what* `result` should be. The first run creates a baseline; the test passes; the developer moves on. Six commits later, the snapshot is regenerated to fix a "broken" test; the regression that broke it ships.

This is reinforced by tooling that makes regeneration trivial (`-u` flag, "press u to update"). The path of least resistance is to update the snapshot, not to inspect what changed and decide whether the change was intended.

## Symptoms

- A test file with N snapshot assertions and zero `expect(x).toBe(y)` assertions.
- Snapshot diffs in PRs that nobody reviews because they're hundreds of lines of generated content.
- A failing test "fixed" by re-running with `-u`.
- Snapshots checked into the repo that are larger than the code they test.
- `__snapshots__/` directories that haven't had a manual edit in a year.

## Counter-measures

- **Behavioral assertions for behavior.** The first test for any function is `assert(f(input) === expectedValue)`, not `assert(f(input) matches snapshot)`. Snapshots are supplemental, never primary.
- **Snapshots for genuinely shape-checked output.** Rendered HTML, generated SQL, config-file output. The thing snapshotted should be inspectable by a human reviewer in the diff.
- **Audit ratio.** `assertion erosion` check in `tools/audit.sh` flags commits where assertion count drops; pair with a check that flags when snapshot:assertion ratio in a test file exceeds (e.g.) 4:1.
- **Regenerate ≠ approve.** A snapshot regeneration is a code review event. The reviewer reads the snapshot diff. Tooling that auto-approves snapshot regenerations is the failure mode.
- **`mutation-spot-check`** catches snapshot-only test files because the mutations don't fail the snapshot — the snapshot adapts.

## When snapshots are correct

Snapshots are correct when:

1. The output is large and structured (DOM, AST, generated SQL, JSON).
2. Reviewing a diff of the output is cheaper than enumerating expected values.
3. The shape is the contract — changing the shape should be a deliberate decision visible in PR review.
4. There exist independent behavioral tests that would fail if the snapshot were wrong about *meaning*.

If any of those four are missing, write `assertEqual` and delete the snapshot.

## Related

- `vibe-coding/.agent/skills/mutation-spot-check/SKILL.md` (catches non-discriminating tests)
- `vibe-coding/CLAUDE.md` §5 (Reality Check applies to tests too)
- `vibe-coding/.agent/workflows/05-test-first.md`
