---
name: compact
description: Compress a long-running session down to its load-bearing artifacts (last green Reality Check, open work, current hypothesis) and discard everything before it. Prevents context-window drift and stops the agent from re-deriving stale conclusions. Invoke when context >60% full, after ~2 hours of session time, before any `06b` retro, or on any "I'm losing track" feeling.
---

Long sessions decay. The agent starts citing earlier turns that have been superseded, re-derives conclusions that already shipped, and burns budget re-reading files that haven't changed. `compact` is a controlled context reset that keeps only what is load-bearing for the **next** action.

> Different from `resume`: `resume` rebuilds state at session **start** from disk artifacts. `compact` does it **mid-session** when the conversation itself has grown too long.

## When to invoke

- Context window >60% full (or your surface's equivalent warning).
- Session has been running ~2 hours / ~50 turns.
- About to start a `06b-fix-bug` retro — the retro must reason from current evidence, not stale guesses.
- About to switch features (`F-NNN` → `F-MMM`).
- User says "compact", "you're getting confused", "summarize and continue", "context is full".
- You catch yourself citing a turn whose conclusion has been overturned.

## Inputs

- The current chat history.
- The last Reality Check transcript that passed (the watermark).
- The current `F-NNN.md` on disk.
- Any open `Q-NNN` referenced in the last 10 turns.

## Procedure

1. **Identify the watermark.** The most recent passed Reality Check transcript (with fingerprint) is the last verified state. Everything before it is collapsible.
2. **Render a compact summary** in this exact shape — terse, no prose:

   ```
   ## Compact Summary — <ISO timestamp>
   - Active feature: F-NNN — <slug> — status: <implementing | refactoring | …>
   - Last verified state: <Reality Check fingerprint, one line>
   - Checklist progress: N/M items green (last green: "<item title>")
   - Current hypothesis (if mid-fix): <one sentence>
   - Open Q-NNN in scope: Q-014 (decided → ADR-0007), Q-021 (open)
   - Decisions made this session not yet on disk: <list, with target file>
   - Articles queued (0b triggers fired): <list>
   - Next concrete action: <one sentence>
   ```

3. **Flush stale decisions to disk before discarding.** Anything in "Decisions made this session not yet on disk" must land in `F-NNN.md`, an ADR, or `docs/open-questions.md` *before* the compact step closes. `compact` is the moment in-flight reasoning gets persisted.
3a. **Write a checkpoint file to disk.** Save the compact summary (verbatim) to `docs/features/F-NNN.checkpoint.md`, overwriting any prior checkpoint. This file is the deterministic source `resume` reads on the next session — chat history is not. The checkpoint must include the watermark fingerprint, the next concrete action, and the loaded-paths list. Commit it with a `chore:` prefix in the same turn.
4. **Verify the watermark on disk.** Run the Reality Check command from the watermark transcript again, capture a **fresh** fingerprint, paste verbatim. If it doesn't reproduce, the watermark is gone — switch to `06b-fix-bug` immediately, do not compact on a broken state.
4a. **Confirm spine cleanliness at watermark.** Run `tools/audit.sh F-NNN` (if present). If non-0, the watermark is on a dirty spine — surface findings, do not compact until they're addressed or explicitly waived in `F-NNN.md`. Compacting on a dirty spine throws away the very evidence you'd need to fix it.
5. **Declare the compaction.** One line: *"Compacting. The summary above is the new ground truth; earlier turns are advisory only."* The user can override and re-introduce earlier context if needed.
6. **Resume** the previously-running workflow at "Next concrete action".

## Heuristics

- **Disk over memory.** If a fact lives only in chat, it doesn't survive. Compact = forced flush.
- **Don't compress test failures.** Verbatim test output and stack traces are evidence; lossy summaries lose the bug. Keep them or move them into `F-NNN.md` Lessons.
- **Don't compact mid-debug.** If you're three attempts deep in `06b` without a green Reality Check, the watermark is suspect. Stop and write the retro first.
- **Compact is itself a turn.** Don't run it silently and pretend nothing changed.

## Anti-patterns

- Summarizing without flushing decisions to disk → next session re-litigates them.
- Compacting on a red Reality Check (no watermark = you're discarding evidence).
- Treating compact as a free reset of constraints. Pillars, ADRs, and out-of-scope items survive compaction.
- Doing compact in the middle of a `06b` retro. Finish the retro, *then* compact.

## Done criteria

- Compact summary block emitted in the exact shape above.
- All listed in-flight decisions are on disk (file path cited).
- `docs/features/F-NNN.checkpoint.md` written and committed (`chore:` prefix).
- Watermark Reality Check re-run with a fresh fingerprint, transcript pasted.
- One-line declaration that earlier turns are advisory.
- Workflow resumes at the named next action.
