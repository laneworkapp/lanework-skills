---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:01:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:01:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: the ask-key and waiting-list version gates are refusals in the writers, merged to main as `f98cc622`.**

- **What changed**: `lib.sh` gains `WAITING_LIST_GUIDE` and `waiting_lists_ok`; `post-comment.sh --ask` and `migrate-asks.py` refuse below the ask-key gate, `post-ask.sh` refuses two or more `--for` below the list gate, each exit 1 with nothing written and one line naming the guide number. Migrate reads the number from `lib.sh`, so it is stamped in one place. Documented in migrate `references/rules.md` § Refusals, its `SKILL.md`, and `work/references/writing.md`.
- **Fail-before**: at the old base `migrate on a v129 board: want exit 1, nothing written, one stderr line naming 129 (rc 0)` and `post-comment --ask on a v129 board: want exit 1 … (rc 0)`; `post-ask.sh --for kim --for bob` on a v104 board exited 0 and wrote the list. After: `post_comment` 13 passed, `migrate` 11 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397/89c50372-22c8-46eb-a8ff-f048209fa7fd), APPROVE, round 1, adversarial).
- **Gate**: full smoke on `c8f68e71`, six groups in parallel: five exit 0; the group holding `merge` stopped once in the no-driver control of `tests/merge-case.sh` (a plain git merge left no conflict marker), a path this change does not touch. That group rerun alone on the same head: exit 0, 150 passed. In all 541 passed, 0 `not ok`; `check-sizes` 61 rows, 0 wrong. Main then moved by board commits only; the rebased head `f98cc622` has an empty non-board diff against `c8f68e71`.
- **Left open**: the review notes are filed as cards (migrate when `lib.sh` cannot be read, the post-ask refusal wording and a repeated `--for` handle).
