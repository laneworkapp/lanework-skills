---
schema: 1
kind: comment
created:  {at: 2026-12-06T03:25:40Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T03:25:40Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built on `fix-label-read`: all 15 new label-card cases fail before and pass after; 158 cases pass over the seven sections `lib.sh` touches.**

- **FAIL-BEFORE** (merge-base `88fea03f`, `board_writes`): 15 of 15 shapes exit 1 with a Python traceback ending in the card's own exception (`ParseError`, `UnicodeDecodeError`, `ValueError`, `UnicodeEncodeError`) or the staged temp path (`labels: nope`). Attached: [fail-before-board_writes.txt](attachments/0606ac6a-421f-4497-930e-ce2b53c35719/blob.txt).
- **PASS-AFTER** (head `f6e793fa`, rebased on main, only `Boards/` had moved): `static, label_kinds, compact_form, filing_defaults, board_writes, lease, signature`, 158 passed, 0 failed. Attached: [pass-after-seven-sections.txt](attachments/8cfb98d5-c90c-4016-a14a-ce9046cc6acf/blob.txt).
- **Cases**: 13 unreadable shapes, `labels` not a list, a lone surrogate at the write: exit 1, two stderr lines (the card's path with the reason, then `label-card.sh: nothing written`), no `Traceback`, no staged path, card byte for byte. A readable card on the same board is still labelled.
- **Change**: `union_labels --card <path>` guards both reads and the staged write for `OSError`, `ParseError` and `ValueError`; without the flag nothing changes (checked: a bare call still prints the traceback). `label-card.sh` passes `--card "$F"`; header, `docs/scripts/work.md`, `docs/scripts/lanework.md` updated.
- **Accepted limitation, found past the guards** ([probe-other-shapes.txt](attachments/0dda97d5-3268-40f5-bfdd-a1d268f84eba/blob.txt)): a `labels` value nested about 3000 levels deep still ends in `RecursionError` at the same labels parse. Not caught: the card names three types and no bare `except`.
- **Accepted limitation**: a card file with no read permission prints `grep` and `cp` errors naming the card, then `unreadable card: No such file or directory`. The `cp` failure sits inside an `&&` list, so `set -e` does not stop it. No traceback; left as is.
- **Not run**: `braces` and the full run, which are the lead's.
- **Attached**: the three files above.
