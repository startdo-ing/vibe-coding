# Articles — Lessons Index

Auto-maintained list of educational articles produced by `0b-write-article`.

**Read this index at the start of every implementation or bug-fix session.** It is the agent's persistent memory across sessions. New articles must register here in the same change that creates them.

> **If this index has no real entries after ~5 shipped features, you are skipping `0b-write-article`** — not "we had nothing to learn." Re-read the seven triggers in `0b-write-article.md` and back-fill the obvious ones from your CHANGELOG.

> **Articles decay.** LLM behavior, libraries, runtimes, and your own architecture evolve. Every article carries a `model:` and a `review_by:` date. Stale articles silently mislead the next session. Run `0c-prune-articles` quarterly.

## How to read

| Date       | Category            | Title (link)                         | Applies to     | Model | Review by | One-line takeaway |
| ---------- | ------------------- | ------------------------------------ | -------------- | ----- | --------- | ----------------- |
| YYYY-MM-DD | bug-pattern         | [Example: off-by-one in pagination](EXAMPLE.md) | universal | claude-opus-4 | 2026-Q3 | Always test the empty page and the exact-boundary page; both. |
| YYYY-MM-DD | library-quirk       | [Example: tz-aware datetimes silently coerce](EXAMPLE.md) | python | gpt-5 | 2026-Q3 | `datetime.now()` is naive; pin to UTC at boundaries. |
| YYYY-MM-DD | negative-result     | [Example: tried sharding too early](EXAMPLE.md) | universal | claude-opus-4 | 2026-Q3 | Optimise for read latency only after p95 ≥ budget for 2 weeks. |

*(Replace example rows with real entries as articles land. Examples remain for shape-reference; remove once ≥3 real rows exist.)*

## Categories

- **bug-pattern** — recurring class of defect with a known antidote.
- **architecture** — layer rules, dependency rules, conventions.
- **testing** — test-pyramid lessons; what catches what; what doesn't.
- **tooling** — editor, CLI, build, CI, agent-workflow tooling.
- **agent-workflow** — lessons about working with the AI agent itself.
- **negative-result** — approaches we tried and abandoned, with costs.
- **library-quirk** — non-obvious behavior of a third-party dep.
- **performance** — measured wins or pitfalls.
- **security** — vulnerability classes and antidotes.
- **process** — agent-process or workflow-tuning decisions (when a skill / workflow itself worked or didn't).

## Conventions

- One lesson per file. Filenames: `YYYY-MM-DD-<slug>.md`.
- Articles are **append-only**. To revise, write a new article that **`supersedes:`** the old one. The superseded article stays; both link.
- Every article's front-matter must include: `title`, `date`, `category`, `model`, `applies_to`, `review_by` (default: 2 quarters out), and `supersedes` (optional).
- An article without an entry in this index is invisible. Always update.
- Stale + unsuperseded after `review_by` → flagged by `0c-prune-articles`. Either confirm-and-extend, supersede, or retire.
