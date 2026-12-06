---
schema: 1
kind: card
title: "Move heal-board to heal v11: strip a leading byte-order mark"
order: 14336
labels: [{text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-06T02:19:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:49:23Z
---
This card moves `heal-board.py` to heal v11: a leading byte-order mark on an `index.md` is read past and removed under rule H21 `bom-strip`, as this board's healer now does, and one wrong word in its `--apply` error is fixed.

## What is wrong

This board's healer, `.schema/bin/lanework-heal.py`, states heal v11, and the port states v10. Until the port moves, `tests/smoke.sh` takes its `ahead of heal-board.py's` branch and skips every side-by-side heal case wherever the v11 healer is the one it reads.

v11 is v10 plus H21 and nothing else. Besides the version line, the healer changed in three places: the rule's row in the docstring; `Doc`, which reads past the three mark bytes, keeps a `bom` flag, and has `text()` leave the mark off; and `heal_file`, which notes `H21 bom-strip leading byte-order mark removed` ahead of `heal_title` and counts the file as changed. `.schema/HEAL.md` § H21 and § Order say the same: H21 runs first, and it reaches every `index.md` the heal walks (board, lane, card, comment, attachment, relation), never an attachment's own file.

- A marked file whose frontmatter does not parse is a skip like any other. `heal_file` takes `mark` before the H21 note, and a rule's `ParseError` deletes the repairs from `mark` on, so the H21 line goes too: `frontmatter does not parse (...): left as written`. A file `Doc` cannot read is `unreadable: ...` and gets no H21 line.
- `heal_stacks` has no hold for a marked lane.

The port, at v10, also reads through the mark, but it never heals the marked file. `heal_file` gives the `BOM_SKIP` line (`starts with a UTF-8 byte-order mark, which the app and the validator refuse ... left as written`). `Doc.text()` puts the mark back. `heal_stacks` leaves a whole stack as written when its fit would change a marked lane's weight (the `doc.bom` branch). Its cross-file reads (`config_of`, `used_root_kinds`, the lanes H20 fits) already match v11, and `documents` walks the same set of files.

The port also decodes the whole file before it drops the mark (`drop_bom(raw.decode("utf-8"))`), where the healer decodes from the fourth byte. On a marked file that is not UTF-8, the two `unreadable:` lines therefore name positions three apart.

Also, `--apply` without `--model` still prints `the restamp names who healed`. A heal never restamps. The board's healer says `the record names who healed`.

## Repro

Measured on 2026-12-05 on throwaway boards from `mktemp -d`, the port beside this board's v11 healer, both with `--ignore-board-copy`. The board's healer is byte-identical to the script healer in the app's source, and its `HEAL.md` to the catalog there.

1. A marked card with bare stamps. v11 prints `H21 bom-strip` and two `H02 bare-stamp` lines. The port prints one skip line naming the mark and `0 repairs in 0 files`.
2. A marked card using root `priority:` beside a block-form board config. Both print `index.md: H06 added-definition`. v11 also prints `H21` and `H11 root-key` on the card, which the port skips.
3. A marked board `index.md` whose definitions re-stamp two cards. Both print the two `H13` lines. v11 also prints `index.md: H21`.
4. A marked comment, relation, and card, comment and lane attachment `index.md`. v11 prints five `H21` lines and the port five skips. An attachment's `blob.txt` that starts with the mark bytes keeps them under v11.
5. A marked card whose frontmatter does not parse. v11 prints `frontmatter does not parse (...)` and no H21 line. The port prints the mark skip.
6. A marked lane outside a stack of 20 and 20: v11 prints `H21` and two `H20` lines. A marked lane inside a stack of 20, 20 and 3: v11 prints `H21` and three `H20` lines, and the port prints no repair and four skips.
7. A marked lane that is not UTF-8: the port says `position 15`, v11 `position 12`.
8. `--apply` without `--model`: `restamp` from the port, `record` from v11.

## Proposal

The port matches heal v11 on a marked file.

- `Doc` reads as the healer's does: `self.bom` from the first three bytes, the decode from the fourth when it is set, and `text()` never writes the mark. `drop_bom`, `BOM` and `BOM_SKIP` then have no user and go.
- `heal_file` drops the BOM skip. `mark` is taken first. Then a marked file gets the note `H21 bom-strip leading byte-order mark removed`, ahead of `heal_title`, and counts as changed, and every other rule runs on it as on any file. A marked lane joins `self.lanes` with its doc like any lane.
- `heal_stacks` loses the `doc.bom` branch. A marked lane in a stack is fitted like the others, and its write carries no mark.
- `HEAL_VERSION` becomes 11. The docstring gains the row `H21 bom-strip` in the rule table, saying that it runs first, and the `Also listed as skip` sentence drops the mark clause.
- `main`: `the restamp names who healed` becomes `the record names who healed`.

Out of scope: the guide stamp, and the other wording that says the app refuses a marked file (`lib.sh` `bom_note`, `lint-stamps.sh`, `lint-ask.sh`, the migrate rules and script, the merge driver, `heal-descriptors.py` `BOM_SKIP`, `work/references/sweep.md`). [Move the skills to guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad) covers that move and stays a separate card, and this one lands first. If that card is approved while this one is unbuilt, the two share one landing branch and one smoke run, with this card's commits first, since both edit the stamp sentence in `CLAUDE.md`, the README sizes and `tests/smoke.sh`. The writing scripts keep refusing a marked file.

## Files

- `skills/lanework/scripts/heal-board.py`: `Doc`, `heal_file`, `heal_stacks`, `drop_bom`, `BOM`, `BOM_SKIP`, `HEAL_VERSION`, the docstring and the `--apply` message, as above.
- `skills/lanework/references/writes.md`: § Healing, the Repairs list ends with H21 (a leading byte-order mark removed; it runs first).
- `docs/scripts/lanework.md`:
  - § `heal-board.py`: an `H21` row in the rules table; the Reads row drops `but never repairs it`; the Output row drops `starting with a byte-order mark` from the skip reasons.
  - § `lib.sh`: `read through but never written to by any script` excepts the heal.
- `README.md`: § Sizes, the `references/writes.md` row, the `lanework` total and its summary row, set to `wc -w` (`tests/check-sizes.sh`).
- `CLAUDE.md`: the heal stamp becomes `lanework-heal v11`.
- `tests/smoke.sh`: the `sec_heal_board` cases below.

## Verification

The cases that touch a marked file or the `--apply` message fail before the change and pass after it.

- The three mark cases now in `sec_heal_board` are rewritten, each in both `BOM_LOCALES`:
  - The marked card with a bare stamp: the dry run prints `H21` and `H02`, `--apply` writes the card without the mark, and a second dry run finds 0 repairs.
  - Done marked beside the 20/20 stack: `H21` on Done and the two `H20` lines.
  - Proposed marked inside the 20/20/3 stack: `H21` on Proposed, the whole stack fitted, Proposed written without the mark, and a second pass finds nothing. The `Approved 1` follow-up goes with the hold it tests.
- New `heal_pair` cases, each seeded with `hboard` and `hpcard`, then `bomify`:
  - a marked card with bare stamps;
  - a marked card using root `priority:` beside a block-form board config;
  - a marked board `index.md` whose definitions re-stamp a card;
  - a marked lane in a stack over 12;
  - a marked comment, attachment and relation `index.md`, with an attachment `blob` that starts with the mark bytes and must be unchanged;
  - a marked card whose frontmatter does not parse, and a marked file that is not UTF-8: no H21 line, nothing written.
- `heal_tree` leaves out `comments/` folders, so the case with a marked comment checks that file and its attachment's `index.md` itself, on both boards when `PAIR` is set. With `PAIR` unset, every case checks the port's own result.
- `heal-board.py --apply` with no `--model` prints `the record names who healed`.
- The healer for the side-by-side cases is this board's own copy. No `SMOKE_BOARD_HEALER` is needed.
- `tests/scope.sh main` names `full` for `heal-board.py`, so the whole suite runs.

## Done when

- The repros give the same dry-run lines, files and records from the port and from this board's healer.
- `grep -c 'BOM_SKIP\|restamp names who healed' skills/lanework/scripts/heal-board.py` prints 0, and `HEAL_VERSION = 11` matches `lanework-heal v11` in `CLAUDE.md` (smoke checks this).
- `writes.md` and `docs/scripts/lanework.md` name H21, and `tests/check-sizes.sh` passes.
- The full smoke run passes, with the smoke cases above in both locales.
- On this checkout, with no `SMOKE_BOARD_HEALER` set, smoke prints neither the `older than` nor the `ahead of` note. This needs the board's app-written v11 files committed on main, which is also what CI reads.

## Risks

- A skills release cut before the app release with heal v11 reaches users gives them a v11 port that outranks a board's v10 healer and heals as v10 plus H21.
- A heal now writes a file it used to leave alone: the marked file loses the three mark bytes. H21 drops no fact, so it posts no record.
- `lib.sh` loads this script and writes with `Doc.text()` (`compact_fm`, `union_labels`), which will no longer put a mark back. Read on main: their callers either refuse a marked card first (`lease.sh`, `label-card.sh`) or write a file they rendered themselves, so no write changes. The existing refusal cases in smoke have to stay green.
- Other cards that change `heal-board.py` come after this one: [A heal that rewrites labels drops the comments inside the list](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) and [A heal drops comments inside values it rewrites outside labels](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81), both Approved and waiting on a later heal version, and [A comment inside a multi-line brace value is read as part of a key name](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) also rewrites `writes.md` and the README sizes; whichever lands second rebases.
- The branches `fix-session-name` and `fix-postask-crlf`, unmerged when this was checked, touch neither `heal-board.py` nor `sec_heal_board`. Both edit other parts of `docs/scripts/lanework.md` and `tests/smoke.sh`, so the build starts from main after them or rebases.
- Commit `8a2a76c4` made every Python script read through a mark. That stays, and this card builds on it.

## Open calls

- ~~**Which reader the port follows for a marked file.** The board's script healer refuses it and the app's built-in heal reads through it, so the app's two healers disagree. Options: *Follow* (recommended): the port matches the board's script healer now, as proposed above. *Wait*: the card stays here until the app settles its own two healers, then the port matches the winner.~~ **ruled 2026-12-04: Wait. The card is held in Shaping until the app's two healers agree, then the port matches the winner.**
- **Winner, 2026-12-04**: neither earlier option. Both of the app's healers strip a leading mark under H21 `bom-strip` in heal v11, and this body now follows that.
- ~~**When the port moves to heal v11.** *Board* (recommended): build once this board's own healer states heal v11, so CI checks it side by side. *Now*: build now; until the app release the port outranks every board's v10 healer, and the side-by-side cases run only on a machine that has the v11 healer.~~ **overtaken 2026-12-05: this board's healer is at v11, so the default (Board) is met.**

## Recommendation

Build: heal v11 differs from the port only on a marked file, the board's healer is already there, and the side-by-side heal cases stay off until the port follows.
