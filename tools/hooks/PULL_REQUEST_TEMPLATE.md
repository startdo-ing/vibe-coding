# Pull Request

## Feature
- **F-NNN:** <link to `docs/features/F-NNN-<slug>.md`>
- **One-line summary:** <user-visible change>

## Reality Check transcript
*Verbatim: command, stdout/stderr, observed state, fingerprint (`date -Is` / `git rev-parse HEAD` / pid / fixture id). See `AGENT.md` § Behavioral rules D.*

```
TODO
```

## Audit
- [ ] `tools/audit.sh F-NNN` exits 0 (paste tail of output)

## Done gates
- [ ] All acceptance criteria covered by tests with the requirement id in the name
- [ ] `07-refactor-prune` ran (link the deletion-pass commit)
- [ ] `red-team-self` ran — three failure modes filed in `F-NNN.md`
- [ ] `09-review-traceability` clean
- [ ] `CHANGELOG.md` line added

## Out of scope
- TODO — moved to `docs/backlog.md` or a separate `F-NNN`.

## Notes for the reviewer
- TODO
