# Vibe Coding Skills

Skills are **on-demand techniques** the agent (or user) can invoke at any point in the loop. They are not workflow steps. Workflows are sequenced; skills are situational.

> **Skill vs workflow:** A workflow is a phase of the loop. A skill is a tool you reach for *inside* a workflow when a specific need arises.

> **Why only 8?** Every skill is a load on the agent's attention. Add only when a real, recurring pain triggers it.

## Index

| Skill                                  | When to invoke                                                        | Pairs with                          |
| -------------------------------------- | --------------------------------------------------------------------- | ----------------------------------- |
| [`grill`](./grill/SKILL.md)            | Plan / idea is fuzzy, language is overloaded, scope is unclear        | `01-product`, `04-feature-spec`     |
| [`zoom-out`](./zoom-out/SKILL.md)      | Agent or user is unfamiliar with a code area                          | `06-implement-slice`, `06b-fix-bug`, `07-refactor-prune` |
| [`split-feature`](./split-feature/SKILL.md) | An `F-NNN` is too big for one invariant-pass / Reality-Check slice | `04-feature-spec`                   |
| [`red-team-self`](./red-team-self/SKILL.md) | Before declaring any item done; calibrates over-confidence         | `06-implement-slice`, `06b-fix-bug`, `09-review-traceability` |
| [`critic`](./critic/SKILL.md)          | Fresh-context review pass: re-derive contract from spec, diff against impl | before merge of risky / user-facing slices |
| [`resume`](./resume/SKILL.md)          | Session start mid-feature; context reset                              | any in-flight workflow              |
| [`compact`](./compact/SKILL.md)        | Context > 60% full; before any `06b` retro                            | any in-flight workflow              |
| [`spine-doctor`](./spine-doctor/SKILL.md) | Quarterly semantic health check of the spine                       | `0c-prune-articles`, `09-review-traceability` |

## Invocation

The user invokes a skill by name in plain English: "grill me on this", "zoom out", "split F-014".

The agent invokes a skill **proactively** when its trigger fires. The agent should announce in one line ("Switching to `grill` — your plan has 3 unresolved branches.") and run it.

## Triggers (proactive use by the agent)

| Situation                                                                  | Invoke              |
| -------------------------------------------------------------------------- | ------------------- |
| Advisor mode (Step 2.5 of `AGENT.md`) detects ≥2 unresolved branches       | `grill`             |
| User asks to implement / fix code in a module the agent hasn't read        | `zoom-out`          |
| `04-feature-spec` produces a checklist that won't fit one invariant-pass slice | `split-feature` |
| About to mark any user-visible checklist item or bug-fix done              | `red-team-self`     |
| Pre-merge on user-visible or large slices                                  | `critic`            |
| Session start mid-feature, or context reset                                | `resume`            |
| Context window > 60% full, or before a `06b` retro                         | `compact`           |
| Quarterly health pass; or after ≥5 features shipped since last run         | `spine-doctor`      |

## Authoring new skills

Use any existing `SKILL.md` as a template. Keep skills <100 lines. If it grows past that, it's probably a workflow.

```yaml
---
name: <kebab-case>
description: <one sentence — when this skill should be invoked>
---

<one-paragraph mental model>

## When to invoke
## Procedure
## Done criteria
## Anti-patterns
```

Skills that depend on the spine must say so in their "Inputs" section so lazy-loading in `AGENT.md` Step 1 works.
