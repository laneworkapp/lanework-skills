---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:28:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T11:28:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both dead `none` guards are gone, every live one is untouched, and `lint_ask` passes with the same 17 ok lines; 0 notes.

- **Stance**: adversarial, set by the lead's brief for this batch
- **Round**: 1
- **Card**: [Dead none guards remain in two smoke loops](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bce6a11d-dd99-46d9-adcd-71b10f14d879)
- **Branch**: `card/small-batch` at `66cdd071`

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**: `tests/smoke.sh:1994 @ 66cdd071` "mkdir -p "$OB"; mkguide "$OB" "$g"" and `tests/smoke.sh:2047 @ 66cdd071` "--model smoke >/dev/null; mkguide "$FQB" "$g"" carry no guard. `grep -n '= none \]'` at the head lists the remaining guards at `RelGate` (1491), `GateAsk` (2792), `GateList` (2803), `CiteC` (5219, 5222), and the `if` forms at 2510, 2520, 3358, 3359; each loop's list still holds `none`. `bash -n tests/smoke.sh` clean.
  - The full-run ok count is left to the lead's full smoke, as the fixer's evidence says.
- **Project conduct**: `4e6ff72c` is 2 insertions, 2 deletions in `tests/smoke.sh`, a separate commit, plain message.
- **Both paths**: only the `mkguide` path ever ran (`$g` is never `none` in either list), so removing the guard changes no execution.
- **Fail-before**: FIXER RUN checked: grep count of the guarded lines 2 before, 0 after. OWN RUN: `--only lint_ask` at the head, 17 passed, rc 0; its ok lines are identical to the fixer's `c2-before.txt` (diff empty). A dead-branch removal has no fail-before observable beyond the grep.
- **Test adequacy**: no new case, as the card says; the same section covers the loops.
- **Blast radius**: expected two lines in `sec_lint_ask`; actual the same two.
- **Population**: 17 ok lines over the one section; 2 dead guards out of 11 `= none ]` hits read one by one.

**Hypotheses**, written before reading the fixer's raw outputs (`c2-before.txt`, `c2-after.txt`). 2 of 2 refuted.

1. The edit also strips a live guard (a list that still holds `none`): refuted, the diff is two lines and every remaining guard's loop lists `none`.
2. A board in either loop depended on having no guide: refuted, the no-stamp cases are separate boards and the section passes unchanged.
