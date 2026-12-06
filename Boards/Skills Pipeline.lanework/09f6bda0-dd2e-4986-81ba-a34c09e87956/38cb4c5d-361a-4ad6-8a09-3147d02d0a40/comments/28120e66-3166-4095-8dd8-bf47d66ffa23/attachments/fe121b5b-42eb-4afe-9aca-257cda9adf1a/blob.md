# The walk

- **Context**: card body, counsel record 78c803ec (binds: Verify says a grep for `has no guide file` under `skills/` and `docs/` finds nothing), START record, plan 764270bd, evidence 0da2f63d with both attachments, repo CLAUDE.md, reviewer brief read. LINKED CONTEXT: the five in-flight cards touch other lines; none touches `guide_words`.
- **Diff from the merge-base**: base 8197922a, one commit 7de1cfe0, 4 files, 11 insertions and 4 deletions (writing.md 1 line, lib.sh 2, docs/scripts/lanework.md 1 row, tests/smoke.sh +7). Merge onto origin/main: `git merge-tree --write-tree` exit 0, no conflict (lib.sh, smoke.sh, writing.md, README all clean). Merged tree: `check-sizes.sh` 68 rows 0 wrong, `check-refs.sh` 325 references 0 missing, `scope.sh --check` exit 0. Branch alone: 67 rows 0 wrong, so 67 vs 68 is only the older base.
- **Correctness vs done-when**:
  - writing.md: only "drops it" -> "clears it", in the settle-question.sh line. Right word, right place.
  - lib.sh: `guide_words` loses the `elif guide_absent` branch; comment says it words a board the gate refused. Docs row matches.
  - callers (own runs, throwaway boards, guide file removed / dangling symlink / directory): missing guide: record posts, keyed ask posts, two `--for` posts (gate passes, `guide_words` never called). Dangling symlink: record and keyed ask post (old form), two `--for` refused with "this board's guide has no readable version number". Directory: same refusal, plus `head: Error reading` on stderr (the card's named risk, left as is). No refusal ever needs the removed branch.
  - done-when 2, "No `has no guide file` is left under `skills/` or `docs/`": NOT met literally. `grep -rn "has no guide file" skills docs` finds `docs/scripts/lanework.md:224` (guide_gate row: "or when the board has no guide file yet") and `docs/scripts/discovery.md:52` ("or that has no guide file yet"). Both are the gate, not the removed branch, but the card's wording and counsel's Verify are literal and the fixer's "accepted limitation" overrides a bound Verify line. `docs/scripts/lanework.md` is in the card's Files; `discovery.md` is not.
- **Both paths**: both `guide_words` callers exercised (post-comment, post-ask) on three no-readable-guide shapes.
- **Fail-before**: OWN RUN agreed, by direct sourcing of lib.sh copies: original `guide_absent`: symlink `false false `, dir `false false `. `-e` only: symlink `true true anyone`, dir `false false `. `-f` only: symlink and dir both `true true anyone`. Matches the card's prediction and the fixer's attachment. The card asked for a pin (case passes on main), so green on unchanged source is right.
- **Test adequacy**: the case sits in `sec_lint_ask` directly after the existing guide-gates case, uses `gg3`, silences stderr, names both shapes in the failure message, one `ok` line. Reads the gates only (counsel/shaper said no settle-question staging).
- **Blast radius**: matches the card's Files, plus README untouched (writing.md word count unchanged, check-sizes clean).
- **Population**: not run: smoke.sh (shared lock, per the brief). Fixer's `static,lint_ask,post_comment` 48 passed taken from its record, not repeated. `scope.sh main` says full; the lead owns it.

**Hypotheses**, written before reading the fixer's evidence. 3 of 3 held.

1. Merge conflict in lib.sh/smoke.sh/README: refuted, merge-tree clean.
2. `-e` mutation fails only on the symlink, `-f` on both: confirmed by own run.
3. A caller reaches `guide_words` on a no-guide board: refuted, gate passes there.
