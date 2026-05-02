# 05 · Test-First

Translate the feature's test list into **failing** tests before any implementation. This is where line-by-line review pays off most — tests are the contract.

## Mental model
Tests are how requirements become **executable**. Reviewing tests is higher leverage than reviewing implementation: a wrong test ships wrong behavior even if the code is "clean"; a correct test catches the wrong code automatically. The agent's job here is to translate each acceptance criterion into the **minimum, highest-layer-that-runs-fast** test that would fail today.

Test form follows the acceptance form (from `02-requirements`):

- **G/W/T acceptance** → integration test or e2e test.
- **Invariant acceptance** → property-based test (Hypothesis / fast-check / proptest / QuickCheck) exercising many states; pin the seed.
- **Allow/deny matrix acceptance** → table-driven test, one row per matrix cell, plus a parent test that asserts every defined cell is covered.
- **State-machine acceptance** → transition-table test: for every (state, event) pair, assert next state and side effects.

Type of mock matters: mock at the **architectural boundary** (per `ARCHITECTURE.md`), not at internal helpers.

## Inputs to load
- `F-NNN.md` (test list, contract).
- The requirements file(s) and `ID-LEGEND.md`.
- `ARCHITECTURE.md` (test pyramid section).
- Existing test suite (to follow conventions).

## Procedure
1. **Select test layer per item.** For each test list bullet, pick the highest pyramid layer that still runs fast. Default rule: integration tests for behaviors crossing layers; contract tests for service APIs; unit tests only for pure domain functions.
2. **Translate acceptance to test name.** The test name **must contain the behavior id**:
   - G/W/T → `R-SCAN-014: given <state>, when <action>, then <outcome>`.
   - Invariant → `R-006: invariant — spouse line is preserved while ≥1 child depends on the pair`.
   - Matrix → one parent test plus one row per cell, all carrying the id, e.g. `SM-G02 [biological+adoptive] → reject (contradictory)`.
3. **Write tests in groups by file.** Co-locate related cells; don't smear a matrix across files.
4. **Stub minimal production code** so imports resolve. No logic. The test must fail with an **assertion failure**, not an import or compile error.
5. **Run the suite.** Confirm every new test is red and reports the requirement id in the failure output (so future grep finds it). For each red test, classify the failure mode and confirm it's the *right* one:
   - **Assertion fired** — the assertion under the correct id failed. ✅ expected.
   - **Import / compile error** — production code missing. ❌ not a real fail; add the stub.
   - **Fixture / setup error** — the test never reached its assertion. ❌ not a real fail; fix the fixture.
   - **Assertion fired on the wrong line** — the test got further than intended. ❌ the test is too lax; tighten.
   - **Test passed unexpectedly** — the requirement is already met, or the test is vacuous. Investigate.
   Only after every new test fails for the first reason is the suite ready for review.
6. **Pause for user review.** Reviewing tests now is non-negotiable; reviewing implementation later is optional. The user must ratify the test set before workflow `06`.
7. Update `F-NNN.md` status → `tests-failing`.

## Heuristics
- **Don't mock what you own.** Mock external processes, network, time, and randomness. Don't mock your own service helpers; that locks tests to current implementation.
- **One assertion per test** as default; multi-assertion only when they describe one indivisible outcome.
- **Snapshot tests only for stable rendered output** (TUI views, formatted reports). Never for logic.
- **Edge cases** named in requirement notes — empty input, max input, concurrency, cancellation, idempotency. Each gets its own test.
- **For matrix-form acceptance**: write the parent test first to assert "every defined cell has been tested," using a table of cells. Prevents silently dropping a row.
- **For invariant-form acceptance**: prefer **property-based testing** (Hypothesis / fast-check / proptest / QuickCheck). One property test exercises hundreds of inputs; one example-based test exercises one. Pin the seed for reproducibility; record any shrunk counter-example as a regression test.
- **Mutation testing is a quarterly audit, not a per-slice gate.** Run a mutation tool (Stryker / mutmut / cargo-mutants / Pitest) on the area you most rely on. A surviving mutant = a test pretending to assert something it doesn't.
- **Determinism is non-negotiable.** Frozen clock fixture, seeded RNG, no live network, fresh DB/temp dir per test, snapshot-update reasons in commit messages, order-independent. See `ARCHITECTURE.md` Test Pyramid → Test determinism. A test that depends on `Date.now()` or an unseeded RNG is rejected on review.

## Anti-patterns to refuse
- Writing the green path only.
- Mocking internal helpers.
- Skipping the user review step.
- Passing tests that should fail (e.g. test asserts current bug as correct behavior).
- Writing implementation alongside tests "just to see it work."
- Wall-clock dependence (`Date.now()` / `time.time()` / `DateTime.UtcNow`) outside a frozen-clock fixture.
- Unseeded RNG. Hidden test interdependence (one test's output feeds the next). Tests that fail under randomized order.
- Marking a test `flaky` and retrying. Flakes are `06b-fix-bug` defects.

## Done criteria
- Every test name contains a behavior id.
- Every linked acceptance criterion has at least one test.
- Suite runs; all new tests red for the right reason.
- User has ratified the test file(s).
- Feature status moved to `implementing`.
