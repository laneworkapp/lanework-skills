---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:22:57Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:22:57Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The check sits where the counsel record put it and matches `heal_title`'s tuple; no blocking finding, one note.

- **Stance**: adversarial, set because the fixer stated a Phase-1 uncertainty
- **Round**: 1
- **Card**: [heal-descriptors reads a null title as text where heal-board reads null](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc)
- **Branch**: `fix-nulltitle` at `af9f0423`

**Blocking**: none.

**Notes**

1. `skills/heal/scripts/heal-descriptors.py:326 @ af9f0423` "return None if v in (\"~\", \"null\", \"Null\", \"NULL\") else v": a plain title folded over two lines, `title: null` then `  Pointer`, is the text `null Pointer` in YAML and in `heal-board.py` (which folds continuation lines and prints no skip for it). `Document.title` reads the first line only, so the lane used to be listed outside the set as `null` and is now dropped without a line. Info output only: the digest is the same at base and head. This is the existing first-line-only limit, which the [first review](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc) also saw; worth a card only if folded lane titles turn up on real boards.

**Checked**: all eight items walked, 1 departs from a clean pass. [The walk](attachments/b4056594-0dde-40c7-a848-e5a4422bb52c/blob.md).

- **Own run**: the branch's `tests/smoke.sh` run against the script at the merge-base, `--only lane_actors`, failed on the new case with the line in the [fixer's evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc): reproduced. At the head, `--only lane_actors` passed 28 of 28.
- **Own probes**: on a throwaway board, `null` then a tab and `# tab`, `~ # c` and `NULL` followed by blanks now read as null; `null#x` stays text, as in YAML. The digest is the same at base and head.
- **Seen, unchanged**: the folded title in Note 1.
- **Hypotheses**: 5 of 6 refuted, 1 held as a note.
