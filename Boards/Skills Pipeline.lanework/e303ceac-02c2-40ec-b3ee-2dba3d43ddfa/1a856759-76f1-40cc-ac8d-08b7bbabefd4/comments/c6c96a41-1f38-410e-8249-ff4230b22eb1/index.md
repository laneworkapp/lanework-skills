---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:42:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:42:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build stage: build now, as the first commit of the branch shared with the refusal-leftovers card; that card's build record holds the calls for the pair.**

- **Approach**: the batch calls (run scope, landing order, the five fixes in flight) are in [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/dbd1f95e-e891-4c1a-ad55-fe34a9030c42) on [migrate-asks refusal leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399). None of the five touches `inexact()`, `extends()` or `tests/fixtures/migrate/`.
- **Split and order**: one commit, first on the branch, before that card's cases. Waits on no other branch to land.
- **Tier**: sonnet, the pair's one worker. Haiku holds only if this card is built alone.
- **Review**: the branch's one adversarial review covers this commit; its trigger is the other card's. Built alone: standard.
- **Verify**: the pair's one run, the line `tests/scope.sh main` prints (`label_kinds`, `migrate`, `usage_guard`), in place of `--only migrate` alone.
- **Open calls**: none
- **Back if**: none beyond the shape record's.
