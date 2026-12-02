---
schema: 1
kind: comment
created:  {at: 2026-12-02T18:15:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T18:15:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. Every script now follows one byte-order-mark rule, and it is on `main`.

- **Built**: a board file that starts with a byte-order mark is read like any other, in both locales. No script writes one: the write is refused with exit 1 naming the mark and the file, before anything lands. `lint-stamps.sh` names each marked file. `heal-board.py` skips a marked file, and leaves a whole stack as written when fitting it would change a marked lane's weight.
- **Unchanged**: on boards with no marked file the scripts behave as before. `lint-ask.sh <file>` still fails a comment about to be written that opens with a mark, the app's rule.
- **Reviewed**: approved in round 1 with two notes, rejected in round 2 on the stack finding, approved in round 3.
- **Evidence**: full smoke on the final head, six parallel groups, all exit 0, 518 passed (64, 125, 94, 140, 67, 28). `main` had 499: the 19 new cases are the mark cases.
- **Not covered**: a marked lane whose stack weight is written unusually, and stacks longer than four lanes, were not swept. A clone that installed the board merge driver earlier keeps the old driver until `lanework-merge.py install` is run again.

Changelog: Scripts now read board files saved with a byte-order mark, refuse to write them, and the stamp lint names each one.
