---
schema: 1
kind: card
title: "Filing scripts stamp label values the board does not define"
order: 3072
labels:
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T01:57:33Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:21:06Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`file-ticket.sh`, `file-record.sh` and `file-question.sh` will take their own labels from the board's definitions, and refuse to file when the board does not define them.

## What is wrong

The three scripts stamp their own label values without reading the board. Run on throwaway boards with `main` at `3fe31c55`, each exit 0 with no warning:

| Board | Command | Stamped |
|---|---|---|
| Plan board whose `ticket` kind lists `Interview` in place of `Grilling` | `file-ticket.sh --type grilling` | `Grilling` |
| Discovery board whose `record` kind lists `Architecture` and `Product`, `status` lists `live` | `file-record.sh --record ADR` | `ADR`, `accepted` |
| Discovery board with no `round` kind | `file-question.sh --round 1` | `Round 1` |

The values, ranks and icons are copies: the `case` blocks in `file-ticket.sh` and `file-record.sh`, and the `labels:` lines of `ticket-card.md`, `record.md` and `question-card.md`.

## Proposal

As counsel ruled on the thread.

- Each script puts its own labels on with `union_labels --strict`, before `union_lane_defaults`: `<value>:ticket`; `ADR` or `PDR` as `:record` and `accepted:status`; `Round <n>:round`.
- Rank, icon, spelling and kind name come from the board. The scripts' copies go.
- Each template's `labels:` line becomes `labels: []`, which `union_labels` fills in place.
- Kind not defined, or a value a closed kind does not list: exit 1, nothing written. The message names the kind and value, the values the board lists, and the founding template that holds the definition (`plan/templates/board.md`, `discovery/templates/board.md`; for `round`, the line `{type: round, text: Round, single: true}` from `lanework/templates/label-kinds.md`).
- The listed values are added to `union_labels`'s closed-kind message, so `label-card.sh` and `file-card.sh` show them too. The existing wording stays.
- An open kind takes any value once it is defined.
- An undefined `round` kind is refused like any other, and the message gives the line to add.

Not in this card: stamp-and-warn for a closed kind, adding definitions to a board, a flag mapping a renamed value ([the names question](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493)).

## Files

| path | change |
|---|---|
| `skills/plan/scripts/file-ticket.sh`, `skills/discovery/scripts/file-record.sh`, `file-question.sh` | the call, the message, the copies removed; headers |
| `skills/plan/templates/ticket-card.md`, `skills/discovery/templates/record.md`, `question-card.md` | `labels: []` |
| `skills/lanework/scripts/lib.sh` | `union_labels` closed-kind message |
| `skills/discovery/references/rounds.md` | filing by hand from the template now needs the `Round <n>` label added |
| `README.md` | Sizes counts for the changed templates and reference |
| `docs/scripts/plan.md`, `discovery.md`, `lanework.md` | exit rows; the `union_labels` row |
| `CHANGELOG.md` | an entry: a board that filed before can now be refused |
| `tests/smoke.sh` | the cases below |

## Verification

Cases first, red on `main` (inventory rows 31 to 35).

| Case | Before | After |
|---|---|---|
| The three boards in What is wrong, and a `status` kind without `accepted` | Files | Exit 1, board digest unchanged, the message names the kind |
| A founded plan board and discovery board: ticket and record cards | Files | Same bytes in the label lines as today |
| The same: question card | `kind: {type: round, text: Round}` | `kind: {type: "round", text: "Round"}`, same line position, same value |
| A rank or icon changed on the board | Script's copy | The board's |

`lib.sh` changes, so the run is `full`.

Measured on throwaway boards: with `union_labels --strict`, ticket and record labels come out identical. The question card differs by the two quoted strings above. Counsel asked for byte-identical cards and named a miss as a reason to come back: this one is quoting only, in the form `label-card.sh` already writes.

## Done when

The cases pass, the full run is green, no script or template holds a copy of a rank or icon, both discovery boards in this repo still pass the three definitions, and the docs say the refusal.

## Risks

- **Narrowing**: a board that filed before is refused, including one whose `config.labels` cannot be read.
- A discovery board that was given a Decisions lane by hand, without the `record` and `status` kinds, can no longer file a record.
- A discovery board with the `round` kind removed, or built by hand without it, can no longer file a question.
- An existing smoke case on a board that lacks a definition would need it added (not checked: no smoke run).

**Order**: one worker; commit 1 the red cases, commit 2 scripts and templates. Sonnet, standard review. Build after:

- [label-card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) (`fix-label-read`: same `union_labels` path and errors);
- [the piped body](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) (`build-piped-body`) and [stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`fix-side-note`), both in `file-question.sh`.

Not built beside [file-record relations](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/07540d2e-359d-4fe7-8e09-2c7c87068749), [filing input that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) or [comments over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1), which edit the same scripts. `fix-heal-bom`, `fix-restamp` and `fix-utf8` are not needed first.

Back to counsel if a founded board in this repo is refused, or a card from a founded board differs by more than the quoting above.

## Open calls

None.

## Recommendation

Build: a closed kind's values are exactly the ones the board lists.

## Source

[The inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), rows 31 to 35 of its table.
