---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:08:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T02:08:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the Agent lanes bullet counts as present when the sheet already carries its text, whatever the bold label says.**

- **Approach**: `heal-descriptors.py` `check_board` stops asking only whether a line starts with `- **Agent lanes**`. A sheet bullet counts as the permission line when the text after its bold label equals, word for word, the text after the label in the line `compose_permission` builds for this board, or in the full template line. Same normalisation as `says()` uses for lane bodies. Match → no `insert-permission`. The label-prefix test stays as the first check, so a sheet that passes today still passes.
- **Not**: fuzzy or word-overlap matching: a reworded bullet cannot be told from a missing one, so it still gets the insert, shown in the dry run and left out with `--skip "board sheet"`; the docs page says so. Not the `Two human gates` and `Flow` anchors (table rows 44 and 45): renamed anchors belong to [fc183865](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493).
- **Split and order**: one worker, one commit pair (red smoke case, then the fix). Same file as [365d72e3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3) and as an uncommitted `OLD_BODIES` line in the main checkout: land on one landing branch with 365d72e3, after that line is committed. Depends on none of the five fixes in flight; [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) changes `heal-board.py`, not this check.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: new case in the heal-descriptors smoke section: a pipeline board whose bullet is renamed with the template text intact → no `insert-permission`, digest unchanged, second run the same; a board with no such bullet still gets exactly one; a reworded bullet still gets the insert. `docs/scripts/heal.md` updated in the same change.
- **Open calls**: none
- **Back if**: the fix needs to recognise a reworded bullet, or has to touch how the anchors are found.
