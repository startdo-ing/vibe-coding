---
name: zoom-out
description: Give a higher-level map of an unfamiliar code area — its modules, callers, and how it fits the system — using the project's domain glossary. Invoke before implementing or fixing in code you (or the user) don't know well.
---

You don't know this area of code well. Go up a layer of abstraction. Give a map of the relevant modules and callers, using the project's domain glossary vocabulary from `PRODUCT.md`.

## When to invoke

- About to start `06-implement-slice` or `06b-fix-bug` in a module you haven't read.
- User says "I don't know this area", "zoom out", "give me a map", "explain the bigger picture".
- A `Q-NNN` involves a code area neither you nor the user understands well.

## Inputs

- The module / file / directory in question.
- `docs/PRODUCT.md` glossary (so the map uses canonical terms, not invented jargon).
- `docs/ARCHITECTURE.md` layer rules.

## Procedure

1. Identify the module's **role** in the system (entry point? orchestrator? data layer? cross-cutting?).
2. List its **callers** (who imports / invokes it) and **callees** (what it depends on). One line each.
3. Map each item to a glossary term from `PRODUCT.md`. If a name doesn't match the glossary, flag it as a candidate for renaming or for adding to the glossary.
4. Note **invariants** the module enforces and **events** it emits. These are the contract.
5. Render as:

   ```
   <module>
     role: <one phrase, glossary terms>
     callers: <- A, B
     callees: -> C, D
     invariants: ...
     events: ...
     unknowns: <Q-NNN candidates>
   ```

6. Surface contradictions: if the code disagrees with `ARCHITECTURE.md` layer rules or `PRODUCT.md` glossary, name them as `Q-NNN` candidates.

## Heuristics

- Prefer **breadth** over depth. The point is orientation, not deep dive.
- If callers/callees exceed ~10 each, summarise by category instead of listing.
- Don't read tests at this stage — they're a different abstraction layer.

## Anti-patterns

- Pasting whole files into the response. Map, don't quote.
- Inventing module roles. If a module is unclear, file `Q-NNN`.
- Continuing to implement code without first sharing the map with the user when they invoked this skill.

## Done criteria

- A 5–15 line map exists.
- Glossary mismatches are surfaced.
- The user (or the agent's next workflow) can name what to change without re-reading the code.
