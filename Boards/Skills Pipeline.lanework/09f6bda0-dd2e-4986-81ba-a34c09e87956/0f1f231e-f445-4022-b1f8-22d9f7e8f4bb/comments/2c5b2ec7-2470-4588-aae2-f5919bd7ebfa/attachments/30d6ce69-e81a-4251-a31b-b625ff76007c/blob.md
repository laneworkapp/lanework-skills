# Review walk: 0f1f231e at b58a3c8c

- **Context**: read the card body, all ten thread comments (shape, check, reshape, ruling A, START, plan, closing record), the board guide and sheet, the repo `CLAUDE.md`, and `work/references/reviewer.md`. The linked healer-port card af8b67fd is out of scope, as ruled. There was no LINKED CONTEXT hand-off to check.
- **Diff from the merge-base**: base `4d2d9c2e` (= main), one commit `b58a3c8c`, 41 files, +240/-109. Read every script hunk (`lib.sh` board_tool, `file-card.sh`, `move-card.sh`, `label-card.sh`, `heal-board.py`, `lanework-merge.py`, `release.sh`), every test hunk (`smoke.sh`, `merge-case.sh`, `scenarios/lib.sh`, `scope.sh`), and every text hunk as a word diff. The `README.md` hunks change only word counts.
- **Correctness vs done-when**:
  - Nothing under `skills/` looks only in `.schema/bin/`. The remaining hits are the fallback branches in `lib.sh:839`, `heal-board.py:1977` and `lanework-merge.py:1731`.
  - When both layouts are present, `.bin/` decides: `lexists` or `-e || -L` in lib, heal and merge. `release.sh` uses `-e` only (Note 4).
  - The stamp reads v137, and the paragraph names `.bin/lanework-heal.py` and `.bin/HEAL.md`, as the check asked.
  - The `.agentguide/` header regex matches the app's v137 marker, `<!-- Part of the Lanework agent guide vN:`. `.bin/HEAL.md` carries `lanework-heal-catalog vN`, which the old regex already matches.
- **Text against v137**: read at the app's last revision that stamps 137 (the parent of the first 138 commit), read-only.
  - Checked: the six `.agentguide/` file names; the key table's "more" column (lanes, labels, cards, colors, config); `tools.md` ▸ Finding a board; H13/H14 → ask before `--apply`; exit 2 never a pass; § Attachments: a loose file is not moved; the hard-rules list of app-owned files including `.agentguide/` and `.bin/`; Git: the app files belong in git; the parts answer `- <title>: <label>: <text>`, with an open part having no line.
  - Nothing found that states more than the guide. Two code comments missed (Note 1).
- **Project conduct**: one skill commit with no board writes in it. The leak scan of added lines (`/Users/`, `/home/`, user name, host, email, 8+ hex ids, app file names, app card ids) found nothing. No guide source was copied in. The `.agentguide/` header phrase is the on-board marker every board carries.
- **Both paths**: the old layout keeps its smoke cases, and the new layout has new ones. Both-present is covered for the card scripts, heal, release and merge. Not covered: a present-but-unreadable `.bin/` validator (Note 2), and modify/delete across layouts (the builder flagged it as an accepted limitation).
- **Fail-before**: OWN RUN with main's scripts on a scratch board holding the real v15 validator, v18 heal and `HEAL.md` from the app's v137 revision in `.bin/`.
  - main `file-card.sh` printed `no .schema/bin/lanework-validate.py on the board; card not validated`, exit 0.
  - main `heal-board.py` healed with its own rules instead of deferring.
  - The branch validated, and `heal-board.py` exited 2 naming `.bin/lanework-heal.py` at v18.
  - REASONED for release and merge: the old code reads only `.schema/bin/`. The fixer's before-run reports these red.
- **Own run, after**: on the same scratch board with the real v15 validator in `.bin/`:
  - file, label and move: valid → exit 0 with no note.
  - A card with `title: [a, b]`: move-card and label-card exit 1, nothing written.
  - The linters and `read-board.sh` ignore `.bin/` and `.agentguide/`.
  - Smoke `--only heal_board,board_writes,release_gate,merge,versions`: result in the comment.
- **Test adequacy**: new cases sit beside their neighbours (the which-copy block, the label-card validator block, the release-warn block, a merge-case mode).
  - The smoke `new_layout` and merge-case `newlayout` put a stand-in in `.bin/` that runs the borrowed old validator with `--schema`. So no test runs a real `.bin/`-native validator through its default schema lookup. My own run covered that for the card scripts.
  - The merge driver against the real validator was not run: a git command in the scratch repo was refused by the worktree guard and left undone.
- **Blast radius**: matches the Files table. Two extra files: `heal-descriptors.py` (a docstring) and `found-board.sh` (a header). No unexplained churn.
- **Population**: the builder's counts carry totals (410 passed over 21 sections; 220 over 14; check-refs 340/0; check-sizes 70/0). `scope.sh main` says `full`, which was not run (the builder flagged it).

**Hypotheses**, written before reading the reports. 2 of 6 held, both as notes.

1. An unreadable `.bin/` validator gives a misleading verdict. Held, but the behaviour predates this branch: exit 1 "fails the board's validator", and file-card leaves the card in place (Note 2).
2. `heal-board.py` keeps reading the version from `.schema/bin/`. Refuted.
3. The merge `version_of` misses `.agentguide/` or `HEAL.md`. Refuted.
4. `release.sh` reads `.bin/` in the working tree but not in HEAD. Refuted (`git cat-file -e`).
5. The text cites guide sections that moved. Held for two `lib.sh` comments (Note 1).
6. Private data leaked. Refuted.
