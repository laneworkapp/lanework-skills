---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:48:26Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:48:26Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence** (all measured)

- FAIL-BEFORE at db055ef2 plus the new case: `smoke.sh --only post_comment` stops at the new case, "post-ask --for kim --for kim on a v100 board: want one handle written, not a list (rc 1)", with the refusal line on stderr. Cases 1 to 11 ok. Raw: before.txt in the build dir.
- PASS-AFTER at 7e62cb7e: `--only post_comment` 15 passed, 0 failed (new case is 12). It covers `kim kim` and `kim Kim` on v100 and v130 (exit 0, `waiting: {for: kim, ...}`, ask key `for: kim` on v130), `anyone anyone` on v130 (one anyone), `kim lee Kim` on v130 (`[kim, lee]`); the existing cases still hold `kim lee` refused on v100 and written as a list at v105 and later. Raw: after.txt.
- Not run: full smoke (the lead's gate). No Markdown under skills/ changed, so no README Sizes change.
