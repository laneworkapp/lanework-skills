---
schema: 1
kind: card
title: "Move the skills to guide v131"
order: 32768
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-04T16:40:24Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:13:24Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:43:22Z
---
This card moves the skills' guide stamp to v131 and rewords what a marked file draws: the reason becomes the validator, and the remedy for a file on a board becomes the heal.

## What is wrong

The board's guide states v131 and the repo `CLAUDE.md` states `lanework-agent-guide v130`. The guide's diff from v130 is the version line and one hunk under Hard rules: the app reads a file that starts with a byte-order mark, and removes the mark from an `index.md` when it heals the board. Writers still never add one, and the validator still fails a marked file (`byte-order-mark`, validate v6). The schema stays v1.

So these passages now say something false, or give a remedy by hand where the heal does the job. `heal-board.py` has two more, which [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) removes.

| where | says today |
|---|---|
| `lib.sh` `bom_note` | `which the app and the validator refuse: save it as UTF-8 without the mark, then run again` |
| `lib.sh`, the comment above `BOM_AWK` | `no script writes to the file` |
| `heal-descriptors.py` `BOM_SKIP` | the same reason and remedy as `bom_note` |
| `migrate-asks.py` `convert` | `the app refuses the file, fix by hand` |
| `migrate/references/rules.md` | `the app refuses it at load` |
| `lint-stamps.sh` header | `which the app and the validator refuse`, `Fix = save it as UTF-8 without the mark` |
| `lint-ask.sh`, header and `byte-order mark` line | `the app refuses it` |
| `lanework-merge.py`, `MarkedOurs` and the report | `which the app and the validator refuse` |
| `work/references/sweep.md`, Marked file row | `the app refuses it`, `owner fix = save it without the mark` |
| `docs/scripts/work.md`, `lint-stamps.sh` notes | save by hand, `since the app and the validator refuse a marked file` |
| `docs/scripts/heal.md` | the skip line tells you `to save it without the mark` |

## Repro

Measured on a throwaway board holding this board's `.schema/`, with the scripts of `main` at `88fea03f`.

1. `move-card.sh` on a marked card: exit 1, the `bom_note` text above.
2. The validator on it: `FAIL ... byte-order-mark`.
3. The board's v11 healer: `H21 bom-strip`. After `--apply`, the same `move-card.sh` call succeeds.
4. A marked card reached through a symbolic link: `lint-stamps.sh` lists it, the healer prints a `skip` line for the link, and the mark stays.
5. The v10 port on `main` skips a marked card and says to save it without the mark.

## Proposal

- **Reason**: every passage names the validator alone (`which the validator fails`). No guide version is named under `skills/`.
- **Remedy, a file on a board**: heal the board (`lanework/references/writes.md` § Healing), or where the heal leaves the file, save it as UTF-8 without the mark. Every refusal and skip that names the heal carries that clause: `bom_note`, `BOM_SKIP`, the `migrate-asks.py` skip, the `lint-stamps.sh` header, and the passages in `rules.md` and `docs/` that give the remedy. The heal leaves a file behind a link, one whose frontmatter does not parse, and every file while its dry run lists `H13` or `H14` and the owner has not asked for `--apply`. Each message keeps the words `byte-order mark` and the file it names today.
- **Sweep row**: the action becomes heal, as § Healing runs it. A file the heal leaves is reported, and the owner saves it without the mark.
- **Remedy, a file being written**: `write it without one` stays (`lint-ask.sh`, `post-ask.sh`). `lint-ask.sh --board` prints the same line for a posted comment: only its reason changes, and the sweep row covers the repair.
- **Merge driver**: only the reason changes. `save our copy without the mark and commit it, then merge again` stays: a heal in the middle of a conflicted merge has not been shown safe, and the heal never reaches a card in `.trash/`.
- **`lib.sh` comment**: no script writes to a marked file except the heal.
- **Behavior**: unchanged. Same refusals and exit codes, same files skipped, nothing new written.
- **Stamp**: `lanework-agent-guide v131` in `CLAUDE.md`. The heal stamp is [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91)'s.
- **Fixtures**: scanned from `7242b80e` to `88fea03f`. The committed app writes are owner comments and card moves in the shapes already pinned, and one board-file write mixed with a body edit. No lane file was committed. The new lane layout writes are uncommitted: if they are on `main` at build time, replace `lane-rewrite.*.md` and the ids in `tests/merge-case.sh`. Either way, add the v131 note.

