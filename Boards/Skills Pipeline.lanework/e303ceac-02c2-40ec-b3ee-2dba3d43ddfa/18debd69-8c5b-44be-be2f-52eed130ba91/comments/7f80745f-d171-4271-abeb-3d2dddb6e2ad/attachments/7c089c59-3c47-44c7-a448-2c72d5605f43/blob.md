# Review walk: fix-heal-bom at 9d809aa8

- **Context**: read the card body, the whole thread (31 comments), the counsel record `f5bdfb76`, the CHECK records `bfb4c0bf` and `fd256846`, the plan `c8df7fac` and the fixer's evidence `8cbe7e79` with its five attachments. The counsel rulings bind: this card goes in separately and before `80540138`, and the out-of-scope refusal wording (`lib.sh` `bom_note`, `sweep.md`, `heal-descriptors.py`, migrate, merge, the lints) stays out. The linked context is real.
  - Counsel step 1 (commit the app-written v11 board files) was done in `b88d88c3` on main. The branch's merge-base `88fea03f` comes before it. The fixer's record calls those files uncommitted on main, which is out of date (note 1).
- **Diff from the merge-base**: base `88fea03f`, 2 commits (`3cd4ab1b` red tests, `9d809aa8` fix). Files: `heal-board.py` (+18/-25), `tests/smoke.sh` (+116/-47 in red, 3 lines changed in the fix), `docs/scripts/lanework.md`, `writes.md`, `README.md` sizes, `CLAUDE.md` stamp.
- **Correctness vs done-when**:
  - The board's v11 healer (main, `b88d88c3`) and the port at head have no diff hunk anywhere in `Doc.__init__`, `Doc.text`, `heal_stacks` or `heal_file`. The port's diff against the healer shrank from 491 to 466 lines, and the removed lines are the BOM ones. The v10-to-v11 healer diff has three hunks, and the port gained the same three.
  - `grep -c 'BOM_SKIP\|restamp names who healed' heal-board.py` gives 0. `HEAL_VERSION = 11` matches the `CLAUDE.md` stamp. `check-sizes.sh`: 67 rows, 0 wrong. `check-refs.sh`: 321, 0 missing. `bash -n tests/smoke.sh` passes. `scope.sh main` gives `full`.
  - The `--apply` message is word for word the board healer's (`the record names who healed`); only the script name differs, as before. `heal-descriptors.py` still says `restamp`, which is right there because that script does restamp.
  - Docs: the H21 row, the Reads row and the Output row in `docs/scripts/lanework.md`, plus the `lib.sh` sentence. `writes.md` § Healing gains H21. No other doc page lists the heal rules. The out-of-scope wording is untouched.
- **Project conduct**: board writes are kept apart from skill commits. Plain messages. No `__pycache__` under `skills/`. No "assume Y" shapes.
- **Both paths**: each path of a marked file was checked side by side (the own-run table below): healable, unparseable, not UTF-8, no frontmatter, a double mark, a mark only, a mark in the body, through a symlinked `index.md`, in `.trash`, in comment trash, in a comment, under a linked `comments` folder with a dropping repair, a board with a retired roster (skip beside H21), a title skip beside H21, and a stack held by a lane with `stack` written twice. Writers path:
  - `lease.sh` checks `has_bom` on its read copy before the awk rewrite and `compact_fm`.
  - `label-card.sh` calls `bom_free` before staging.
  - `file-card.sh`, `file-ticket.sh`, `file-record.sh`, `file-question.sh` and `found-board.sh` render their staged file themselves from templates, and no file under `skills/` starts with a mark.
  - `union_lane_defaults` and the `lib.sh:588` and `lib.sh:924` loads only read.
  - `read-board.sh` reads and strips the mark itself.
  - No script imports `drop_bom`, `BOM` or `BOM_SKIP` from `heal-board.py`. `heal-descriptors.py` and `lanework-merge.py` have their own copies.
  - Own run on a marked card at head: `lease.sh stake` refused, `label-card.sh` refused with exit 1, card unchanged after both. Direct `compact_fm` on a marked staged file that needs a relayout: `88fea03f` keeps `efbbbf`, head writes `2d2d2d` (note 2; no caller reaches it).
- **Fail-before**: OWN RUN, by direct script (the harness below with the port at `88fea03f`). It differs from v11 on bare, crlf, drafts, link, nonutf (position 38 against 35), roster, stack2, titleskip and unparse, each with the card's observable (the `starts with a UTF-8 byte-order mark` skip, or a position 3 off). The smoke cases themselves were read, not run, because of the queue on the smoke lock. The fixer's attachments show the red run failing on the mark-skip observable.
- **Test adequacy**: the cases are in `sec_heal_board` beside the H20 and link cases, and use the same helpers (`heal_pair`, `hboard`, `hpcard`, `bomify`, `hfail`). Each runs in both `BOM_LOCALES`. Only the three old mark cases were removed, as the card says.
  - The three corrected assertions in `9d809aa8`:
    - (a) `modified: {at: …}` with no `by`: the seed replaces the stamp with a bare timestamp, and the guide says a missing `by` stays missing. The v11 healer writes the same (the crlf case: files the same).
    - (b) `type: "priority"` anywhere in the card rather than on a one-line `labels:`: a long list comes back as a block. This is weaker on its own, but `heal_pair` diffs the whole tree against the board's healer when `PAIR` is set.
    - (c) `sum()` (`tests/smoke.sh:94`) hashes `find` output with absolute paths, so two folders can never be equal. The old comparison was a test bug, and the new one checks against the board copy's own seed.
  - `mark-bad` keeps its own comparison (not `heal_pair`) for the non-UTF-8 `sed` reason. That is sound.
- **Blast radius**: matches the card's Files list exactly. No other file changed.
- **Population**: 15 of 15 cases the same at head. 9 of 15 differ at base; the other 6 (nofm, double, onlymark, body, symidx, trash) were already the same at base, because neither healer strips there.

**Hypotheses**, written after reading the card and the diff, before the fixer's attachments. 1 of 8 held.

1. `heal_file` or `heal_stacks` in the port diverges from v11 → refuted: no diff hunks in those functions.
2. Another script imports `drop_bom`, `BOM` or `BOM_SKIP` from `heal-board.py` → refuted (grep).
3. A `lib.sh` caller now writes a marked file without its mark → refuted for every caller. The library behaviour did change (note 2).
4. A marked card whose dropping repair cannot post a record (linked `comments`) loses its mark while the repair is skipped → refuted: both healers leave the whole file, with no H21 line.
5. A mark in `.trash`, in comment trash, behind a symlinked `index.md` or in an attachment's blob gets stripped → refuted in both.
6. The non-UTF-8 position differs → refuted: 35 in both.
7. A corrected assertion hides a real difference → refuted (Test adequacy).
8. The side-by-side cases do not actually run where the full run will happen → held on the branch as it stands: the board's healer there is v10 (`PAIR` off, `older than` note). Fixed by merging main (`b88d88c3`) before the run (note 1).

## Own run

The harness is attached as `diffrun.sh`. Each case is seeded once and copied twice. On each copy it runs the dry run, `--apply --name rev --model test` and a second dry run, with the port (`--ignore-board-copy`) and with this board's v11 healer. It compares the lines, every file except heal records (stamp spacing normalized, as `heal_tree` does), the per-card record counts, which files are still marked, and the non-`.md` bytes. Output after: `parity-head.txt`. Output at `88fea03f`: `parity-base.txt`.
