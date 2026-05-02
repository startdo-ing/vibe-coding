# 07 · Refactor & Prune (Deletion Budget)

The single most important workflow for AI-assisted projects. Counters the "AI is purely additive" failure mode.

## Mental model
LLMs almost never delete unprompted. Each iteration adds; nothing prunes. Without an explicit deletion pass, the codebase trends toward duplication, dead options, and "just-in-case" abstractions that decay into bugs. **The deletion pass is mandatory after every slice.**

The agent's posture inverts here: instead of "what should I add to satisfy the spec," ask **"what can I delete and still satisfy the spec?"**

## Inputs to load
- The diff from workflow `06` (e.g. `git diff <slice-start>..HEAD`).
- `ARCHITECTURE.md` (conventions, layer rules).
- The feature's tests (must remain green).

## Procedure
1. **Deletion budget pass.** Before any addition, scan the slice's new code for:
   - **Duplicates of existing helpers** (grep for similar names / signatures). If one exists, use it; delete the new one.
   - **Dead branches / unused parameters** that crept in.
   - **Single-implementation interfaces** ("IRepository" with one impl) — collapse.
   - **Config flags / options without a caller** — remove until a feature actually demands them.
   - **Comments that restate code** — delete.
   - **Tests covering the same behavior twice** — keep the higher-layer one if both pass; document the choice.
2. **New-dependency pass.** Diff the dep manifest (`package.json`, `pyproject.toml`, etc.) against the slice's start. For every new entry, write a one-paragraph justification (license, size, maintenance, alternative considered). Outcomes: keep + Tech Stack row, keep + ADR, replace, inline, or remove. **Empty justification → dep is removed.**
3. **Layer audit.** Re-verify dependency rules from `ARCHITECTURE.md`. If the slice violated a rule:
   - Fix the violation, OR
   - Write an ADR explicitly accepting the new rule.
   - Never silently violate.
3. **Naming pass.** Bring new symbols in line with conventions from `ARCHITECTURE.md`. **One pass, then stop** — don't rename existing symbols unless the convention itself changed.
4. **Public-API minimality.** If the slice introduced new exports, verify each one is consumed. Drop unused exports.
5. **Re-run the full suite.** Must remain green.
6. **Do not touch pre-existing dead code.** If you spot something significant, leave a note in `docs/backlog.md`. Refactoring beyond the slice is a separate feature.

## Heuristics
- **Diff-size sniff:** if net lines added is ≥ 2× the green test count, the slice is probably bloated. Look hard for cuts.
- **Three-callers rule for abstraction:** premature interfaces vanish; require three concrete call sites before extracting a shared abstraction.
- **One-name rule:** for any concept, exactly one name across the codebase. Two synonyms (`user` and `account`, `delete` and `remove`) → unify or document why both exist.
- **`TODO` budget:** zero new TODO comments allowed in a slice. Either fix it now or file `Q-NNN` / backlog entry.

## Concrete deletion-budget prompt for the agent
> "List every file added or modified in this slice. For each, propose one deletion or simplification before any addition. Then re-run the test suite. Output a diff showing what you removed."

## Anti-patterns to refuse
- Refactoring beyond the slice.
- Speculative abstractions ("this could be a strategy pattern later").
- Renaming public APIs without an ADR or a contract version bump.
- Cleanup that breaks tests "but the new tests are better."

## Done criteria
- Net lines added ≤ what is strictly justified by the test list.
- No new dependency-rule violations.
- All tests still green.
- One-name rule respected for new concepts.
- Every new third-party dep has a written justification (Tech Stack row or ADR); lockfile committed.
- **`tools/audit.sh F-NNN` exits 0** (if the script exists). The deletion pass should leave the spine cleaner than it found it; a non-0 exit means refactor introduced or revealed a finding. Address before moving on.
- Status moved to `done` after `09-review-traceability` passes.