## Order

- This card depends on [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91): the heal remedy is only true once `heal-board.py` removes the mark. Unmerged when this card is approved: one branch carries both, its commits first, one full run. Merged by then: branch from `main`.
- No dependency on [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) or [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc). They share `lib.sh`, `docs/scripts/work.md` and `tests/smoke.sh` with this card, so the build starts from `main` after them or rebases.
- One commit for skills, docs, smoke and stamp. A fixture replacement is a second commit.

## Files

- `skills/lanework/scripts/lib.sh`: `bom_note`, and the comment above `BOM_AWK`.
- `skills/heal/scripts/heal-descriptors.py`: `BOM_SKIP`.
- `skills/migrate/scripts/migrate-asks.py`: the skip text in `convert`.
- `skills/migrate/references/rules.md`: the marked-file line gives the validator and the remedy with its fallback.
- `skills/work/scripts/lint-stamps.sh`: header.
- `skills/work/scripts/lint-ask.sh`: header, and the `byte-order mark` line.
- `skills/merge/scripts/lanework-merge.py`: the two reason clauses.
- `skills/work/references/sweep.md`: the Marked file row.
- `docs/scripts/work.md`: the `lint-stamps.sh` note.
- `docs/scripts/heal.md`: the marked-file sentence.
- `docs/scripts/migrate.md`: a marked file is fixed by a heal, and by hand only where the heal leaves it.
- `CLAUDE.md`: the guide stamp.
- `README.md`: § Sizes for `sweep.md` and the migrate `rules.md`, with their totals.
- `tests/smoke.sh`: the cases below.
- `tests/fixtures/migrate/bom/skip`: the new text.
- `tests/fixtures/app-writes/README.md`: the v131 note.
- Only with a lane replacement: `tests/fixtures/app-writes/lane-rewrite.*.md` and `tests/merge-case.sh`.

Read and left alone: `docs/scripts/merge.md`, `docs/skills/migrate.md` and the other `docs/` rows on the mark state behavior only. `writes.md` § Healing gains H21 under the other card.

## Verification

- `grep -rnIE 'app refuses|app and the validator refuse' skills docs` prints one line, in `lanework/references/writes.md`: it is about an unquoted colon and stays.
- No smoke case pins the old remedy text, so the new assertions are what fail before:
  - `bom_refused` also requires `heal the board`. Its callers keep their exit codes and write nothing, in both locales.
  - The marked-lane case for `heal-descriptors.py` requires the same words, and so does `tests/fixtures/migrate/bom/skip`.
  - One new case in `sec_board_writes`, both locales: a writer refuses a marked card, `heal-board.py --apply` runs, the same call succeeds.
- `tests/scope.sh main` names `full`. With the board's v131 files on `main`, the run prints no guide note and no heal note.
- `tests/check-sizes.sh` and `tests/check-refs.sh` pass.

## Done when

- `CLAUDE.md` states `lanework-agent-guide v131`.
- No message, comment, skill or docs page says the app refuses a marked file.
- `lib.sh`, `heal-descriptors.py` and `migrate-asks.py` name the heal, with the hand fix as its fallback, when they refuse or skip a marked file.
- The `app-writes` README has its v131 note.
- The full smoke run passes.

## When

The board's guide on disk is v131, so the wait for an app build is over. Its app-written files (`CLAUDE.md`, `AGENTS.md`, `.schema/HEAL.md`, `.schema/bin/lanework-heal.py`) were still uncommitted when checked: they are owed to `main` as a board write.

## Risks

- A heal repairs the whole board, not one file. Where its dry run lists `H13` or `H14`, § Healing allows `--apply` only on the owner's ask.
- Limit: the heal never follows a link, and the writers still refuse a marked file behind one. That file is fixed only by hand.
- A refusal that says heal is only useful with the v11 port or a v11 board healer: hence the order above.
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) rewrites `sweep.md`, the migrate `rules.md` and the README sizes. Each change here replaces a clause, so whichever lands second rebases.
- This card moves the stamp only. The guide floor stays 130, as ruled on [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14).
- The release that carries the move is a minor bump. No `CHANGELOG.md` entry or version change here.

## Open calls

none

## Recommendation

Build, after or on one branch with [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91): the stamp is a version behind the guide, and the refusals send people to a hand edit the heal now does.

## Source

A note from the shaping of [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91).
