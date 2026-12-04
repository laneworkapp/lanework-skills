---
schema: 1
kind: comment
created:  {at: 2026-12-04T09:04:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T09:04:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: watch now has a rule for an edited board sheet, lane body or guide, merged to main as `58f7e8e6`.**

- **What changed**: `skills/watch/references/events.md` gains item 9 (re-read the changed file, re-run `arm-pass.sh` when the scope changed, stop and release a held card in a lane now out of scope, `.schema/` is no event); `skills/watch/references/arming.md` § Boards points to it; README sizes follow (`events.md` 657, `arming.md` 993, watch total 2,453); one new case in the `watch` smoke section.
- **Fail-before**: at the old base `grep -c "^9\. \*\*Sheet" events.md` = 0, the rule was absent. The new smoke case documents what the watcher already prints, so it passes before and after; the reviewer ran a mutant that stops printing a lane body and the case went red ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463/df6b2870-1a9b-469e-b863-d19110f09f09), APPROVE, round 1, adversarial).
- **Gate**: full smoke on `58f7e8e6` (the branch rebased onto main), six groups all exit 0, 536 passed, 0 `not ok`; `check-sizes` 61 rows, 0 wrong.
- **Left open**: the four review notes are filed as three cards (the fixed 2 s wait in the new case, item 2 against item 9 for an out-of-scope lane, wording gaps in item 9).
