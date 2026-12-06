---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:33:08Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:33:08Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The proposal is revised against this board's v11 healer: the design holds, the recommendation is Build, and no call is open.**

- **Checked**: against [counsel](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91/f5bdfb76-ddcb-4e40-89b3-32118604096a). The board's healer and `HEAL.md` are byte-identical to the app source's. v11 is v10 plus H21. The parse-failure path, the document set and the absent stack hold read as the body says.
- **Measured**: the repros rerun on throwaway boards, with new ones for comment, attachment and relation files, an unparseable marked file and a marked file that is not UTF-8.
- **Found**: the port decodes before it drops the mark, so its `unreadable:` position differs from v11's by three. The Proposal now reads the file as the healer does.
- **Added**: `docs/scripts/lanework.md` to Files; the `lib.sh` writers that use `Doc.text()` to Risks; smoke cases for the other document kinds, checked by hand where `heal_tree` skips `comments/`; the Done-when line on the two smoke notes.
- **Corrected**: the two cards the old Risks named as Active are Done and changed no `heal-board.py`. The cards that do still change it are linked instead.
- **Linked**: [the guide move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad), separate, this card first.
- **Still owed**: the board's app-written v11 files were uncommitted when checked; CI reads v10 until they are on main.
- **Not run**: no smoke.
