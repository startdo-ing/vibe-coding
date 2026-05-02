# 06b · Fix Bug

Use this workflow whenever a defect is reported — by the user, by reality-check observation, by CI, or by a teammate. **Always.** Even if the bug looks tiny.

## Mental model

The single failure mode this workflow exists to prevent is the **fix-fail-fix-fail loop**: agent guesses, user retests, still broken; agent guesses again, still broken; rinse, repeat. Each iteration corrodes trust and burns context.

The loop happens because the agent **jumped to a solution before locking down a hypothesis**. It treated the symptom as the bug. The cure is to **force diagnosis before fix**, and to **force a written retro on the second failed attempt** so the agent stops re-trying variations of the same wrong hypothesis.

> Bug fixes have two halves. The first half — *understanding* — is the slow, intellectual one. The second half — *changing the code* — is usually trivial. AI agents skip the first half by default; this workflow re-imposes it.

## Inputs to load

- The defect report — copied verbatim, including the exact reproduction, error message, observed vs expected.
- `F-NNN.md` for the feature implicated.
- The relevant requirement(s) — re-read the acceptance criteria as written.
- `articles/*` titles — load any article whose topic might touch this bug.
- Recent git log on the implicated files.

## Procedure

### Stage 1 — Reproduce (no fix yet)

1. **State the reproduction in one paragraph.** Exact command, exact input, exact observed output, exact expected output. If any of these are missing, **ask the user**; do not guess.
2. **Reproduce locally.** Run the failing path yourself. Capture the failure verbatim.
3. **Write a failing test** that captures the bug at the highest pyramid layer that can express it (often integration / e2e). Name it with the requirement id and the word `regression`:
   ```
   R-014 regression: empty input crashes parser instead of returning EmptyResult
   ```
4. **If you cannot reproduce** in a test, *stop and report*. A bug you cannot reproduce is a bug you cannot fix; either gather more info from the user, or improve the harness until it can express the failure. Do not skip ahead.

### Stage 2 — Diagnose (still no fix)

5. **State the hypothesis explicitly** in one sentence: *"The bug occurs because X causes Y when Z."* If you have multiple hypotheses, list them with rough probability.
6. **Locate the root cause**, not the symptom. The standard test: keep asking "but why does *that* happen?" until you reach a line of code or a missing piece of logic that a small change fixes. Stop only when one more "why" hits a deliberate design choice (or an ADR).
7. **Write the diagnosis down** in `F-NNN.md` (or the bug-fix feature file — see Stage 5) under a `Diagnosis` heading. Two paragraphs:
   - **Mechanism:** what the code currently does, step by step, ending in the wrong outcome.
   - **Why it slipped past tests:** which test class would have caught this; why none did. This is what tells you to raise the test bar.
8. **Predict the effect of the fix** before writing it: *"After this change, test T1 will go from red to green. Tests T2..Tn must remain green."* If you cannot predict, your hypothesis is incomplete; loop back to step 5.

### Stage 3 — Fix (smallest change)

9. **Apply the smallest patch consistent with the diagnosis.** No incidental refactors. No adjacent "while we're here" cleanups.
10. **Run the regression test** (from step 3) and the **full suite**. Capture output verbatim.
11. **Run the Reality Check** from `06-implement-slice` — actually use the feature through its real entry point, not just the unit suite. Paste the transcript.
12. **Compare to your prediction** from step 8. Match? Proceed. Mismatch? **Stop**, the diagnosis was wrong; go to Stage 4 *now* — do not patch the patch.

### Stage 4 — On a second failed attempt: mandatory retro

If the user says "still broken" — or your verification says so — **do not jump to attempt #3**.

13. Open a `## Retro` block in the bug-fix feature file. Answer all four:
    - **What did I assume that turned out to be false?** (the wrong-hypothesis line)
    - **What new evidence should change the hypothesis?** (the fact the previous attempt revealed)
    - **What is the new hypothesis?** (one sentence; if you can't write one, you don't have one — gather more evidence)
    - **What test or experiment would falsify this new hypothesis cheaply?**
14. Run the falsification experiment **before writing fix code**. The point of the retro is to break out of variation-on-the-same-wrong-guess. If you can't falsify cheaply, ask the user for more info; do not guess.
15. Only after the retro is written, return to Stage 3 step 9.

The retro is **non-skippable**. Three failed attempts without a retro is a process bug, not a code bug.

### Stage 4b — On a third failed attempt: escalate, do not iterate

Three failed fix attempts on a single bug — even with retros — means the loop itself is broken. Do not try a fourth patch silently.

