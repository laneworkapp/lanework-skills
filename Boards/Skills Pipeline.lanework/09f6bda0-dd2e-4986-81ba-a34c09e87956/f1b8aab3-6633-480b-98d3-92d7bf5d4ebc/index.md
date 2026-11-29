---
schema: 1
kind: card
title: "Healer: catch up to heal v9, with the stack weight fit"
order: 2048
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-28T23:11:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:05:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T03:35:29Z
---
The plugin healer, `skills/lanework/scripts/heal-board.py`, moves from heal version 6 to 9 so it gives the same answers as the app: it gains the three rules the app added since, ending with H20, which fits a lane stack whose weights run above 12 into 1 to 12.

## What the app has now

Read on the app repo `main` on 2026-11-29 (read only). The app session sent the same facts and said the owner asked for the rule to reach this healer.

| heal version | rule | what it repairs |
|---|---|---|
| 7 | H18 filter-days | a lane `filter` date clause with the retired `value` duration becomes whole `days` (`Nd` → N, `Nw` → 7 × N, `Nm` or `Nh` → 1); both keys, or no whole-day reading → skip |
| 8 | H19 filter-attachments | an attachments clause loses its retired `op` and gets a boolean `value`; other `op` forms → skip |
| 9 | H20 stack-weights | every lane of a stack holding a weight above 12 gets the fit: whole numbers 1 to 12, the smallest set within 2 percent of every share, else the closest |

- The app healer is `Schema/1/bin/lanework-heal.py` (1906 lines, line 2 `# lanework-heal v9`), its catalog `Schema/1/HEAL.md` (catalog v9). They are the authority; this card restates nothing they say.
- H18 and H19 are one per-lane function, about 65 lines. H20 is about 320 lines and is the first rule that reads several files: it runs last, over every lane as the other rules left it.
- The app carries per-rule fixtures: `Schema/1/heal-fixtures/H18/` (4 cases), `H19/` (4), `H20/` (10), each a `before.lanework`, an `after.lanework` and an `expect.json` naming repairs and skips. `Fixtures/stack-weight-fit.json` holds 92 fit cases (110, 90 → 5, 4; 86, 114, 100 → 4, 6, 5; 13, 1 → 10, 1).
- This board ships healer v9 since 2026-11-29 (the app rewrote it), so the side-by-side smoke cases run against v9 once the port is at v9.

## Scope

| file | change |
|---|---|
| `skills/lanework/scripts/heal-board.py` | Port H18, H19 and H20 from the app healer at v9, function for function where the two files already share names. New: the `lane` role in the file walk, the board-level pass after every file, `Doc.last`, the stack constants, the rule list in the docstring. `HEAL_VERSION = 9`. Output lines keep the form `<file>: Hnn <code> <what>`. |
| `tests/fixtures/heal/` (new) | The 18 app fixture cases and `stack-weight-fit.json`, copied byte for byte from the app repo `main`, with a `README.md` naming the source paths and commit, as `tests/fixtures/app-writes/` does. |
| `tests/smoke.sh` | In `heal_board`: for each fixture case, a dry run lists exactly the repairs and skips in `expect.json`, `--apply` on a copy of `before.lanework` leaves a tree equal to `after.lanework`, and a second `--apply` changes nothing. The 92 fit cases run against the port fit function. The side-by-side cases stay as they are. |
| `CLAUDE.md` (repo) | The heal stamp: `lanework-heal v9`. |
| `skills/lanework/references/writes.md` | Only if its Healing section names rules or a count that is now wrong. |
| `README.md` | Sizes rows, if a reference file changed. |

Not touched: the `heal` skill and its descriptor script, the guide stamp (v122 stays unless the guide itself has moved), any board in this repo, the schema, and the reference text on lane filters, list lanes and stack weights (its own card).

## Decided here, not asked

- **All three rules, one card.** The heal version is one number and smoke fails when it differs from the stamp. Version 9 without H18 and H19 would claim rules the port lacks.
- **The app fixtures are the test, not a rewritten table.** They are what the app healer is held to, so the same files hold the port. They are synthetic boards with made-up ids.
- **The side-by-side run keeps its rule**: it runs only when a board healer is at the port version. This board is at v9, so the existing side-by-side cases run again once the port is at v9; until then smoke skips them with its note.
- **A later port wins over an older board copy**, as `heal-board.py` already rules. A board whose own healer is at v6 gets H18 to H20 from the plugin.
- **A hand port, not a vendored copy.** Unchanged from the owner ruling that the skill has its own full healer.

## Risks

- H20 rewrites lane files on boards that use lane stacking, which is still an experiment in the app. It only acts when a weight is above 12, and `--apply` is never run unasked.
- Number spellings Python and the app may read differently (octal, hex, underscores) were not verified on the app side. The port follows the app Python, so the two Python healers agree; a difference from the app Swift reader would be an app matter.
- The app fixtures now live in a public repo. They hold no real board content.
- The fixtures go stale when the app moves on. The README names the commit, and the existing drift note in smoke still fires on a newer board healer.

## Verified by

- `tests/smoke.sh` passing, with the new cases shown failing against the unchanged v6 port.
- The 18 fixture cases and the 92 fit cases, each named in the evidence with its result.
- The port and the app healer at v9 (exported from the app repo with `git show`, run on copies of the fixture boards only) giving the same dry-run lines and the same trees on all 18 cases.
- A v6 board run through the port: every existing side-by-side case unchanged.

## Done when

- `heal-board.py` reports `HEAL_VERSION` 9 and the repo `CLAUDE.md` stamp says `lanework-heal v9`.
- Each of the 18 fixture cases heals to its `after.lanework`, lists exactly its `expect.json` repairs and skips, and a second run changes nothing.
- The 92 fit cases pass.
- The port and the app healer agree on all 18 cases.
- `tests/smoke.sh` passes.
