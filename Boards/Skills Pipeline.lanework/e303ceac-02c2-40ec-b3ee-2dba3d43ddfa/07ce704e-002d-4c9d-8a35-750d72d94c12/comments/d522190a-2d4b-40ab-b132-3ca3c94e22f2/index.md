---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:35:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:35:37Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Evidence, round 2 (fixer), branch `card/migrate-lib`: smoke case first, then the fix, both on top of 78e60c44.

- Note 1 (a guide stamped twice): FAIL-BEFORE at 78e60c44, `--only migrate`: 13 ok, then "migrate on a guide stamped twice: want exit 1, nothing written, no readable version number, not a lib.sh refusal (rc 1)", the script printing "cannot read lanework/scripts/lib.sh". Fixed: `lib` only on OSError, exit 3, or a non-numeric gate part; with exit 1 and a numeric gate, anything but one numeric version is the no-number fault.
- Note 2 (a lib.sh sourcing without key_only_asks): the case sits after note 1's in the same block, so the red run stopped before it; it passes after `type key_only_asks` exits 3 and is labelled `lib`. Not seen red on its own.
- Note 3: `SKILL.md` step 4 now words the no-number refusal; README sizes updated (SKILL.md 526, migrate total 1,852).
- PASS-AFTER: migrate 14 ok, static 6 ok, versions 5 ok; check-sizes 61 rows 0 wrong; check-refs 290 references 0 missing.
