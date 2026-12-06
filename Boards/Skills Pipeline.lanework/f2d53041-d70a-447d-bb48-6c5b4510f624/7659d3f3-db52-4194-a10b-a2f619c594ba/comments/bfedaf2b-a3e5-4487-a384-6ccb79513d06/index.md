---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:22:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:22:30Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: refuse the card when the `labels` parse leaves a line unread, inside `union_labels`; reproduced, wider than a short indent, and the heal has the same loss, which goes to its own card**

- **Approach**: 
  - Reproduced on a throwaway board with no validator: exit 0, the entry gone. The cause is in `union_labels` (`skills/lanework/scripts/lib.sh`): it takes the value of `hb.block(...)` and ignores the index the call returns. The parser stops at the first line it cannot place, and every line after it is dropped from the rewrite.
  - The fix is a check there: the parse of the `labels` span must consume every line of it. If not, die in one line that names the card and the first unread line, exit 1, nothing written.
  - Same loss, same cause, all in scope: a list item indented less than the first one (4 then 2, 2 then 1, 2 then 0); a stray line at the items' indent (`junk here`, `foo: bar`); a key of a block-map entry indented short (`   rank: 3` under `  - text: a`). The title and "What is wrong" widen from "short-indented label" to "a `labels` line the reader does not consume".
  - Refuse and never repair: none of these is valid YAML, the board validator fails each one (`unexpected indentation`), and the app does not read the card. This is the same verdict as [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) gives an unreadable card, so the line goes out through the `--card` name that card adds.
  - The check is not tied to the validator. A board with one already refuses these cards at the as-read validation; after the fix the new line comes first on both kinds of board.
  - The check runs for every caller, with or without `--card`. A filing script stages a file it wrote itself, so it never fires there.
- **Not**: 
  - Not a change in `skills/lanework/scripts/heal-board.py` (`block`, `Doc.get`). It is a hand port of the board's healer and must match it.
  - Not a re-indent or a best-guess read of the short line. A guessed entry written back is a second kind of loss.
  - Not "run the validator's parser when the board has none". The check belongs to the read that feeds the rewrite.
  - Not a parse of the whole frontmatter. `label-card.sh` rewrites `labels` and `modified` only; every other key is kept as written.
  - Not the heal's loss in this card. Measured on scratch copies: `heal-board.py --apply` and the board's own `lanework-heal.py` v11 both rewrite the same cards without the entry (H17, H09), exit 0, on a board with a validator too, with no record on the card. That is graver than this card and sits in a file this repo ports from the app. It gets its own card in Issues, Skill `heal`, linked from this body's Risks. Whether the port is fixed ahead of the app's healer is that card's open call, not this one's.
  - Not a lane's `card-defaults` read with the same shape: nothing on disk is lost there. A line in Risks, no work.
- **Split and order**: One worker. Files: `skills/lanework/scripts/lib.sh` (`union_labels` and its comment block), `skills/work/scripts/label-card.sh` (the header's exit-1 causes), `docs/scripts/work.md` and `docs/scripts/lanework.md` (the same cause), `tests/smoke.sh` (cases in `sec_board_writes`). Depends on [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) (`fix-label-read`): it adds `--card` and the one-line death this check uses, in the same lines. Build after it merges, or on its branch. [The restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) edits `label-card.sh` and `lib.sh` in other hunks: one landing branch and one run if both are open. No dependency on the byte-order mark, bare stderr or non-UTF-8 post-ask fixes.
- **Tier**: sonnet
- **Review**: adversarial: the diff is on the path that rewrites persisted card data.
- **Verify**: 
  - On a throwaway board with no `.schema`, `label-card.sh` on each shape above: exit 1, no `Traceback`, one line holds the card's own path and the unread line, no staged temp path, the card byte for byte as before. Each fails before the change (exit 0, entry gone).
  - The same card on a board that carries the validator: exit 1, card unchanged.
  - Still labelled, exit 0, every entry kept: a block list at 2 spaces, one at 4, one at column 0 under `labels:`, block-map entries, a list with comment lines and blank lines, a flow list.
  - The existing filing and label cases pass unchanged.
  - `bash -n` on both scripts; the sections `tests/scope.sh main` names (`lib.sh` is a full-run row).
- **Open calls**: none
- **Back if**: 
  - A well-formed `labels` value the app reads is refused by the check.
  - An existing smoke case changes its output or exit code, a filing script's included.
  - A drop remains that leaves no unread line (the parser consumes the line and loses the entry).
  - The fix cannot be made without editing `heal-board.py`.
