---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:26:25Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:26:25Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
Evidence (fixer), branch `card/migrate-lib`, two commits: smoke case first, then the fix.

- FAIL-BEFORE (base 1273b9bc, `--only migrate`): 13 ok, then the new case fails at its first check: "migrate with no lanework/scripts/lib.sh: want exit 1 ... stderr naming lib.sh and not the guide line or the app", the script printing "guide line is ?, below ?" with the app remedy. Output in `build/migrate-lib/before.txt`.
- PASS-AFTER: `--only migrate` 14 ok; `--only static` 6 ok; `--only versions` 5 ok; `check-sizes.sh` 61 rows 0 wrong; `check-refs.sh` 290 references 0 missing. The v129 (refuse, dry run notes) and v130 (converts) cases pass unchanged.
- Behavior: no lib.sh beside the script, exit 1, "cannot read lanework/scripts/lib.sh (skills are installed side by side): <path>", no app remedy; guide with no readable number, "has no readable version number" with the app remedy and no `?`; below the gate, the old message. `--dry-run` for each: exit 0, plan printed, "applying would refuse" note; the board digest unchanged in every case.
- Decision: lib.sh fault includes any odd result from the shell (other exit code, unparsable gate), since the gate then cannot be checked.
