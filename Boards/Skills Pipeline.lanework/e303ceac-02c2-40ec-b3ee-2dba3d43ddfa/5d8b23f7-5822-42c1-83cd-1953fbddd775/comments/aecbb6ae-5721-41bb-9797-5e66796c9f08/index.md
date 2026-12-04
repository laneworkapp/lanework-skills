---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:21:00Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:21:00Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: a `retired` merge-case mode first, red on the unchanged pass, then the side comparison in the validate step.**

- **Test first**: `tests/merge-case.sh <dir> retired`, its own scratch repo per sub-case: the repro (`author`, `iconColor`, bare `icon` on an untouched card, a both-sides edit on another), the key on the card both sides edited, the key on a card one side moved, a rebase of the same history, and the positive control (a stand-in validator adding one `DEPRECATED` line for the working-tree board only). FAIL-BEFORE recorded against the merge-base.
- **Fix**: in `resolve`'s validate step, read `DEPRECATED ` lines, not a substring. Only when the after-run has one: `git archive` the board at `HEAD` and the operation's other head into a temp folder, run the same validator, key each line by its board-relative document (a card's lane and trash segments dropped) plus its text from `deprecated at` on, `/<digits>` read as `/N`, compared as a multiset against each side.
- **Report**: only pre-existing lines → `validates (N documents); K retired keys were already on it, left as written (heal-board.py folds them)`, exit 0. A new line → `FAILS validation`, exit 1, output on stderr.
- **Docs**: the docstring's `resolve exit 1` line; `rules.md` line 11 and the Pass bullet; README Sizes row for `references/rules.md`.
- **Smoke**: one line in `sec_merge`.
