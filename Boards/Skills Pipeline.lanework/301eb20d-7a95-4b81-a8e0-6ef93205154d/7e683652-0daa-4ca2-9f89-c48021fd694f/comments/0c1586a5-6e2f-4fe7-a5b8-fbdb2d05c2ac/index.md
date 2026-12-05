---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:47:04Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:47:04Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Body rewritten as a proposal following the counsel record; no open call, recommendation Build.**

- **Checked**: both defects reproduced on a scratch board; a column-0 comment inside the list is lost too, and a hidden match is skipped for bare strings, string kinds and `value:` entries.
- **Corrected**: `writes.md` already says unreadable entries are kept at the tail; the gap is only that they are re-written, not byte for byte (`007` came back as `7`).
- **Added to files**: `docs/scripts/lanework.md` and the README Sizes rows (`writes.md` changes).
- **Found**: an H09 repair by either healer drops comments inside `labels` with no record. It is outside this card and listed under Risks.
