---
name: red-team-self
description: Before claiming an implementation done, force the agent to generate 3 plausible failure modes ("if this is broken, here's how"), then either prove each false with a test or file it as `Q-NNN`. Cheap calibration step that catches what `05-test-first` missed.
---

LLMs are over-confident. The Reality Check transcript proves *the happy path ran*; it does not prove the unhappy paths fail correctly. This skill forces a structured pre-mortem on the agent's own work.

> Not a substitute for review. A complement that catches the most common failure: tests pass, behavior ships, edge case crashes in week 2.

## When to invoke

- About to mark any `06-implement-slice` checklist item complete with user-visible effect.
- About to mark a `06b-fix-bug` patch verified.
- About to close a feature in `09-review-traceability`.
- User says "red team this", "what could go wrong", "be your own QA".
- Any time confidence feels *too* high after a green test run.

## Inputs

- The diff under review (`git diff <slice-start>..HEAD`).
- The `F-NNN-*.md` Public Contract and Test List.
- The Reality Check transcripts already produced.
- Recent `articles/*.md` whose category includes `bug-pattern` or matches the slice's domain.

## Procedure

1. **Generate three plausible failure modes.** Hard rule: exactly three for `Security Impact: None | Local`, **`max(3, threat-count)`** for `Boundary | Critical` (so a feature with 5 STRIDE threats gets at least 5 failure modes). Each is one sentence answering: *"If a user reports this is broken in 2 weeks, the most likely root cause is …"* Bias toward:
   - **Boundary inputs** — empty, max, exactly-at-limit, off-by-one, unicode, negative, zero, NaN, DST, leap second, timezone with offset 13:45.
   - **State transitions** — interrupted, retried, concurrent, idempotency, ordering.
   - **Trust boundary** — auth bypass, injection, SSRF, deserialization.
   - **Failure modes** — partial write, network timeout, disk full, OOM, dependency 5xx.
   - **Forgotten environments** — first-run, fresh DB, no cache, slow network, IPv6-only, restricted FS.
2. **For each failure mode, decide cheaply:**
   - **Falsify with a quick experiment** (1–5 minutes). Run a CLI invocation, send a curl, edit a fixture, force a thrown error. Capture transcript verbatim.
   - **Or, if the experiment is non-trivial, file `Q-NNN`** in `docs/open-questions.md` *and* add a regression test placeholder in the test file with `R-NNN_TODO_red_team_<slug>`. Don't quietly skip.
3. **Update the slice based on what you found:**
   - Failure mode reproduces → it's a bug. Switch to `06b-fix-bug` immediately.
   - Failure mode does not reproduce *and* there's no existing test guarding it → write one now (raise the bar permanently).
   - Failure mode does not apply (deliberate scope decision) → note it in `F-NNN.md` Out-of-Scope with one-sentence rationale.
4. **Append to `F-NNN.md` under `## Red-Team Pass`:**
   ```
   - FM1: <one sentence>
     experiment: <command / scenario>
     result: pass | fail | filed-as-Q-NNN
   - FM2: …
   - FM3: …
   ```
5. **Done criteria for this skill** must be met before declaring the parent step done.

## Heuristics

- **Three is the floor, not the ceiling.** For high-impact features, scale to threat count. Two is too easy to game; over-engineering past the threat count adds noise.
- **Pick failure modes the existing tests would not catch.** A failure mode covered by a current passing test is a freebie that proves nothing.
- **Time-box experiments.** If an experiment takes >5 minutes to set up, it's a `Q-NNN` plus a regression test placeholder — not a blocker for this slice.
- **Borrow from articles.** A `bug-pattern` article from past projects is a ready-made failure-mode generator. Re-use.

## Anti-patterns

- Generating failure modes already covered by existing tests (theatre).
- "Could not reproduce" without showing the experiment.
- Skipping when tired / late in slice. The whole point is the moment you're tired is the moment over-confidence ships.
- Treating Red-Team output as documentation. The output drives action: bug, new test, or scoped-out.
- Filing all three failure modes as `Q-NNN` without trying any. At least one must be falsified or reproduced live.

## Done criteria

- At least three failure modes generated (more if `Security Impact: Boundary | Critical` per the threat count).
- Each has an outcome: falsified-with-evidence, reproduced (→ bug), filed-as-Q-NNN, or scoped-out-with-rationale.
- `## Red-Team Pass` block appended to `F-NNN.md`.
- Any reproduced failure has switched the workflow to `06b-fix-bug`.
- Any falsified failure that lacked a guard now has one.
