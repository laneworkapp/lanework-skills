# Review walk, round 1, `fix-session-name` at `d3d8615c`

Base `f35aa213` (the merge-base with main). Scratch clones of head and base under a private temp dir; no code changed, no real board written.

- **Context**: card body, all 21 comments, both counsel records (`7d43ccce`, `34a3c51a` order, `2ab5a587`, `6f849d0e`), the ruling `90f464bc`, the fixer records `94a68195`, `3068e366`, `4ef1f30c`, `d213ddad`. The linked cards were not opened: their rulings arrive through the counsel records.
- **Diff from the merge-base**: `git diff f35aa213 d3d8615c`, 8 files, +284 −47: `lib.sh` (`KEY_TOK`, `KEY_END`, `BY_READ_AWK`), `arm-pass.sh` `row()`, `lint-leases.sh` stage 1, `tests/smoke.sh` `sec_by_read`, `tests/scope.sh`, three docs pages. The last commit (`68020f6d`..`d3d8615c`) changes code only in a `lib.sh` comment.
- **Correctness vs done-when**: the 53-row table agrees in both scripts and both locales (own run). Neither script holds its own pattern (the static case, own run). Outside the table, shapes YAML refuses can now hide work: blocking 1. Read by reasoning: `by_kind`'s rewrite with `KEY_TOK`/`KEY_END` is the same regex as before. Old cut `:([ \t].*)?$` and new `:([ \t]|$).*` match the same strings.
- **Project conduct**: separate commits for cases (red) and code, docs pages updated with the scripts, the scope map extended, no board writes on the branch. No "assume Y" shapes.
- **Both paths**: flow and block form, both scripts, both locales are covered by the table. The path not covered: a quote or indent error that makes one entry run into the next (blocking 1).
- **Fail-before**: FIXER RUN checked (`3068e366`). The smoke section at the base stops with `awk: calling undefined function by_read`, a missing function and not the card's observable. The per-row file (`rows-before.txt`) does carry the observable: arm-pass and the lint disagree, row by row, on 30 rows. Accepted. No own base run: a section that calls a missing function can only fail.
- **Test adequacy**: `sec_by_read` is registered in SECTIONS and in the scope map for both scripts, laid out like its neighbours (one table, `brow`/`bf`/`bb` helpers).
- **Blast radius**: the files the plan named (`94a68195`) and no others. The lib.sh change sends every script to `full` in the scope map, which the lead owes.
- **Population**: own run `smoke: 12 passed (sections: static, by_read)`, 53 rows × 2 locales. Board copy: 1942 comment files and 173 leased cards, identical output at base and head except the clock-derived minutes (`board-copy.txt`). The fixer's writer-shape claim is reproduced on that copy. Probes: 39 hand-written shapes, base vs head (`probes.txt`).

**Hypotheses**, written after reading the diff and before reading the fixer's rows and probe files (`3068e366`, `4ef1f30c`, `d213ddad`). 3 of 9 held.

1. A quote that is not closed on its line runs into later entries and swallows `kind` or `session`, so a stamp YAML refuses stops counting as work. **Held**: blocking 1 (flow `name: "claude, ...`, block `name: "claude`, an unclosed `model` or `kind`, `\"` before a comma, an unclosed single quote).
2. A key line indented deeper than its siblings is folded into the entry before it, so its value is lost. **Held**: block `kind: agent` then `     session: s1` (one more space) was work at base and is not now. YAML refuses that file. Included in blocking 1.
3. Writer shapes (`by_of`, the merge comment, the app's flow form) change an output line. **Refuted** for the shapes those writers produce. `by_of` with a quoted `"merge "` or a tab in the session changes the lint's line (N to W). Those are notes, raised under Questions.
4. CRLF reaches the reader. **Refuted**: both scripts drop `\r` per line before building the block.
5. A flow map over several lines, inside a block `created`, misreads. **Refuted** (probes d01, d02: merge exception kept).
6. A `#` comment, a comma inside a quoted name, or a blank before the comma breaks the read. **Refuted** (d04, d05, d13, d17, d18).
7. `by_kind` callers outside these two scripts (`lint-waiting-clears.sh`) change. **Refuted by reasoning**: the regex is equivalent. The fixer's `lint_waiting` run is green at `68020f6d`, and the last commit changes only a comment.
8. A `|` in a session or the escape in `row()` breaks the `IFS='|'` read. **Refuted**: `%`, `|` and line ends are percent-escaped, and table row 12 and the a|b pair case pass.
9. YAML block scalars (`|`, `>-`) differ. **Partly held**: `session: >-` then `merge` counts in both scripts (YAML gives `merge`). That is unchanged from base and errs toward work. `session: |` then `s1` moved arm-pass from N to W, now as YAML reads it. Both are notes.
