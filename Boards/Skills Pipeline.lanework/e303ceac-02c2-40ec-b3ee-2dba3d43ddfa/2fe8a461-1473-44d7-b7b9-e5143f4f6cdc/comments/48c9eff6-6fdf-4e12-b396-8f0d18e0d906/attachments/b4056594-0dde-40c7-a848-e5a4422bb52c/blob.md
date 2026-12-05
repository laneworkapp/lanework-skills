# Walk: fix-nulltitle at af9f0423 (adversarial)

- **Context**: card body, the whole thread (counsel `9114e25c`, shaping, plan, evidence, first review `8f97c674`) read. No Back-if line fired: the only `title()` calls that decide anything run after the `if not d.title()` filter in `find_changes`; `match_set` scores the set's own titles, so a dropped extra lane cannot change which set matches.
- **Correctness vs done-when**: the check sits on the plain branch, after the ` #` comment cut, after both quote branches and the leading-`#` branch. The tuple is the same four words as `heal-board.py`'s `heal_title` and the board healer's own null tuple (it also has `""`, which is already falsy here). The dry run names only the quoted `null`, `Nullable` and `nULL`.
- **Project conduct**: `heal-board.py`, `read-board.sh`, `lib.sh` and `docs/` are not in the diff. No doc says how a null title reads. Comments in the code are telegraphic, as the repo asks.
- **Both paths**: quoted (double and single) return earlier; comment-only returns earlier; `null#x` (no blank) stays text, as in YAML; a tab before `#` is cut by `\s+`. Departure: a plain title folded over lines is still read from its first line, so `null` + `  Pointer` now drops out (Note 1). Info only.
- **Fail-before**: FIXER RUN checked, plus OWN RUN agreed. The branch's `tests/smoke.sh` checked out in the scratch worktree at `0bdfb386`, `--only lane_actors`: the new case failed with `lanes outside the set, left as written: ~, null, Null, NULL, null, null, Nullable, nULL`. The scratch file was restored afterwards.
- **Test adequacy**: one block in `sec_lane_actors`, beside the comment-only case, named like its neighbours. `grep -qxF` on the whole line fails if a spelling is missed, if the check moves before the quote branches (quoted `null` would vanish), if the comment cut moves after the check (`null # x` would be listed), or if the match turns case-insensitive (`nULL` would vanish). E2: a wrong fix that returned None for any value starting `null` would drop `Nullable` and fail; one that also dropped `null#x` is not covered, but nothing in the diff does that.
- **Blast radius**: 2 files, 7 insertions, 1 deletion, as planned.
- **Population**: own `--only lane_actors` at head: 28 passed, 0 failed. Full smoke not run here (the lead runs it).

**Hypotheses**, written before my own runs but after the thread, [fixer's evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2fe8a461-1473-44d7-b7b9-e5143f4f6cdc) included, had been read (a departure from the adversarial read order). 5 of 6 refuted, 1 held as a note.

1. The check runs before the quote branches, so `"null"` turns null. Refuted: it follows both.
2. The comment cut runs after the check, so `null # x` stays text. Refuted: cut first; probe with a tab too.
3. The tuple differs from `heal_title` (case, a fifth spelling). Refuted: same four; the board healer's `""` is already falsy here.
4. A null result reaches a caller that does `.lower()` on it and crashes. Refuted: every other call is behind the filter.
5. Dropping the lane changes the matched set or a write. Refuted: `match_set` scores set rows only; digest equal at base and head on two probe boards.
6. A folded plain title starting `null` now disagrees with `heal-board.py`. Held: dropped here, read as `null Pointer` there; info output only (Note 1).
