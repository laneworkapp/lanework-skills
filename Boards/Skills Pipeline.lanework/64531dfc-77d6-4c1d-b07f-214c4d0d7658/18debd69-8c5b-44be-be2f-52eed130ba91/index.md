---
schema: 1
kind: card
title: "heal-board reads through a byte-order mark where the app's healer does not"
order: 14336
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
waiting: {for: anyone, since: 2026-12-04T16:37:33Z, comment: eefdb31b-0b00-4045-8079-30c450e7ca3f}
modified: {at: 2026-12-04T16:37:34Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
This card moves `heal-board.py` to heal v11: a leading byte-order mark on an `index.md` is read past and removed under rule H21 `bom-strip`, as both of the app's healers now do, and one wrong word in its `--apply` error is fixed.

## What is wrong

The app's two healers now agree on a marked file: both strip the mark. Heal v11 is on the app's main branch and not yet in a released build, so this board's own healer is still v10. It adds H21 `bom-strip`, and that rule is its whole change from v10. In its script healer, `Doc` reads past the three mark bytes and keeps a `bom` flag. `heal_file` notes `H21 bom-strip leading byte-order mark removed` before any other rule on that file and counts the file as changed. `text()` never puts the mark back, so `--apply` writes the file without it. The cross-file reads (`config_of`, `used_root_kinds`, the lanes H20 fits) all go through `Doc`, so they read through the mark. A marked file whose frontmatter does not parse is a skip like any other: `unreadable: ...` when `Doc` fails, or `frontmatter does not parse (...): left as written` when a rule fails, and then the H21 line goes with the file's other repairs. An attachment's own file is never touched. The guide moves with it to v131, whose only change is the byte-order-mark line in the hard rules.

The port, at v10, also reads through the mark, but it never heals the marked file. `heal_file` gives the `BOM_SKIP` line (`starts with a UTF-8 byte-order mark, which the app and the validator refuse ... left as written`). `Doc.text()` puts the mark back. `heal_stacks` leaves a whole stack as written when its fit would change a marked lane's weight (the `doc.bom` branch). Its cross-file reads already match v11.

Also, `--apply` without `--model` still prints `the restamp names who healed` on main. A heal never restamps. The board's healer says `the record names who healed`, at both v10 and v11.

## Repro

These run on copies of the app's heal fixtures under `mktemp -d`, with the port (`--ignore-board-copy`) beside the v11 script healer.

1. H21 `mark-and-a-bare-stamp`, a marked card with bare stamps. v11 prints `H21 bom-strip`, then two `H02 bare-stamp` lines. After `--apply` the card has no mark and has mapping stamps, as in the fixture's `after` folder. The port prints one skip line naming the mark and `0 repairs in 0 files`, and the card keeps both the mark and its bare stamps.
2. H06 `priority-added-to-a-block-config-with-one-line-labels`, with the card marked. Both print `index.md: H06 added-definition ...`. v11 also prints `H21` and `H11 root-key` on the card, which the port skips. After `--apply` the card differs and the board `index.md` does not.
3. H13 `restamp-keeps-extras-at-three-levels`, with the board `index.md` marked. Both re-stamp cards 1 and 2 (H13), so they read the definitions the same way. v11 also prints `index.md: H21`, which the port skips. After `--apply` only the board `index.md` differs.

## Proposal

The port matches heal v11 on a marked file.

- `Doc` keeps reading past the mark and keeps `Doc.bom`. `text()` stops putting the mark back.
- `heal_file` drops the BOM skip. The `mark` index is taken first. Then a parsed marked file gets the note `H21 bom-strip leading byte-order mark removed`, ahead of `heal_title`, and counts as changed, and every other rule runs on it as on any file. A rule's `ParseError` still deletes the repairs from `mark` on, so the H21 line goes too. A marked lane joins `self.lanes` with its doc like any lane.
- `heal_stacks` loses the `doc.bom` branch. A marked lane in a stack is fitted like the others, and its H20 write carries no mark.
- `BOM_SKIP` goes.
- `HEAL_VERSION` becomes 11. The docstring gains an `H21 bom-strip` row in the rule table, and the `Also listed as skip` sentence drops the mark clause.
- `main`: `the restamp names who healed` becomes `the record names who healed`.

Out of scope, because it belongs to the guide v131 move: the guide stamp, and the wording that says the app refuses a marked file (`lib.sh` `bom_note`, `lint-stamps.sh`, `lint-ask.sh`, the migrate rules and script, the merge driver, `heal-descriptors.py` `BOM_SKIP`, `work/references/sweep.md`). At v131 the app loads a marked file and the heal strips it, but the board's validator still reports it (`byte-order-mark`). No card on this board covers that move yet, and it arrives with the same app release as heal v11. The writing scripts keep refusing to write a marked file: v131 tells writers never to add the mark and asks nothing more of them.

## Files

- `skills/lanework/scripts/heal-board.py`: `Doc.text()`, `heal_file`, `heal_stacks`, `BOM_SKIP`, `HEAL_VERSION`, the docstring and the `--apply` message, as above.
- `skills/lanework/references/writes.md`: § Healing, the Repairs list ends with H21 (a leading byte-order mark removed).
- `README.md`: § Sizes, the `references/writes.md` row, the `lanework` total and its summary row, set to `wc -w` (`tests/check-sizes.sh`).
- `CLAUDE.md`: the heal stamp becomes `lanework-heal v11`.
- `tests/smoke.sh`: the `sec_heal_board` cases below.

## Verification

All of these fail before the change, because the port prints the BOM skip, and pass after it.

- The marked-card H02 case: in both `BOM_LOCALES`, the dry run prints `H21` and then the `H02` lines for the card. `--apply` writes the card without the mark and with mapping stamps, and a second dry run finds 0 repairs.
- The two H20 cases with a marked lane:
  - Done marked beside the 20/20 stack: `H21` on Done, plus the two H20 repairs.
  - Proposed marked inside the 20/20/3 stack: `H21` on Proposed, the whole stack fitted, and Proposed written without the mark.
  - In both, a second pass finds nothing, in both locales. The `Approved 1` follow-up is removed, because the whole-stack hold it tests goes away.
- New `heal_pair` cases, each seeded with `hboard` and `hpcard` and then `bomify`:
  - a marked card with bare stamps (the shape of the app's H21 fixture);
  - a marked card using root `priority` beside a block-form board config (the H06 shape);
  - a marked board `index.md` whose definitions re-stamp a card (the H13 shape);
  - a marked lane in a stack over 12 (H20).

  With `PAIR` set, the dry runs, files and records must match the board's healer. With `PAIR` unset, each case checks the port's own result.
- `heal-board.py --apply` with no `--model` prints `the record names who healed`.
- Where the v11 healer comes from: the side-by-side cases run only when the board's healer states the port's version (`HEAL_VERSION`). In CI that happens once an app build with heal v11 has opened this board. Before then, a local run sets `SMOKE_BOARD_HEALER` to a copy of the v11 script healer, taken from the app's source or from any board an app build at heal v11 has opened.
- `tests/smoke.sh` passes, with its side-by-side heal cases running (no `older than heal-board.py's` note).

## Done when

- All three repros give the same dry-run lines, files and records from the port and from the v11 script healer.
- `grep -c 'BOM_SKIP\|restamp names who healed' skills/lanework/scripts/heal-board.py` prints 0, and `HEAL_VERSION = 11` matches `lanework-heal v11` in `CLAUDE.md` (smoke checks this).
- `writes.md` names H21, and `tests/check-sizes.sh` passes.
- The smoke cases above pass in both locales, side by side with a v11 healer.

## Risks

- At `HEAL_VERSION` 11 the port outranks every board whose own healer is v10, because the later version wins, so agents heal those boards with the port. The side-by-side cases show the result is v10 plus H21. If this is built before this board's healer reaches v11, CI skips every side-by-side heal case with the `older than` note until it does, not only the byte-order-mark ones. The open call below is about this.
- A heal now writes a file it used to leave alone: the marked file loses the three mark bytes. Nothing else in it changes unless another rule applies. H21 drops no fact, so it posts no record.
- [403b357e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403b357e-6456-4717-890b-4eba2e11832e) and [403c7645](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403c7645-0532-45d0-bc6b-cfcd378104b8), both Active, also touch `heal-board.py`. Their changes are in different functions; whichever lands second rebases.
- Commit `8a2a76c4` made every Python script read through a mark. That stays, and this card builds on it.

## Recommendation

Build: heal v11 differs from the port only on a marked file, which v11 heals and the port leaves as it is, and the port has to match the board's healer.

## Open calls

- ~~**Which reader the port follows for a marked file.** The board's script healer refuses it and the app's built-in heal reads through it, so the app's two healers disagree. Options: *Follow* (recommended): the port matches the board's script healer now, as proposed above. *Wait*: the card stays here until the app settles its own two healers, then the port matches the winner.~~ **ruled 2026-12-04: Wait. The card is held in Shaping until the app's two healers agree, then the port matches the winner.**
- **Winner, 2026-12-04**: neither earlier option. Both of the app's healers strip a leading mark under H21 `bom-strip` in heal v11, and this body now follows that.
- **When the port moves to heal v11.** *Board* (recommended): build once this board's own healer states heal v11, so CI checks it side by side. *Now*: build now; until the app release the port outranks every board's v10 healer, and the side-by-side cases run only on a machine that has the v11 healer.
