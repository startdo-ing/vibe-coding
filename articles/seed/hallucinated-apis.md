---
title: Hallucinated APIs — the verify-api failure class
date: 2025-01-15
category: failure-mode
tags: [verify-api, third-party, hallucination]
status: seed
---

# Hallucinated APIs

The model confidently writes `client.users.findOrCreate({ where: { email } })`. The library has a `findFirst` and a `create` but no `findOrCreate`. The code compiles (or worse, runs in dev because the symbol resolves to `undefined` and the call silently no-ops). It fails in production six weeks later when a real path exercises it.

This failure class accounts for roughly a third of "the AI wrote bad code" incidents in any sufficiently long-running project. It is not solved by better prompts; it is solved by **mechanical verification at write-time**.

## The mechanism

The model's training corpus contains millions of `findOrCreate` calls (Sequelize, Mongoose, Django ORM, ActiveRecord). The user's project uses a different library that lacks the method. The model interpolates: "this looks like an ORM, ORMs have `findOrCreate`, write `findOrCreate`". The hallucination is generative, not retrieval; it cannot be fixed by giving the model "more context" because the model does not know that it does not know.

Adjacent failure modes:

- **Wrong signature**: the method exists but takes different args.
- **Wrong return type**: returns `Promise<User>` instead of `Promise<[User, boolean]>`.
- **Wrong error semantics**: claimed to throw on conflict; actually returns null.
- **Wrong version**: API exists in v3 of the library, project uses v2.

## Symptoms

- Code that compiles but fails first time it's exercised by a real test.
- Methods that appear nowhere in the library's docs but the model "remembers".
- Stack traces showing `undefined is not a function` on a method the source clearly references.
- Tests that pass because the test-double has the same hallucinated shape as the call site.

## Counter-measures

- **Verify the API before merging** any new third-party call. Resolve the symbol against the **actual** package version in `package.json` / `Cargo.toml` / `requirements.txt`. Paste the type signature. Cite the docs page or source line.
- **Smoke test at the boundary.** A test that exercises the real library (not a mock) at least once per call site catches hallucinations even when types pass.
- **Pin versions.** A range like `^4.0.0` lets the lockfile drift; a hallucinated method that "exists in 4.2 but not 4.1" becomes a Heisenbug.
- **Audit reflex on dep additions.** Every `justify-dep` triggers `verify-api` for the symbols actually used.

## Why types alone are not enough

TypeScript / Rust / Python type-checking catches signature mismatches *if* the types are accurate. Many libraries ship inaccurate types (any-typed, stale, or generated from docs that lag the implementation). The mock in the test file is also typed — and matches the hallucination because the mock was written by the same model. The check that breaks the loop is **running the real library**, even once.

## Related

- `vibe-coding/.agent/skills/verify-api/SKILL.md`
- `vibe-coding/.agent/skills/justify-dep/SKILL.md` (paired check on add)
- `vibe-coding/.agent/skills/db-query/SKILL.md` (the SQL flavor of the same failure)
