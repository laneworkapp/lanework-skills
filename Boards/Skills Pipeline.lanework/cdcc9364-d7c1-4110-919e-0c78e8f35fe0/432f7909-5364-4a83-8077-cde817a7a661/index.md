---
schema: 1
kind: card
title: "Stop running the full smoke suite on every card: one run at a time, scoped runs per card, the full run on main"
order: 15360
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:25:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
waiting: {for: anyone, since: 2026-12-05T16:25:47Z, comment: 4b03a82d-9b08-4335-b3dd-807add84bc57}
modified: {at: 2026-12-05T16:25:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Every card runs the whole of `tests/smoke.sh` before it lands. The suite has 34 named sections and `--only` already runs any of them alone, but nothing says when a partial run is enough, and nothing stops two full runs overlapping.

- **Seen** (2026-12-05): eleven fix cards built at once; build workers and two sessions ran the suite together; load average about 200; one full run took over an hour and another was still in an early section after 23 minutes. No full run has been timed alone, so the suite's true cost is not known.
- **Rule today**: repo `CLAUDE.md` § Working on a skill: Verified = `tests/smoke.sh` passing.

## Proposal, four parts in order of payoff

1. **One full run at a time.** A machine-wide lock in `tests/smoke.sh`: a second run waits, and says what it waits for. Smallest change, and it fixes what was seen.
2. **Scoped runs for a card.** A script (`tests/scope.sh <base>`) maps the files a branch changed to the sections that cover them. A card lands on those sections plus its review. A change to `skills/lanework/scripts/lib.sh` or to `tests/smoke.sh` itself outside one section → full run.
3. **The full run moves to `main`.** `.github/workflows/smoke.yml` already runs the suite on every push; a red there is fixed forward. `scripts/release.sh` keeps its full run as the stop before `stable`.
4. **Batch cards that touch the same files.** Cards landing together merge onto one landing branch, one run for the batch.

- **Touches**: `tests/smoke.sh`, a new `tests/scope.sh`, repo `CLAUDE.md` (the Verified line). Nothing under `skills/`.
- **Done when**: a full run timed alone is on this card; two runs started together finish one after the other; `tests/scope.sh` names the sections for a sample of past fix branches, and each of those branches' new smoke cases falls inside the named set.
- **Relates**: [The smoke suite shares variables and process patterns across sections](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0c3079a4-cbc1-4d2e-92e9-ed11bd5a6bb2): a case that only breaks in a full run is what a scoped run would miss.

## Open calls

- Whether Verified may mean a scoped run: asked on this card. Part 1 does not depend on it.
