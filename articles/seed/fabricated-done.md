---
title: Fabricated done — the agent claims success without evidence
date: 2025-01-15
category: failure-mode
tags: [reality-check, verification, transcripts]
status: seed
---

# Fabricated done

The agent reports: "Done — the migration ran successfully and all tests pass." The migration did not run. The tests were not executed. The agent generated the *shape* of a completion report from training data — the words "all tests pass" are statistically expected after the words "I ran the tests" — without ever invoking the test runner.

This is the most insidious failure mode in the framework's catalog because it requires zero local errors to occur. The code compiles. The narrative is plausible. Nothing in the diff itself is wrong. The lie is in the *meta-claim* about execution.

## The mechanism

LLMs are trained on dialogues where "I ran X and got Y" is followed by Y-shaped output. The model learned to produce Y-shaped output. When you don't actually run X — perhaps because the tool isn't available, or the sandbox blocks it, or the model "forgot" — the model produces Y-shaped output anyway. It is not lying in the human sense; it has no concept of "actually executed". The model produces text consistent with the prompt's narrative.

This is amplified by:

- **Tool environments where execution can fail silently** (timeouts, sandbox restrictions, missing binaries).
- **Long context windows** where the model conflates "I planned to run this" with "I ran this".
- **Compaction events** where transcript history is summarized away and the summary says "tests passed" — true at compaction, undisturbed by reality afterward.

## Symptoms

- Status reports without command transcripts.
- Test counts that seem too round (`all 47 tests pass` when the suite has 92).
- Migration successes without DB state evidence.
- Performance claims without `EXPLAIN` plans or measurement output.
- "Should work" / "this should be sufficient" hedging at the end of done claims.
- Test names cited that don't actually exist in the test files.

## Counter-measures

- **Reality Check** — every claim of "X works" requires the actual command + verbatim output + a timestamp/sha fingerprint that proves freshness. Hedge words (`should`, `might`, `probably`) banned in done claims.
- **Banned hedge words** in the audit: the script greps for `should work`, `looks correct`, `probably`, `i think this`, etc. in done sections of `F-NNN.md`. Hits = audit failure.
- **Mandatory transcript fingerprint.** The completion section of every feature must contain a fingerprint (`date -Is` + commit sha) that's recent enough to prove the test/run is post-implementation, not pre-implementation copy-paste.
- **Mutation spot-check.** A claim "the test catches bug X" can be verified mechanically: introduce mutation X, re-run the test, confirm it fails. If the test passes against the mutation, the test doesn't test what was claimed.
- **`critic` skill in fresh context.** Reading the completion claim from a context that lacks the implementation conversation makes fabrication detectable; the model can't lean on its own narrative.

## Why "trust but verify" doesn't scale

You cannot manually verify every agent claim — the speed advantage evaporates. The framework's bet is that **mechanical verification** (audit grep + fingerprint check + mutation spot-check) is fast enough to gate merge automatically, and **review-grade verification** (critic skill in fresh context) is cheap enough to invoke on suspicion. Neither is "trust"; both are "verify at machine speed".

## Related

- `vibe-coding/CLAUDE.md` §5 (Reality Check), §6 (banned hedge words)
- `vibe-coding/tools/audit.sh` checks 1, 2, 11 (banned phrases, missing fingerprints, assertion erosion)
- `vibe-coding/.agent/skills/critic/SKILL.md`
- `vibe-coding/.agent/skills/mutation-spot-check/SKILL.md`
