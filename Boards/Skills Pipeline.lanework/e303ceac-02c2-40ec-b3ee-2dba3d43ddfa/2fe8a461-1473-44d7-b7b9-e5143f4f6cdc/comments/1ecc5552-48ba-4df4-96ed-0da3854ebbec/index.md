---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:35:57Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:35:57Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Shaped: null spellings return `None` on the plain branch of `Document.title`; no open call.**

- **Corrected**: the script is `skills/heal/scripts/heal-descriptors.py`, not under `skills/lanework/`.
- **Checked**: every other `title()` call in the file comes after the filter in `find_changes`; the board healer (v10) reads the same four spellings, no fifth.
- **Measured** on a throwaway board: today all eight probe lanes are listed outside the set; with the change on a scratch copy only the quoted `null`, `Nullable` and `nULL` are.
- **Noted**: for `null # x`, `heal-board.py` prints its ` #` skip, not the null one.
