---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:58:41Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:58:41Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence: `fm_title` built on `card/fm-title` (`14dd0205` cases, `71045fb4` fix, base `81b413a8`); the card's cases red before, green after.**

- **Fail-before** (measured, base `81b413a8`, cases only): `smoke.sh --only arm_pass` → `smoke: failed in section arm_pass` at the new case: the tabbed card printed `Shaping`, `tab`, `inside` (8 fields), the folded card `long text, folded over`, the card in the tabbed lane `Tab`, `lane` (8 fields); 23 ok before it. `--only lease` → failed at the new case: `folded over` cut, `tab`, `inside` as a sixth field; 29 ok before it. `card_ref` on the fixture at base: `long text, folded over` and `tab<TAB>inside`.
- **Pass-after** (measured, `71045fb4`, each section alone): `arm_pass` 48 passed, `lease` 65 passed, `static` 6, `founding` 16, `cite_as` 10, `discovery` 47, `plan` 19 (the last four hold every `card_ref` caller and the `scalar_text` cases).
- **New cases**: `sec_arm_pass` +3 (7 fields for a tabbed, a folded, a plain card and a card in a lane titled with a tab; `read-board.sh` titles equal `arm-pass.sh`'s for all four; `card_ref` whole). `sec_lease` +1 (5 fields, `folded over two lines`, `tab inside`; the two cards then leave the board). The fixture board validates.
- **Decided**: `lease.sh` header names the title as one line (`fm_title`), as `arm-pass.sh`'s field list does.
- **Left as is** (reasoned): `frontier.sh` `title_of` and `start-card.sh` lane titles still read one line, outside this card's scope.
- **Raw logs**: kept by the lead's build folder (`before-*.log`, `after-*.log`), not pasted.
