---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:53:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:53:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Both repros reproduce, and the fix is for the port to read a marked file as the board's healer does, with no open call.**

**Decided**: `Doc` refuses a file that starts with a byte-order mark. Cross-file reads and H20 then treat it as unreadable. The port keeps its own skip text for the marked file. The `--apply` error says `record`.
**Rejected**: keeping the read-through and documenting it as deliberate, because the board's healer is the reference and the app's loader rejects a marked file too.
**Evidence**: Both healers ran on copies of the app's H06 and H13 fixtures with a BOM added. The H06 board `index.md` and the H13 card 2 differ after `--apply`. A scratch port with only the refusal added matched the board's healer byte for byte on both.
**App-side**: the Swift heal reads through the mark via `String(contentsOf:encoding:)`, unlike its Python heal and its loader.
