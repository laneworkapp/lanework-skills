---
schema: 1
kind: card
title: "Scripts disagree on which lane a title names"
order: 2048
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-06T01:57:32Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:21:05Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Every shell script that looks a lane up will read its title one way and compare it one way, so a lane one script finds is found by all of them.

## What is wrong

Run on throwaway boards with `main` at `3fe31c55`. The `Active` lane's title is written several ways and holds a card with an agent comment carrying a session.

| Title as written | `lane_by_title` (`move-card.sh`) | `lint-leases.sh` | `arm-pass.sh` |
|---|---|---|---|
| `Active`, `"Active"`, `'Active'` | sees | sees | sees |
| `Active # build`, `"Active" # build` | sees | misses | sees |
| `"Active "` | misses | misses | sees |
| `"\u0041ctive"` | sees | misses | sees |
| value on the next line | misses | misses | sees |
| `active` | misses | misses | misses |
| no `kind: lane` line, which the guide allows | misses | misses | sees |

`heal-descriptors.py` takes `active` and a kind-less lane for `Active` (read).

What follows, also run:

- An `Approved` lane written `approved`, or with no `kind` line, drops the `start-card.sh` gate: a card in Ideas starts.
- `arm-pass.sh` skips `Done` and `done`, and sweeps `DONE`.
- `resolve-ticket.sh --to out-of-scope` matches source lanes inside one space-joined string: a ticket in a lane titled `Blocked Working` is dropped, exit 0.

## Proposal

As counsel ruled on the thread: one lane-title reader and one comparison in `lib.sh`, the match exact after decoding.

- A lane is a depth-1 folder with an `index.md` whose `kind` is `lane` or absent. Any other kind is not a lane.
- Its title is read as `fm_title` reads it: escapes decoded, comment dropped, folded lines joined, outer blanks trimmed. Same lane when equal, case included.
- A new `lane_title <lane folder>` prints that title, and returns 1 for a folder that is not a lane. `lane_by_title` is built on it.
- A lane name a caller passes in goes through the same blank rule, so a name with a doubled blank still finds its lane.
- Callers, all through the reader:
  - `lint-leases.sh`: the title read in its awk. Every lane titled as a working lane stays checked, not only the first.
  - `move-card.sh` `find_card`.
  - `start-card.sh`: `LANE`, `SRCT`, `lane_now` (the `Approved` gate and `Frontier` mark go through `lane_by_title`).
  - `arm-pass.sh`: `title_of` for lanes, the kind rule, and the `[Dd]one` test, which becomes `Done`.
  - `deps.sh` `lane_of`, `file-ticket.sh` `dlane`, `claim-ticket.sh` `where`.
- `resolve-ticket.sh` compares its source lanes one by one.
- The discovery scripts need no edit: their only lane lookups are `lane_by_title` calls.

This closes the lane lookup limit [the folded titles card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aa1e1431-c4dc-4c20-873e-5b5db55bc979) left open.

Not in this card: case or inner-blank folding beyond the rule above (renamed and drifted names are [the names question](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493)); `heal-descriptors.py`, whose case-insensitive match of a lane set is how it recognises a board kind (its key reading is [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3)); card titles; the display readers in `read-board.sh` and the merge driver.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `lane_title`, `lane_by_title`; the `fm_value` and `fm_title` comments that say lane lookup reads one line |
| `skills/work/scripts/lint-leases.sh`, `move-card.sh`, `start-card.sh` | as above; headers |
| `skills/watch/scripts/arm-pass.sh` | as above; header |
| `skills/plan/scripts/deps.sh`, `file-ticket.sh`, `claim-ticket.sh`, `resolve-ticket.sh` | as above |
| `docs/scripts/lanework.md` | the rule stated once; `lane_by_title` and `fm_title` rows; a `lane_title` row |
| `docs/scripts/work.md`, `watch.md`, `plan.md`, `discovery.md` | link to the rule |
| `docs/scripts/heal.md` | named as the one exception |
| `tests/smoke.sh` | the matrix below |

## Verification

Cases first, red on `main`.

- A matrix: plain, quoted, single-quoted, escaped (`"\u0041ctive"`), commented, trailing blank, value on the next line, lower case, no `kind` line, a non-lane `kind`; each against each reader, with one same and correct answer (lower case and a non-lane kind: not found by any).
- `start-card.sh` refuses a card outside Approved when `Approved` has no `kind` line.
- `resolve-ticket.sh --to out-of-scope` refuses a ticket in a lane titled `Blocked Working`.
- `arm-pass.sh` sweeps a lane titled `done` like any lane not titled `Done`.
- `lib.sh` changes, so the run is `full`.

## Done when

The matrix and the three cases pass, the full run is green, every lane on this repo's boards still resolves, and the docs state the rule once.

## Risks

- **Narrowing**: the start gate and `resolve-ticket.sh` refuse where they passed; `done` is swept.
- `fm_title` also collapses inner blank runs, so `Out  of scope` becomes `Out of scope`. This follows from reading as `fm_title` reads.
- `fm_title` takes the last `title` key where `lane_by_title` takes the first today.
- A double-quoted title broken with a trailing backslash is still not decoded by `fm_title`.
- Any depth-1 folder with an `index.md` and no `kind` now counts as a lane.
- `lib.sh` readers run in bash 3.2 and two locales.

**Order**: one worker; commit 1 the matrix, 2 `lib.sh`, 3 the callers. Opus, adversarial review. Build after these are on `main`:

- [restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`fix-restamp`: `lib.sh`, `move-card.sh`, `resolve-ticket.sh`), as counsel ruled;
- [stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`fix-side-note`: `resolve-ticket.sh`, `lib.sh`), [label-card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) and [post-ask](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`lib.sh`);
- [Add Context clicks](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ea72a215-5f34-4e63-9ad6-fc0bb67786c4) and [the fswatch check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f1747417-438f-4552-9011-b4de2f05ee6b) (`arm-pass.sh`).

[The title-reading leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840) should land first: it fixes the slow trim in `fm_title`, which every lane lookup would now run, and it leaves `start-card.sh`'s lane reads alone because `lane_by_title` could not follow, which this card changes.

Back to counsel if a script needs a looser match to keep a documented behavior, or a board in this repo stops resolving a lane.

## Open calls

None.

## Recommendation

Build: the disagreement silently drops a gate.

## Source

[The inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), section G of its table.
