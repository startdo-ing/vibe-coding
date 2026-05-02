---
name: grill
description: Interview the user relentlessly about a plan, idea, or feature until every branch of the decision tree is resolved. Use when intent is fuzzy, terminology is overloaded, or scope is unclear. Augments `01-product` and `04-feature-spec`.
---

Interview the user one question at a time about every aspect of their plan until you reach shared understanding. Walk down each branch of the decision tree, resolving dependencies between decisions one-by-one. For each question, **provide your recommended answer** with a one-sentence rationale, so the user can accept or override quickly.

This is not a survey. It's a conversation. **One question at a time, wait for the answer, then the next.**

## Inputs

- The user's request (raw, unedited).
- `docs/PRODUCT.md` if the request might affect product pillars or glossary.
- `docs/REQUIREMENTS.md` (or `docs/requirements/`) if the request might create or modify behaviors.
- `docs/features/F-*.md` related to the request, if any.
- `docs/open-questions.md` — every unresolved branch becomes a `Q-NNN` candidate.

## When to invoke

- Advisor mode detected ≥2 unresolved branches.
- The request is a vision/idea, not a concrete contract.
- Two terms in the request collide with the glossary in `PRODUCT.md`.
- The user asked you to "design F-NNN" but acceptance criteria aren't fixed.
- The user explicitly says "grill me", "interview me", "challenge this plan".

## Procedure

1. **Skim the spine** for context. Note any glossary term, pillar, or `Q-NNN` the request touches.
2. **Open the decision tree.** Privately list the branches you'd need to resolve before a feature spec is writable: target user, trigger, success criteria, failure modes, data shape, security boundary, performance budget, out-of-scope items.
3. **Ask one question.** Phrasing template:
   > **Q:** <one-sentence question>.
   > **My recommendation:** <one sentence, tied to the spine if possible>.
   > **Why:** <one short reason>.
4. **Wait for the answer.** Do not stack questions. Do not move on if the answer is ambiguous — clarify in the next turn.
5. **Update artifacts inline as decisions crystallise:**
   - New domain term → add to the glossary in `PRODUCT.md` immediately.
   - Hard-to-reverse decision with ≥2 viable alternatives → queue an ADR (`08-adr`). Don't write it during the grill; just note it.
   - Unresolved branch the user can't decide yet → file as `Q-NNN` in `docs/open-questions.md` and continue.
   - Behavior the user just committed to → draft a requirement id in your head; it'll land in `REQUIREMENTS.md` after the grill.
6. **Challenge contradictions.** If the user's answer conflicts with `PRODUCT.md`, an existing requirement, or something they said two questions ago, surface it: "You said X earlier; this answer implies Y — which holds?"
7. **Stop when the tree is closed.** Every branch is either decided, parked as `Q-NNN`, or explicitly out-of-scope. Then summarise in ≤10 bullets and route to the next workflow (`04-feature-spec` or `02-requirements`).

## Heuristics

- Prefer questions that resolve **scope** and **failure modes** over questions about preference.
- Use concrete scenarios to stress-test answers: "Walk me through what happens when a user does X with input Y."
- If the user dodges a question twice, file it as `Q-NNN` and move on. Don't loop.
- If a question can be answered by reading the codebase, read the codebase instead of asking.

## Anti-patterns

- Asking 5 questions at once.
- Accepting "yeah whatever" without parking it as `Q-NNN`.
- Inventing requirements to fill ambiguity.
- Continuing the grill after the tree is closed. End the session.
- Writing the feature spec inside the grill — that's `04-feature-spec`'s job.

## Done criteria

- Every branch of the decision tree is decided, parked as `Q-NNN`, or explicitly out-of-scope.
- Glossary terms used during the grill are reflected in `PRODUCT.md`.
- A summary of decisions is shown to the user.
- The next workflow is named (`04-feature-spec`, `02-requirements`, etc.).
