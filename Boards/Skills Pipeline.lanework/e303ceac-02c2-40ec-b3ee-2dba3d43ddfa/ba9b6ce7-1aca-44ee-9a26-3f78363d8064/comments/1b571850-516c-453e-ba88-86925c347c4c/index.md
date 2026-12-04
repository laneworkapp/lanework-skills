---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:18:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:18:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a labels write re-stamps and folds the card's list and carries no other key out, merged to main as `9b89f0cc` (reviewed as `467abd81`, the same change before clean rebases).**

- **What changed**: `skills/lanework/scripts/lib.sh`, `skills/work/scripts/label-card.sh`, `skills/lanework/references/writes.md`, README sizes; cases in `tests/smoke.sh` `sec_board_writes`.
- **Fail-before**: on the earlier script `board_writes` stopped at "label-card on the repro card (rc 0)" after 10 ok. After: `board_writes` 31, `filing_defaults` 8 and `label_kinds` 25 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064/bc55fb1f-6bd6-4728-a9c5-6826d687622b), APPROVE).
- **Gate**: full smoke on `db055ef2`, the head of the three stacked cards, six groups in parallel: five exit 0 (77, 130, 104, 68 and 18 passed) and the sixth stopped in `versions` on one header comment in `post-ask.sh`. After that comment was reworded (`d098be72`, delta-approved), the sixth group ran alone on `d098be72`: exit 0, 161 passed, 0 `not ok` (558 in all). Main had moved only by board commits, so the stack was rebased and merged with no difference outside `Boards/`.
- **Left open**: a comment line inside a block `labels` list is dropped on write, and a case-only match adds nothing; both older than this change, filed as [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f).
