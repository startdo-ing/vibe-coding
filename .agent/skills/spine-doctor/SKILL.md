---
name: spine-doctor
description: Periodic health check of the spine itself. Detects pillars-as-decoration, drift between requirements and tests, dead ADRs, stale articles, missing IDs, abandoned features still occupying tracker space. Run quarterly or after any major refactor.
---

`tools/audit.sh` checks **mechanical** invariants (orphan ids, untagged commits). It cannot detect **semantic rot**: pillars that no `F-NNN` ever cited, requirements that nobody tests, ADRs that govern code that no longer exists, articles older than the libraries they critique. This skill does the semantic pass.

## When to invoke

- Quarterly. Not optional. The spine rots silently.
- After ≥ 5 features shipped since the last run.
- After a major architectural refactor.
- After onboarding a new contributor who asked "why is `X.md` here?" and you couldn't answer.

## Inputs

- The full spine: `PRODUCT.md`, `ARCHITECTURE.md`, `REQUIREMENTS.md` (or `requirements/`), `docs/features/`, `docs/adr/`, `docs/open-questions.md`, `docs/backlog.md`.
- `articles/INDEX.md` + recent articles.
- `CHANGELOG.md`.
- `tools/audit.sh` last run output (assumed clean).

## Procedure

1. **Pillar usage check.** For each pillar in `PRODUCT.md`, grep the last 20 `F-NNN.md` files. If a pillar has zero citations, it is decoration. Either:
   - Cite it in upcoming work (and note here),
   - Rephrase it as an actionable veto criterion,
   - Or retire it from `PRODUCT.md` with a one-line note.

2. **Anti-persona usage check.** Same grep against decisions / ADRs. An anti-persona never cited is an anti-persona that hasn't shaped the product.

3. **Requirement → test coverage.** For each `R-*`, grep the test suite. Output one of:
   - **Tested** — at least one test name carries the id.
   - **Specced-not-tested** — `F-*.md` references the id but no test does.
   - **Stranded** — neither tests nor features reference it.
   - **Retired** — explicitly marked `RETIRED` (correct).
   `Stranded` rows are the loudest signal of decay.

4. **ADR liveness.** For each ADR, grep code + features for the decision's subject (the actual class / module / library / pattern named in the ADR). If absent: ADR is stale. Mark `superseded` with a pointer or `dormant — relevant-if X returns`.

5. **Article rot.** For each `articles/*.md`:
   - `review_by` past → flag.
   - `model:` is older than the agent surface in current use → flag.
   - Library / framework named in `applies_to` no longer in `package.json` / lockfile → flag.
   - Hand off flagged items to `0c-prune-articles`.

5a. **ADR review_by + retire_when liveness.** For each `docs/adr/*.md`:
   - `Review by:` field present and not yet past → fine.
   - `Review by:` past → flag for re-evaluation. The world the ADR was written into may no longer exist; either re-affirm with a new `Review by:` date or supersede.
   - `Retire when:` condition holds today → flag for retirement. ADRs without exit conditions live forever as fossils; retire them (`Status: deprecated`) once the trigger fires.
   - `Retire when:` condition is unfalsifiable / vague → flag for re-write. "if needed" / "when appropriate" are not exit conditions.
   `tools/audit.sh` check 18 catches the date-overdue case mechanically; this step adds the semantic check on `Retire when:`.

6. **Open question staleness.** Each `Q-NNN` with `Status: open` for > 1 quarter: revisit. Either decide it (and write an ADR) or move it to `backlog.md` with `intentionally-deferred — <reason>`. Open questions that hang forever are how features secretly never ship.

7. **Abandoned features tidiness.** Each feature in `docs/features/_abandoned/` should have:
   - `Status: abandoned`.
   - `Abandonment` block filled.
   - At least one article filed *or* a one-line justification why no lesson applied.
   Otherwise: `0b-write-article` triggered now.

8. **ID-LEGEND drift.** If using namespaced IDs, every prefix in use across artifacts must appear in `ID-LEGEND.md`. Reverse: every prefix in `ID-LEGEND.md` should still own at least one live artifact.

9. **Backlog hygiene.** `backlog.md` items > 1 year old: either promote with a date, or retire with a reason. Backlog as graveyard accumulates noise.

10. **Output a Spine Health Report** — append to `docs/spine-health.md` (create if absent):
    ```
    # Spine Health YYYY-Q[1-4]
    - pillars: 4/5 cited; "fast" decoration → action: rephrase as veto.
    - anti-personas: cited / decoration list.
    - requirements: tested 41 / specced-not-tested 3 / stranded 2 / retired 6.
    - ADRs: live 8 / stale 2 / superseded 1 → actions.
    - articles: fresh 11 / flagged 4 → handed to 0c-prune-articles.
    - open questions: 3 stale → decisions queued.
    - abandoned features: 2; both have lessons.
    - ID-LEGEND: clean.
    - backlog: 12 items; 2 over 1 year → retired.
    ```

11. **File `0b-write-article`** if a recurring rot pattern surfaced (e.g. "we keep failing to cite pillar X" → that's a process lesson).

## Heuristics

- **Citations beat existence.** A pillar / persona / ADR / article that nothing cites isn't shaping work. Either make it cite-worthy or retire it.
- **Stranded > orphan.** The audit script catches orphans (id with no parent). The real damage is done by stranded ids (id with a parent but no test, no commit, no consequence).
- **One pass per quarter, not per feature.** This is heavy; running it weekly produces noise.
- **Do not delete on first run.** Flag everything; act after the user reviews. Spine surgery is high-trust.

## Anti-patterns to refuse

- Silent retirement of a pillar / ADR / requirement. Always leave a one-line "retired YYYY-MM — reason" trail.
- Skipping the pillar check because "the pillars are obvious". The whole failure mode is that they stop being obvious by month 6.
- Treating a clean `audit.sh` as proof of health. Mechanical green ≠ semantic green.
- Running this skill mid-feature. It's heavy; run it between cycles.

## Done criteria

- `docs/spine-health.md` updated with this quarter's report.
- Each flagged item has a queued action (rephrase / retire / supersede / write article / decide question).
- Any rot pattern triggered a `0b-write-article`.
- `tools/audit.sh` still clean afterward.
