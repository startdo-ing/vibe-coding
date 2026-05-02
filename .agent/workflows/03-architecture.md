# 03 · Architecture

Establish — or update — the slow-changing rules that keep the codebase from going shapeless under AI edits.

## Mental model
Architecture is **the constraints that survive features**. It is not a diagram. It is **dependency rules + conventions** that, when violated, create real costs. The agent's job is to make these rules **machine-checkable in principle** so future agents (and CI) can enforce them mechanically.

Architecture often **emerges from feature work**, not before it. The first version of `ARCHITECTURE.md` may be sparse; expand it when a feature surfaces a real choice. Don't pre-decide layers you don't yet need.

## Inputs to load
- `PRODUCT.md`, `REQUIREMENTS.md`.
- Existing `ARCHITECTURE.md`, `docs/adr/*`.
- Existing source code, package files, CI config.

## Procedure
1. **Identify the layers actually present** (or planned). Typical small-app stack: `cli/ui` → `services` → `adapters (db, fs, net)` → `domain`. Name them with the actual folder names.
2. **Write dependency rules explicitly** as one-sentence statements:
   - "`domain` imports nothing from this project."
   - "`adapters` may import `domain`."
   - "`services` may import `domain` and `adapters`."
   - "`cli/ui` may import `services` only."
   - Each rule must be **automatable** (e.g. a lint rule, a `dependency-cruiser` config, a grep). If you can't imagine the check, the rule is too fuzzy.
3. **Pick technologies and link rationale.** For non-trivial picks, write an ADR (workflow `08`) and link it from this file.
4. **Define conventions** the agent must follow without being reminded. Be concrete:
   - Folder layout.
   - File naming (e.g. `kebab-case.ts`, tests `*.test.ts` colocated).
   - Symbol naming.
   - Error handling style (exceptions vs Result vs hybrid; user-facing error catalog location).
   - Logging / observability shape.
   - Config & secrets handling (env precedence, file precedence).
   - Commit message format.
5. **Define the test pyramid** for this project. For each layer (unit / contract / integration / e2e): scope, target speed, what bugs it catches. The pyramid is referenced by workflow `05`.
6. **Capture cross-cutting concerns** that span features (auth, audit, i18n, telemetry). Each cross-cutting concern is a candidate ADR.
7. When a future feature wants to violate a rule → update the rule **and** write an ADR. Never silently violate.

## Heuristics
- **One-page rule:** if `ARCHITECTURE.md` exceeds ~1.5 pages, the long parts probably want to become ADRs.
- **Aspirational layers** ("microservices-ready", "event-sourcing-friendly") → reject for v1. Build for now.
- If a convention has been violated three times in code review, either enforce it in CI or remove it from the doc. Optional rules don't survive AI editing.
- New tech stack item arriving mid-project? **Always** an ADR before adoption.

## Anti-patterns to refuse
- Layer diagrams without dependency rules — they will be ignored.
- Tech choices without rationale.
- Conventions that contradict existing code without a migration note.
- Adding a "standards" section that's actually personal preference unrelated to the project.

## Done criteria
- Every layer has explicit dependency rules.
- Every tech choice has rationale (inline or via ADR).
- Conventions cover what the agent typically gets wrong (naming, error style, config).
- Test pyramid section exists.
