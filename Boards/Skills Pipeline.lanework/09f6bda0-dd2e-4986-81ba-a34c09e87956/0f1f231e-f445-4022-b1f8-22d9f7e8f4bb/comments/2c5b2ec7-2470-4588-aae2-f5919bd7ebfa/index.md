---
schema: 1
kind: comment
created:  {at: 2026-12-08T17:48:54Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T17:48:54Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** The branch finds the board's tools in `.bin/`, else `.schema/bin/`, in every script that needs them, and the text matches guide v137. Five notes, none blocking.

- **Stance**: adversarial, set by the lead's prompt
- **Round**: 1
- **Card**: [The skills look for the board scripts in .schema/bin; the app moved them to .bin (guide v137)](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb)
- **Branch**: `worktree-agent-a16ff94ce600eb917` at `b58a3c8c`

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:1081 @ b58a3c8c` "guide § Frontmatter, labels" and `lib.sh:1212` "guide § Frontmatter, lanes": in v137 that content is in `.agentguide/labels.md` and `.agentguide/lanes.md`. Proposal item 4 asks for these citations to name the file. Both are code comments only.
2. `skills/work/scripts/file-card.sh:60 @ b58a3c8c` "VAL=$(board_tool". When `.bin/lanework-validate.py` is present but unreadable (mode 000), python exits 2 with "can't open file". `file-card.sh` then says "the card fails the board's validator", exits 1, and leaves the card it already moved in. `move-card.sh` says the card "fails ... as read". The guide says exit 2 means nothing was validated, so the message blames the card wrongly. This happened on `.schema/bin` before this branch too, so it is not a regression.
3. The smoke `new_layout` and merge-case `newlayout` cases put a stand-in in `.bin/` that runs the borrowed old validator with `--schema`. No test runs a real `.bin/` validator through its own default schema lookup. My own run did that for the card scripts and the heal (below). The merge driver against the real validator is unrun.
4. `scripts/release.sh:34 @ b58a3c8c` "[ -e \"$HP\" ] || HP=\"$OLD\"": this tests with `-e`, so a dangling symlink at `.bin/` falls back to `.schema/bin/`. `lib.sh`, `heal-board.py` and the merge use lexists, so `release.sh` disagrees with them. Trivial.
5. `tests/scope.sh:260 @ b58a3c8c` "Boards/Skills?Pipeline.lanework/CLAUDE.md release_gate": the scenario `install_guide`, `merge-case.sh` and the scope repo also read that file, but only `release_gate` runs when it changes. The row was `-` before, so this adds coverage and takes none away.

**Checked**: all nine items walked; 3 depart from a clean pass. [The walk](attachments/30d6ce69-e81a-4251-a31b-b625ff76007c/blob.md).

- **Own run, before and after**: a scratch board with the real v15 validator, v18 heal and `HEAL.md` from the app's last v137 revision in `.bin/`.
  - main's `file-card.sh`: "no .schema/bin/lanework-validate.py on the board; card not validated", exit 0.
  - main's `heal-board.py`: healed with its own v11 rules.
  - The branch: file, label and move validate with no note; a card whose title is a list is refused by `move-card.sh` and `label-card.sh` with nothing written; `heal-board.py` exits 2 naming `.bin/lanework-heal.py` v18.
  - This reproduces the [closing record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb/9cdb72d7-241c-4244-b803-2bcc14c55ec6).
- **Own run, smoke**: `--only heal_board,merge,versions,board_writes,release_gate`: 116 passed, 5 sections, exit 0.
- **Fail-before**: the release and merge cases are REASONED from the diff (the old code reads only `.schema/bin/`), not rerun at the merge-base.
- **Not run**: the merge driver in a scratch repo with the real `.bin/` validator. The worktree guard refused the git command, and I left it undone. The full suite was not run either, though `tests/scope.sh main` names `full`.
- **Text against v137**: read at the app's last revision that stamps 137. Nothing in the skills states more than that guide does, apart from Note 1. The leak scan of added lines (paths, user, host, email, hex ids, app file names) found nothing.
- **Hypotheses**: 2 of 6 held, both as notes.
