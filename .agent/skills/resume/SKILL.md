---
name: resume
description: Restore mid-feature working state at the start of a session in ≤10 bullets. Reads the active `F-NNN.md` checklist, latest commit, latest test output, and any `Q-NNN` opened mid-flight, then names the exact next workflow step. Invoke at session start when continuing prior work.
---

The agent has no memory across sessions. The spine has *what* but not *where we were when we stopped*. This skill rebuilds working state cheaply so the next turn doesn't waste tokens re-deriving it.

## When to invoke

- Session starts and the user says "continue", "resume", "where were we", "next step on F-NNN".
- A long pause in the middle of `04` / `05` / `06` / `06b`.
- After switching agents (different tool / model) on the same feature.
- After context reset / compaction.

## Inputs

- The active `docs/features/F-NNN-*.md` (status field is your anchor).
- `git log --oneline -n 10` and `git status`.
- The most recent test output (re-run if not in context — fast).
- `docs/open-questions.md` filtered to `Q-*` referenced by the active feature.
- `articles/INDEX.md` — note any article whose category touches the feature; load the body only if relevant.

## Procedure

1. **Read the feature status.** It is one of: `drafting`, `tests-failing`, `implementing`, `refactoring`, `done`. The status determines the workflow.
2. **Run a quick state probe** (parallel where possible):
   - Latest commit: SHA + message + did its message carry the right `F-NNN` prefix?
   - Working tree: clean? staged changes? untracked files?
   - Test suite last result: green / red / unknown. If unknown, run it and capture verbatim.
   - Checklist progress: count of `[x]` vs `[ ]` items in `F-NNN.md`.
   - Pending `Q-NNN`s the feature depends on: any newly `decided`? any still `open` blocking the next step?
3. **Render the resume report** in ≤10 bullets (the only output of this skill):
   ```
   F-NNN <slug> — status: <status>
   - last commit: <sha> "<msg>" (F-tag: ok | missing)
   - working tree: <clean | N modified, M untracked>
   - tests: <green N/N | red P/N — failing: <list>>
   - checklist: <done>/<total> done
   - open Qs blocking: <Q-NNN, …  | none>
   - new Qs surfaced last session: <list | none>
   - articles touched by this feature: <slugs | none>
   - reality-check artifacts on file: <count>
   - retros open (06b): <count>
   - next workflow: <0X-name>  reason: <one phrase>
   ```
4. **Surface invariant breakage.** If any of these are true, say so explicitly — they often happen between sessions:
   - A requirement linked from `F-NNN` got renamed/retired in the meantime.
   - A `Q-NNN` the feature depends on is still `open`.
   - An ADR was written but `ARCHITECTURE.md` wasn't updated.
   - Working tree has changes not in any commit (orphan work).
5. **Recommend the next move** — exactly one workflow or skill, one sentence rationale. Do **not** start executing it inside the resume skill; let the user confirm or override first.
6. **Stop.** This skill is read-only by design. No file edits.

## Heuristics

- **Re-run tests rather than trust an old transcript.** Codebase state may have changed since last session.
- **If working tree is dirty**, the prior session probably stopped mid-step. Recommend either a `wip:` commit or a stash, then resume.
- **If status says `done` but checklist has open items**, status is wrong. Flag it; do not auto-correct.
- **If the feature depends on an open `Q-NNN`**, the next step is *not* coding — it's resolving the question.

## Anti-patterns

- Restating the entire feature spec. The spec is in the file; the report is the delta from spec to reality.
- Editing files during the resume skill.
- Recommending more than one next step.
- Skipping the test re-run because "the file says they were green last week".
- Output longer than 10 bullets. If you need 20, the project state is sick — say so in one bullet rather than dumping detail.

## Done criteria

- ≤10-bullet report rendered.
- Invariant breakages (if any) named.
- Exactly one next-step recommendation.
- No file mutations.
