---
title: Additive drift — features that grow without ever shrinking
date: 2025-01-15
category: failure-mode
tags: [scope-control, refactor, dead-code]
status: seed
---

# Additive drift

The single most common failure mode of AI-assisted development is **monotonic accumulation**. Every slice adds. Almost no slice removes. Over weeks, the codebase grows files, options, abstractions, dependencies, configuration knobs, and feature flags. None of these were strictly wrong when added; the problem is that nothing was retired alongside.

## The mechanism

The agent is asked to "add support for X". It dutifully adds X. It does not look at whether X obsoletes Y, whether the introduction of X is the right moment to delete Z, or whether X could replace half of W. The user, focused on the new capability, doesn't notice either. Each diff is locally correct; the codebase becomes globally bloated.

LLMs amplify this because they read the existing code and pattern-match to it. If the code has 12 helper functions, the LLM writes a 13th. If the config has 8 knobs, the LLM adds a 9th. The model that wrote helper #13 has no memory of helpers #1–#7 being made redundant when #8 shipped.

## Symptoms

- Test suite grows linearly with features but coverage doesn't.
- Two functions with similar names that "do almost the same thing".
- Config flags that haven't flipped in six months.
- Imports that were used "for the migration" but the migration shipped a year ago.
- Dependencies in `package.json` / `Cargo.toml` / `requirements.txt` whose names nobody on the team remembers.
- `// TODO: remove after X` where X happened.

## Counter-measures

- **`07-refactor-prune` after every slice.** Not a quarterly cleanup; a per-slice habit. Ask: "what does this diff make redundant?" The answer is rarely zero.
- **`spine-doctor` quarterly.** Mechanical detection of dead requirements, retired flags, orphan ADRs.
- **Cap diff size.** A 200-LOC slice that grows the codebase by 200 lines is fine; a 200-LOC slice that grows it by 800 hides accidental scope.
- **Refuse to ship a flag that lacks a kill date.** Feature flags with no removal plan are scope creep with extra steps.
- **Track LOC trend.** Not as a target (Goodhart) but as a smoke alarm. If LOC grows monotonically across 10 slices, run `07-refactor-prune` with intent.

## Anti-pattern: "let's keep it for backward compatibility"

In a pre-release or internal codebase, this phrase is almost always wrong. There is no backward to be compatible with. The phrase usually means "I'm scared to delete it". Delete it; tests will tell you if you were wrong.

## Related

- `vibe-coding/.agent/workflows/07-refactor-prune.md` — the per-slice prune.
- `vibe-coding/.agent/skills/spine-doctor/SKILL.md` — the periodic sweep.
- `vibe-coding/.agent/workflows/14-feature-sunset.md` — the protocol for shipped+used features that should retire.