15a. **Stop coding.** No more patches in this session.
15b. **Pick exactly one of the four escalation paths** and state which:
   - **Pair / human review.** Ask the user (or a different agent surface / a `critic` sub-agent) to read the diagnosis and the two retros. Their job: spot the wrong premise everyone else missed.
   - **Widen the harness.** The bug may be non-deterministic — timing / ordering / concurrency. Stop hunting a determinism that isn't there; build a stress harness that triggers it reliably (loop the repro, vary scheduling, exhaust resources) before patching.
   - **Open a `Q-NNN`.** File the bug as a decision-pending question with the two retros attached. Backlog the fix; ship a kill switch / rollback / scoped feature flag instead. The `Q-NNN` blocks the feature from `09-review-traceability`.
   - **Revert.** Roll back the last green commit on the implicated subsystem. The bug was introduced by a recent change you have not localized; revert is faster than a fourth guess.
15c. **Record the choice in `F-NNN.md`** under `## Escalation` with one sentence of rationale.
15d. **No fourth patch lands without one of the four paths having executed.** "I'll just try one more thing" is the exact failure mode this stage exists to prevent.

### Stage 5 — File it as a small feature (for traceability)

16. If the bug is non-trivial (took a retro, changed a contract, or revealed a missing requirement), open a small `docs/features/F-NNN-fix-<slug>.md` with:
    - Linked requirement(s) — including any newly-filed `R-*` if the bug exposed a missing one.
    - The diagnosis and retro you wrote above.
    - The regression test reference.
17. Trivial bug? A commit message and the regression test are enough.
18. **Always**: commit message starts with `fix(F-NNN):` so traceability audit (workflow 09) can find it.

### Stage 6 — Capture the lesson

19. **Decide whether this bug warrants an article** using the triggers in `0b-write-article` (any **one** is enough):
    - Took **≥1 retro** to fix (i.e. ≥2 attempts).
    - Revealed a **misunderstanding of a tool, library, framework, or browser/runtime behavior**.
    - Revealed a **gap in the test pyramid** (a test class that would have caught it but doesn't exist).
    - Revealed an **architectural rule** that should be added or tightened.
    - Pattern likely to **recur** across the project or other projects.
20. If yes → invoke `0b-write-article`. **Do not skip this step;** the article is how the agent (and you) avoid repeating the same mistake next month.

### Stage 7 — Permanently raise the bar

21. **Add the test class that would have caught this** to the project — not just this one regression test, but the *category*:
    - Bug only caught at runtime? → add an integration or smoke test for the boundary.
    - Bug from a wrong assumption about a library? → add a contract test that documents the assumption.
    - Bug from a missing requirement? → file the new `R-*` and link it.
22. Update `ARCHITECTURE.md` test-pyramid section if the new bar is general.

## Heuristics

- **Reproduce before reading code.** It's tempting to start grepping; resist. The reproduction *is* the spec for the fix.
- **Verbatim, not paraphrased.** Error messages, stack traces, command outputs — copy them. Paraphrasing loses the bug.
- **The fix is usually 1–10 lines.** If it's more, you may be solving a different problem. Re-read the diagnosis.
- **A bug that "fixed itself" wasn't fixed.** Hunt the cause; flaky disappearance is worse than a reliable failure.
- **Time-box guesses.** If you're 20 minutes into "trying things," stop and write a hypothesis. No hypothesis means no fix.

## Anti-patterns to refuse

- Jumping to a fix without a stated hypothesis.
- Calling a bug fixed without an automated regression test.
- Calling a bug fixed without a Reality Check transcript.
- Trying attempt #3 without a written retro after attempts #1 and #2 failed.
- Disabling or weakening the failing test instead of fixing the cause.
- Wrapping the symptom in a try/catch that swallows it.
- Adjacent refactors during a fix.
- Marking done while the user's reproduction still fails.

## Done criteria

- A regression test exists, passes, and contains the requirement id.
- Reality Check transcript attached, **with fingerprint** (per `06` Reality Check protocol).
- The full suite is green.
- If retros happened, all are written.
- Article filed if any trigger fired.
- Test bar raised (Stage 7) if the bug class was previously uncatchable.
- If the root cause was a security defect, mitigations landed as new `R-*` / ADR (not just a one-off patch).
- **`tools/audit.sh F-NNN` exits 0** (if the script exists). Address findings or attach a written waiver in the bug-fix feature file before marking fixed.
- Commit(s) tagged `fix(F-NNN):`.
