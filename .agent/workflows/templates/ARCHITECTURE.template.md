# Architecture

## Layers
```
<cli/ui>     → user-facing entry points
<services>   → use-case orchestration
<adapters>   → db, filesystem, network, external processes
<domain>     → pure types and business rules
```

## Dependency Rules
- `domain` imports nothing from this project.
- `adapters` may import `domain`.
- `services` may import `domain` and `adapters`.
- `cli/ui` may import `services` only (never adapters or domain directly).
- Cross-imports between same-layer modules: TODO (allowed? case-by-case?).

> CI must enforce these rules. (See ADR-NNNN.)

## Tech Stack
| Concern        | Choice | Rationale (link ADR) |
| -------------- | ------ | -------------------- |
| Runtime        | TODO   | ADR-NNNN             |
| Test runner    | TODO   | ADR-NNNN             |
| Persistence    | TODO   | ADR-NNNN             |
| Logging        | TODO   | ADR-NNNN             |
| Config/secrets | TODO   | ADR-NNNN             |

## Conventions
- **Folder layout:** TODO.
- **File naming:** TODO (e.g. `kebab-case.ts`, tests `*.test.ts` colocated).
- **Symbol naming:** TODO.
- **Errors:** TODO (exceptions vs Result vs hybrid; user-facing error catalog location).
- **Logging:** TODO (structured JSON, fields, levels).
- **Config:** TODO (env vars, files, precedence).
- **Commit style:** `F-NNN: <imperative summary>`.

## Test Pyramid
| Layer        | Scope                               | Speed  | Where bugs hide |
| ------------ | ----------------------------------- | ------ | --------------- |
| unit         | pure domain functions               | <1ms   | logic edges     |
| contract     | service public APIs (mocked I/O)    | ~10ms  | wiring          |
| integration  | service + real adapters (sqlite/fs) | ~100ms | adapter quirks  |
| e2e          | CLI/HTTP entry → real deps          | ~1s    | UX, regressions |

Default new tests to the **highest layer that runs fast enough**.

### Test determinism (mandatory)

Every test, every layer:

- **No wall-clock.** Freeze time at a fixture value; advance via the testing clock. `Date.now()` / `time.time()` / `DateTime.UtcNow` outside fixtures is a defect.
- **Seeded RNG.** Every random source is constructed with an explicit seed; the seed is part of the test fixture.
- **No live network.** Mock at the adapter boundary or use a recorded fixture. Tests that hit the real network are integration smoke, not unit/contract.
- **No shared mutable state across tests.** Fresh DB / temp dir / clean queue per test.
- **Snapshot / fixture provenance:** every snapshot file records the command that produced it. Updates require a written reason in the commit message.
- **Order independence.** Tests must pass under reverse and randomized order.
- `flaky` is **not** a test status. A flake is a `06b-fix-bug` defect; quarantine plus retro plus regression test, never `--rerun`.

## Observability
- TODO: log fields every request/run carries (correlation id, user id, request id).
- TODO: metric naming convention (e.g. `<domain>_<noun>_<unit>`); default labels.
- TODO: trace span naming convention; sampling.
- TODO: error catalog location and shape (per-code message + remediation).

## Performance Budget (project-level)
*Default budgets every feature inherits unless its `F-NNN` overrides. Measured in Reality Check transcripts.*

- **Hot path latency:** TODO (e.g. `p95 ≤ 100 ms`).
- **Cold start:** TODO.
- **Memory ceiling:** TODO.
- **DB query budget:** TODO (e.g. ≤ 3 queries per request, no N+1).
- **Bundle / install size:** TODO.

## Security & Secrets
- **Secrets storage:** TODO (env var precedence, vault, key file). Never committed.
- **Authn / authz model:** TODO. Where checks live; default-deny.
- **Trust boundaries:** TODO — list each (user → service, service → DB, service → external API).
- **Standards:** OWASP Top 10 awareness; new deps require a written justification (license, size, maintenance, alternative).
- **Audit log:** TODO — which actions are recorded, retention.

## Dependency Hygiene
- New third-party deps require a written justification before merge (license, size, maintenance, alternative considered).
- Lockfile committed; pinned major versions.
- Licenses compatible with project license; copyleft requires ADR.
- High/critical CVEs block merge until upgraded or replaced.

---
*Stable document. Changes that violate this file require an ADR.*
