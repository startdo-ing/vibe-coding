---
title: Mock the thing under test
date: 2025-01-15
category: failure-mode
tags: [tests, mocks, verification]
status: seed
---

# Mock the thing under test

The test imports `parseConfig`. The test mocks `parseConfig` to return `{ valid: true }`. The test asserts that the function-that-uses-`parseConfig` succeeds when `parseConfig` returns `{ valid: true }`. The test passes. The test verifies nothing about `parseConfig`.

Tautology. The function under test is the function being faked. Every test in the suite that follows this pattern produces a green build that proves nothing. The bug in `parseConfig` lives forever because no test exercises its real behavior.

## The mechanism

LLM-written tests have a strong tendency toward over-mocking because mocks remove the need to understand dependencies. If a function depends on a database, the model mocks the database. If it depends on a clock, the model mocks the clock. If it depends on a sub-function in the same module, the model mocks the sub-function. Eventually the mock graph reaches into the function being tested itself — a critical line is crossed.

This is reinforced by mocking libraries that make the mistake easy: `jest.mock('./utils')` mocks the entire module the function-under-test lives in, and `jest.requireActual` is the harder path.

## Symptoms

- Mocks for symbols defined in the same file as the code being tested.
- 100% line coverage but bugs ship anyway.
- Tests that pass even after deleting the body of the function under test (replacing with `throw new Error('removed')`).
- Tests that import nothing from the production module (only the mock factory).
- Mock graphs ≥ 5 levels deep.

## Counter-measures

- **Mutation spot-check.** `mutation-spot-check` skill: replace the function body with a no-op or wrong return; if the test still passes, the test mocks the thing under test. This is the canonical detection.
- **Mock at the boundary, never inside.** Mock the *seam* between the unit and the world (HTTP, DB, clock, file system). Do not mock peer functions in the same module.
- **Coverage is a smell, not a signal.** 100% line coverage with mocked-out internals is worse than 60% real coverage.
- **`critic` skill in fresh context** spots tautological tests because the reviewer-pass reads the test as a stranger and asks "what would fail if I broke X?"
- **Forbid `jest.mock(<own-module>)`** as a lint rule.

## The right mocking topology

```
[ test ] ─→ [ unit-under-test ] ─→ [ peer fn (real) ] ─→ [ DB driver (MOCKED) ]
                                  ─→ [ peer fn (real) ] ─→ [ HTTP client (MOCKED) ]
                                  ─→ [ peer fn (real) ] ─→ [ clock (MOCKED) ]
```

The unit and its same-module peers are real. The boundary (DB, HTTP, clock, file system, randomness) is mocked. The test is meaningful because every line of production code in the dependency cone executes against real (or fake-but-equivalent) substrates.

## Related

- `vibe-coding/.agent/skills/mutation-spot-check/SKILL.md`
- `vibe-coding/.agent/skills/critic/SKILL.md`
- `vibe-coding/articles/seed/snapshot-test-theatre.md` (sibling failure mode)
