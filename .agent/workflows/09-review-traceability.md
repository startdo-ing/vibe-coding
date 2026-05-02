# 09 · Review Traceability

Mechanical audit catching the failure mode that hurts most: **features silently going missing between artifacts.**

## Mental model
Traceability cannot rely on human memory. The audit is a **mechanical grep** across artifacts and git history. If it can't be automated, it isn't an audit. Run it before declaring a feature done and before every release.

## Inputs to load
- `REQUIREMENTS.md` (or `requirements/*`) and `ID-LEGEND.md`.
- `docs/features/F-*.md`.
- Test suite source.
- `git log` since last release / since this feature's first commit.
- `docs/open-questions.md`.
- `docs/adr/*`.

## Procedure
The agent (or a script) must produce a report answering all eight questions, with file/line citations:

> **Prefer the script.** [`tools/audit.sh`](../../tools/audit.sh) implements all eight checks below as a single command and exits non-zero on findings. Wire it into pre-push / PR CI; that is what makes traceability mechanical instead of aspirational. The narrative below is the spec the script implements; run it by hand only if the script can't (e.g. unusual id scheme).

1. **Orphan requirements.** For each Must/Should requirement: is there ≥1 feature file linking it? Grep `R-*` ids across `docs/features/`. List unmatched.
2. **Orphan features.** For each `F-*` not status `done`: does it link ≥1 requirement id? List violators.
3. **Orphan tests.** Every test name should contain a requirement id. Grep test files; list tests without an id.
4. **Untested acceptance.** For each acceptance criterion in the requirements (G/W/T entry, invariant statement, matrix cell), is there a matching test? Cross-check by id and a keyword from the criterion text.
5. **Untagged commits.** Scan `git log` since feature start; list commits not matching `^F-\d+:` (or namespaced equivalent), excluding `chore:` / `docs:` prefixes.
6. **Unresolved open questions.** For each `Q-NNN` referenced from a feature in scope: is its status `decided`? List violators.
7. **Orphan ADRs / unlinked decisions.** For each ADR touched / created in this slice: is it linked from `F-NNN.md` and (if it changes a rule) from `ARCHITECTURE.md`? List unlinked.
8. **Reality Check completeness.** Every checklist item with user-visible effect has a Reality Check transcript with a fingerprint (per workflow `06`). List items missing a transcript or fingerprint.

Output a compact report:

```
== Traceability report for F-014 (and Unreleased) ==
Orphan requirements (Must/Should): R-SCAN-007, R-CLI-014
Orphan features:                   none
Orphan tests:                      tests/scan/proposal.test.ts:42
Untested acceptance:               R-SCAN-014 AC#3, SM-G02 cell [step+adoptive]
Untagged commits:                  abc123 ("wip"), def456 ("more changes")
Unresolved open questions:         Q-014 (depended on by F-014)
Unlinked ADRs:                     ADR-0007 (not referenced from F-014)
Missing Reality Check / fingerprint: checklist item 4 ("CLI entry")
```

7. **Resolution.** If any list is non-empty:
   - **Do not mark the feature/release `done`.**
   - For each item, either fix it (preferred) or **explicitly waive** it with a written reason in `docs/backlog.md` or a new ADR.
   - Never adjust a requirement to match what was implemented; either implement what was specified, or supersede the requirement via a new id and mark the old one RETIRED.

8. **On pass:** advance the feature status to `done`; append an entry to `CHANGELOG.md` keyed to `F-NNN`.

## Heuristics
- **Automate the grep.** A 30-line script that runs the report on every PR is the difference between this workflow being theater and being teeth-having.
- **Run after every slice**, not just before release. Drift compounds.
- **Watch for "phantom done":** a feature where every check passes but the user-visible behavior never works end-to-end. Add a smoke test from the user's POV; if you can't write one, the feature isn't done.

## Anti-patterns to refuse
- Waiving without a written reason.
- "Updating the requirement to match the implementation."
- Marking a feature done with red tests, even if "they're flaky."
- Skipping the audit because "I just looked at it."

## Done criteria
- Report produced; all eight lists empty (or each waiver justified in writing).
- `CHANGELOG.md` updated with `F-NNN` entry.
- Feature status set to `done` in `F-NNN.md`.
