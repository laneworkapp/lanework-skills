---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:25:33Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:25:33Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: 
  - **Proposal, Verification, Done when, Risks (the write)**: the `\ud800` traceback comes into scope. The third "Back if" is met and this is its answer: with `--card`, the write of the staged file is guarded like the two reads and dies in one line that names the card and the reason. The card stays refused and unchanged; only the message changes. Verification gains that case (exit 1, no `Traceback`, the card's path, the card byte for byte as before). Done when covers it. The first Risks bullet goes.
  - **Title and labels**: the title becomes "label-card prints a traceback for a card it cannot read or write". The card gains the `lanework` Skill label beside `work`, since the fix is in `skills/lanework/scripts/lib.sh`.
  - **Risks (filing scripts)**: the two side findings are filed as their own cards in Issues, neither folded in here: `file-card.sh` with a non-UTF-8 title and a label prints a traceback; on a board with no validator a `labels` block with one short-indented entry is rewritten without that entry, exit 0. The second loses an entry silently and is the graver of the two. The third Risks bullet links the first card once it exists.
  - **Stands as written, no change**: the `--card` flag and guarding only when it is passed (it keeps the filing scripts as they are, the first "Back if"); `ValueError` among the caught types; `docs/scripts/lanework.md` in Files; the `labels is not a list` line naming the card; the branch point; the batch note; Open calls: none.
