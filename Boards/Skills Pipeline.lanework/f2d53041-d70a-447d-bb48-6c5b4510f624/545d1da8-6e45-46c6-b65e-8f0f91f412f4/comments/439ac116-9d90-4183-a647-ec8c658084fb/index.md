---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:35:26Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:35:26Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: refuse the card on two more tests of the same read in `union_labels`: a key read twice in one mapping, and a plain value YAML cannot hold; built on the unread-line check, and the heal misreads the same lines**

- **Approach**:
  - Refuse as [the dropped-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) does: one line naming the card and the fault, exit 1, nothing written, on every board and for every caller.
  - **Key read twice**: one mapping, block or flow, at any depth of an entry. Seen by watching the reader's own key reads on the loaded module, the means that card already uses. Covers the repeated key and the entry missing its `- `.
  - **Plain value YAML cannot hold**: an unquoted value the reader returned that contains a colon followed by a space or the end, or begins with one of `|` `>` `&` `*` `!` `%` `@` or a backtick. Covers the key indented long, the block scalar, and an anchor, alias or tag, which the reader also takes as text.
  - A block scalar is refused, not read: the board validator refuses it too, and the message says to write the text on one line.
  - Prototyped: every shape caught, 0 of 315 `labels` values in the repo refused, quoted and wrapped controls pass. [Output and prototype](attachments/4e3b5d06-da69-4f51-9f1f-580a6ccaf0b9/blob.txt).
- **Not**:
  - Not an edit to `heal-board.py`, and not a second scan of the text for keys.
  - Not teaching the reader block scalars or anchors.
  - Not `007` read as `7`: documented. Not a blank line inside a wrapped text, read as a space: accepted, named in Risks.
  - Not the heal. Both healers' dry runs re-stamp these cards from the misread value (H13), on a board with a validator too. That widens [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534) from a line not read to a line misread; its shaper carries it.
- **Split and order**: one worker. After the dropped-label card lands, or on its branch: same lines, same wrapping, same message path, so also after [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70). Never beside [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). [The restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) open at the same time: one landing branch. No dependency on the byte-order mark, bare stderr or non-UTF-8 fixes. Files: `skills/lanework/scripts/lib.sh`, the `label-card.sh` header, `docs/scripts/work.md`, `docs/scripts/lanework.md`, `tests/smoke.sh`.
- **Tier**: sonnet
- **Review**: adversarial: the path rewrites persisted card data.
- **Verify**:
  - Board with no `.schema`, each shape in the attachment: exit 1, one line with the card's path and the fault, card byte for byte as before. Each exits 0 with text changed today.
  - Still labelled: the same keys in two entries, `kind` first, a quoted text holding `: ` or starting with `>`, a text wrapped over two lines, `a:b`, a timestamp.
  - The dropped-label card's cases and the existing label and filing cases unchanged.
- **Open calls**: none
- **Back if**:
  - A value the board validator passes is refused.
  - The key reads cannot be watched without editing `heal-board.py`.
  - Another shape changes text on a card the validator would pass.
  - The dropped-label card lands with another means than wrapping the reader.
