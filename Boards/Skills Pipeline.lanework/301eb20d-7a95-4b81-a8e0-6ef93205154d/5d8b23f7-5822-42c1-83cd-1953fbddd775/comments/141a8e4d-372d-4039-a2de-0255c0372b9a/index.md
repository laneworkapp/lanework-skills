---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:09:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T01:09:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: the merge pass fails a whole board on a retired key that was on an untouched card before the merge.**

- **Evidence**: a throwaway repo, a pipeline board with the Skills Pipeline `.schema`, card X carrying `author: owner` in the base (validator: one `DEPRECATED`, `failures 0`), card Y edited on both sides, driver installed, `git merge`, then `merge-board.sh`: `FAILS validation (12 documents)`, exit 1, card X unchanged. Control without the `author:` line: `validates (12 documents)`, exit 0. The key on the card both sides edited: kept as written, exit 1.
- **Evidence**: the cause is `ok = r.returncode == 0 and 'DEPRECATED' not in out` in the validate step of `lanework-merge.py`. The driver runs no validator.
- **Evidence**: `git archive HEAD` and `git archive MERGE_HEAD` of the board, through the same validator, each print the same `author` line. That is the before-set the fix compares with.
- **Decided**: fail only on a validator failure or a `DEPRECATED` line on neither side's commit. Side runs only when the after-run has such a line. Lines keyed by document path without the lane segment, then the text from `deprecated at` on with pointer numbers as `N`, as a multiset: the rule of `deprecated_new` in [487cca07](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d), widened to a board.
- **Decided**: port the comparison into `lanework-merge.py` rather than call `lib.sh`. `install` copies the script into the clone's git dir, so it stays self-contained.
- **Decided**: build after [d9a28770](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d9a28770-839c-405c-ad21-0811e1518a4f), which edits the same two files, and after 487cca07.
- **Rejected**: dropping the `DEPRECATED` test outright. A merge bug that wrote a retired shape would then pass unseen.
- **Rejected**: a before-run on the working tree at the start of the pass. The driver's merged files are already there, so its own writes would count as before.
- **Decided**: accept one limit: an uncommitted edit adding a retired key, carried in as ours, is on neither commit and still fails the pass.
