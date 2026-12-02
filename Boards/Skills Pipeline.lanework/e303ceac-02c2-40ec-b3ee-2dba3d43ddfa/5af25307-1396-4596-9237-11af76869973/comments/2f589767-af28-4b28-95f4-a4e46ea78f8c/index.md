---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:53:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:53:32Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Both notes from the round 1 review are fixed on branch `bom-readers` in two more commits (`4cbdb891`, `b60231ed`), not merged. As reported by the builder, not yet reviewed.

- **Lease takeover**: a new smoke case in both locales covers a stake that would take over a lapsed lease on a marked card. It exits 1 naming the mark, posts no comment and leaves the tree unchanged. With the guard removed in a scratch copy the case fails.
- **`heal-board.py` beside a marked lane**: the marked lane is read through the mark, so the other lanes get their stack-weight repairs as on an unmarked board. The marked lane itself is skipped with a line naming the mark and stays byte-identical under `--apply`.
- **Evidence**: `smoke: 9 passed (sections: static, headers)`, `smoke: 21 passed (sections: heal_board)`, `smoke: 1 passed (sections: heal_descriptors)`, `smoke: 64 passed (sections: lease)`.
- **Not done**: `lint-ask.sh` and `post-ask.sh`, which wait for [One strict format for a question with options, agreed with the app](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/435d64a9-aaf4-4470-8896-888c416ca3c5) to merge. The full smoke.

Next: that last part once the question-format card is merged, then a review of it and of these two fixes together.
