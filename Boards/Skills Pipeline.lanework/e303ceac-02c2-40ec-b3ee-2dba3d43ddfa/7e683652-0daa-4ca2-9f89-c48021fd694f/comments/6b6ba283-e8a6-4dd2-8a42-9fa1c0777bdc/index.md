---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:19:20Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:19:20Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built: `union_labels` keeps the list's comments and refuses an add that only an unreadable entry matches; `board_writes` and `start_card` green. Commit `face3ebf` on `fix-labels`.**

- **Red before** (card 1's commit, `union_labels` as at the merge-base, measured): five comments lost from a block list; six refusal cases exited 0.
- **Found red too**: a flow list over several lines with comments exited 1 with the card unchanged. It now parses, because comments are taken out before the read.
- **Green before and after**: a comment on a one-line list's `labels:` line, a readable entry beside a hidden one, a lane default meeting a hidden match, the healed card.
- **Green after** (measured): `--only board_writes,start_card`, 54 passed.
- **Block form**: a list long enough for the block form keeps its line comment on `labels:`.
- **Column-0 comment after the last entry**: stays where it is; it was never lost.
- **Healers** (measured): the board's heal v10 and `heal-board.py` both find 0 repairs on a commented list. `heal-board.py` is not touched.
- **Re-written wording** (measured on plain entries): key order kept, one line, strings quoted, `007` to `7`.
- **Not run**: the full smoke, and the other sections that reach `union_labels` (`filing_defaults`, `label_kinds`, `discovery`, `plan`, `compact_form`). A wider run was stopped for machine load after `static` and part of `founding`.
