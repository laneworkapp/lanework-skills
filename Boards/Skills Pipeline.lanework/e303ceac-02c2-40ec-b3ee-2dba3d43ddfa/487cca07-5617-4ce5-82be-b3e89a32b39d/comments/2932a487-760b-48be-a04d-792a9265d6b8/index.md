---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:59:39Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:59:39Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Fixed the `headers` regression: move-card.sh refuses a card with no frontmatter before validating it as read.**

- **Cause**: the validate-as-read step ran ahead of the older first-line check, so a card with no frontmatter got the validator's message, not "no frontmatter; nothing written". Exit code, no comment and no move were still right.
- **Fix**: the same first-line check now precedes the validator run; the headers case is unedited. `label-card.sh` needs no change: `union_labels` refuses such a card first, with the same message as before the card's change (measured by hand), so no new case.
- **Evidence**: FAIL-BEFORE `--only headers` on a141b757: red, stop line "move-card --comment on a card with no frontmatter (rc 1): want exit 1 and no comment left". After: `headers` 3 passed, `board_writes` 28, `start_card` 18, `label_kinds` 25. Raw: `fail-before-3.txt`, `after3-*.txt` in the build dir. Measured.
