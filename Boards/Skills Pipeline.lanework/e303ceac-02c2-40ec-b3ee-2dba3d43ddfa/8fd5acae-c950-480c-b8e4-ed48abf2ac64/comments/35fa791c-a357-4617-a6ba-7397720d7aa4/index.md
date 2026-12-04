---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:17:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:17:42Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Verified at a4ed780c on branch `card/kind-case`: an answer stamped `Human`, ` human `, `HUMAN` or `'Human'` now counts as the owner's in both scripts.**

- **FAIL-BEFORE** (scripts at merge-base 550aedc4, new cases only): `arm_pass` stopped on `arm-pass.sh, answer stamped kind: "Human": want comment and no unmarked`, printing the `unmarked` line. `lint_waiting` stopped on a sentinel check that listed an extra `NO-QUOTE` for the answered card.
- **PASS-AFTER**: `--only arm_pass`: 35 passed. `--only lint_waiting`: 23 passed. `check-refs.sh`: 282 references, 0 missing. Each section ran the new case plus every earlier one.
- **Discriminating**: the new cases also check `robot` (and `agent` in arm-pass) still read as not the owner's: `unmarked` and `NO-QUOTE`, as before.
- **Not run**: the full `smoke.sh`, which the lead runs. Raw logs are in the fixer's scratch build folder `kind-case` (before and after, per section).
