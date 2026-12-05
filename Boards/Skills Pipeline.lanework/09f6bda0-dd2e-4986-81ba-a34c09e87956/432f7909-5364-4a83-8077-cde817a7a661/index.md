---
schema: 1
kind: card
title: "Stop running the full smoke suite on every card: one run at a time, scoped runs per card, the full run on main"
order: 12288
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T16:25:31Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T18:19:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-05T18:46:18Z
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

## Decided

- **Scoped runs are the rule** (parts 2 and 3): [the owner's answer](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/12c7538a-2fb6-4b45-a49d-0637665d36df). Repo `CLAUDE.md` § Working on a skill then reads: Verified = the sections `tests/scope.sh` names passing, plus a new smoke case for new script behavior. The full run is owed on `main` and at release.

## Risks

- A case that breaks only in a full run reaches `main` red. Held by: the push run on `main`, fix-forward, and the release stop.
- A wrong map hides a failure. Held by: an unmapped file under `skills/` or `tests/` → full run, never no run. A smoke case in `static` fails when a script under `skills/` has no row in the map.
- A stale lock blocks every run. Held by: the lock names its holder pid, and a dead holder is taken over.

## Open calls

- ~~The hosted workflow (`.github/workflows/smoke.yml`): **A (recommended)**: skip pushes that change only `Boards/` and cancel a branch's superseded runs. **B**: leave it as it is.~~ **ruled 2026-12-05: A, skip board-only pushes and cancel superseded runs.**

## Recommendation

Build in the order above, part 1 first and alone, each part its own commit. Part 4 is a line in repo `CLAUDE.md`, no script.
