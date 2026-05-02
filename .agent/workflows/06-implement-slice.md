# 06 · Implement Slice

Make the failing tests pass — **end-to-end, vertically** — with minimum code, and **prove it works in reality, not just in CI.**

## Mental model

The tests are the contract; the implementation is whatever makes them pass without violating `ARCHITECTURE.md`. Two failure modes dominate AI-assisted implementation and this workflow exists to defeat them:

- **"Green tests, real bug."** Unit tests pass but the user-visible behavior is broken because the test mocked the wrong thing, the test never exercised the actual integration, or the test was written against the spec instead of the run-time reality.
- **"Solution-without-verification."** Agent writes code, declares done, hasn't actually run it.

The cure is the **Reality Check**: before claiming any item complete, the agent must run the code in a state as close to production as is reasonably cheap, observe the result, and write down what it observed. Not "should work." Observed.

You implement **one feature, one vertical slice**. One behavior end-to-end, then the next.

## Inputs to load

- Failing test suite + test output.
- `F-NNN.md` (impl checklist, contract, out-of-scope).
- `ARCHITECTURE.md` (dependency rules, conventions).
- `docs/adr/*` referenced by the feature.
- `articles/*` — read titles; load any article whose topic touches this slice. Past lessons are *the* highest-value context for new code.

## Procedure

1. **Walk the impl checklist top-to-bottom.** One item = one commit. Resist batching.
2. For each item, run this micro-loop:
   - **a. Plan.** State in one sentence what you will change and why this should make the relevant test go green.
   - **b. Write the smallest patch** at the layer the test demands. Do not write code at layers no test exercises.
   - **c. Run the test suite.** Capture pass/fail output literally. **Quote the relevant lines** in your reasoning, do not paraphrase.
   - **d. Reality Check** (see protocol below). Required for any item with user-visible effect.
   - **e. Commit** with `F-NNN: <imperative summary>`. Reference the requirement id in the body if useful.
3. **Respect dependency rules** from `ARCHITECTURE.md`. If you find yourself wanting to violate them, **stop**:
   - Either the rule is wrong → update `ARCHITECTURE.md` and write an ADR.
   - Or the design is wrong → fix the design.
   - Never violate silently.
4. **A test outside `F-NNN`'s test list starts failing → stop and diagnose.** Two cases:
   - The slice broke an existing contract → fix the slice.
   - The existing test was wrong → file `Q-NNN`, decide it (often via ADR), then change the test deliberately. **Never silently rewrite a test to match new behavior.**
5. **Touch only what `F-NNN` requires.** "Improvements" to adjacent code are out of scope. Note significant smells in `docs/backlog.md`.
6. **Update `F-NNN.md`** as you go: tick checklist items; add observations to a `Lessons / Surprises` section. Surprises are the seeds of articles.

## The Reality Check protocol (mandatory)

Unit tests are a *necessary* but *not sufficient* signal. Every checklist item with user-visible effect must pass at least one of these, in order of preference:

1. **End-to-end test** invoked through the actual entry point (CLI command, HTTP request, UI action). The test must not mock the boundary it is supposed to exercise.
2. **Smoke run** in dev mode, with the agent recording the exact command, the actual stdout/stderr, and the resulting state (file contents, db row, response body). Format:

   ```
   $ <command>
   <observed output, copied verbatim — not summarized>
   → state after: <inspected db row / file diff / http body>
   → expected:    <what the spec said should happen>
   → match:       yes | no — <one sentence>
   → fingerprint: <git sha at HEAD> | <date -Is> | <pid> | <fixture-id>
   ```

   *Optional machine-parseable form (preferred when `tools/audit.sh` is wired into CI):*

   ```yaml
   reality_check:
     command: "<command>"
     stdout: |
       <verbatim>
     state_after: "<inspected state>"
     expected: "<spec quote>"
     match: yes | no
     fingerprint: "<sha | date | pid | fixture-id>"
   ```

3. **For UI work**, a screenshot or DOM snapshot from a real run, plus the keyboard/mouse path that produced it.

**Fingerprint is mandatory.** Every transcript must include at least one non-fabricable token from the list above (a fresh `date -Is`, the current `git rev-parse HEAD`, a process id, or an id printed by a test fixture). Transcripts without a fingerprint are rejected on review.

**If the feature has a Perf Budget**, the Reality Check must include a measurement against it (timing harness output, query count, allocator stat — verbatim). Out-of-budget = item is not done; either fix the perf or update the budget with an ADR.

If none of these can be produced cheaply, **add an integration test that would have caught the bug** before declaring the item done. The integration test is the new bar; raise it permanently.

**The hard rule:** the agent must not write "✅ done" or "this should work" without one of (1)/(2)/(3) attached. Words like *should*, *appears to*, *I believe* are banned in completion claims.

## When a "green" slice has a real bug

Switch immediately to **`06b-fix-bug`**. Do not patch in place from the agent's first guess; the bug-fix workflow has the discipline to break the fix-fail-fix-fail loop.

## Heuristics

- **YAGNI.** No flags, parameters, or abstractions a test isn't demanding.
- **Inline first, extract on the third use.**
- **Use existing patterns.** Before writing a new helper, grep for one that does 80% of the job.
- **When stuck for more than ~15 minutes**, pause. Re-read the relevant requirement and ADRs. The blocker is usually requirement ambiguity, not technical difficulty — file a `Q-NNN`.
- **Quote, don't paraphrase test output.** Paraphrase loses the bug.

## Anti-patterns to refuse

- Adding features not listed in `F-NNN.md`.
- Generic helpers / utilities used once.
- "Improvements" to adjacent code.
- Disabling, skipping, `expect.fail`-ing, or weakening a test to make CI pass.
- Multi-purpose commits (`F-014: refactor + new feature + cleanup`).
- Claiming done without a Reality Check artifact.
- Words *should / appears to / I believe* in a completion claim.
- Moving on to the next checklist item while one is observably failing in reality.

## Done criteria

- All `F-NNN` tests green.
- All previously-green tests still green.
- All impl checklist items ticked **and each has an attached Reality Check artifact** (e2e test, smoke transcript, or screenshot) with a fingerprint.
- Perf Budget (if set) measured and within bound — transcript on file.
- New deps (if any) recorded in Tech Stack / ADR; lockfile committed.
- `red-team-self` skill executed before declaring done; results appended to `F-NNN.md`.
- **`tools/audit.sh F-NNN` exits 0** (if the script exists in this repo). If non-0, address findings or attach an explicit waiver in `F-NNN.md` before marking the slice done. If the script is absent, fall back to the manual `09-review-traceability` checklist and say so in one line.
- Working tree clean.
- `F-NNN.md` `Lessons / Surprises` section updated; any surprise large enough to teach a future engineer is queued for `0b-write-article`.
- Status moved to `refactoring`; proceed to `07-refactor-prune`.
