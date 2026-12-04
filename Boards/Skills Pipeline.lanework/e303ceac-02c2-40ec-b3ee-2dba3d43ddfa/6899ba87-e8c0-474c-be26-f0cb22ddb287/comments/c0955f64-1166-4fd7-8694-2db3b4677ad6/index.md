---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:12:30Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:12:30Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** `%Fm` makes the snapshot see the second same-second same-size write; my own fail-before and pass-after agree with the fixer's; 2 notes, both on the timing of the new smoke case.

- **Stance**: adversarial (Phase-1 UNCERTAINTY not "none": the case depends on timing)
- **Round**: 1
- **Card**: [The watch misses a second edit made in the same second with the same size](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6899ba87-e8c0-474c-be26-f0cb22ddb287)
- **Branch**: `card/watch-snapshot` at `4611123b`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh` `sec_watch` @ `4611123b` "sleep 0.6; printf -- '---\nkind: card\norder: 2222": the case cannot tell when it did not test anything. Measured, 6 runs of the block (with timestamps added to a copy of the watcher) under 16 busy-loop processes on 10 cores: 6 of 6 green, but in 1 run the second write slipped into the next whole second, so that run would also pass on the old `%m` format. The smallest gap between the burst snapshot ending and the second write was 0.081 s: if that snapshot stats the card after the second write, both writes fold into one diff and the case goes red with the fix in place (false red). So it errs both ways under load: rarely red for no reason, sometimes green without testing anything. Fix direction: take the two write times and, when they are not in the same whole second, re-run the block once or print a skip note instead of `ok`.
2. Card Risks and fixer UNCERTAINTY, "about 0.4 seconds of margin": that is the margin to the next second boundary only, and it is smaller than stated. Measured idle (5 runs): the second write landed at 0.65 to 0.70 of its second, so 0.30 to 0.35 s of margin. The other margin, burst snapshot to second write, is 0.52 to 0.60 s idle, because fswatch delivers the first event at once (0.001 to 0.086 s after the write), not 0.5 s later.

**Checked**

- **Context**: card body and all six thread comments read, including the shaping repro (6 `CHANGED` for 9 writes; 9 for 9 with `%Fm`). No linked cards; no sibling doing the same work.
- **Correctness vs done-when**: `snap()` at `skills/watch/scripts/watch-boards.sh:61` @ `4611123b` is `stat -f '%Fm %z %N'`. Still three space-separated fields, so `cut -d' ' -f3-` after `comm -3` still yields the path (the tab `comm` puts before a column-2 line stays in field 1). The header says what counts as a change: appeared, vanished, or written (a bare touch counts). Both done-when items hold.
- **Project conduct**: one commit with skill and test together, no board writes in it; plain message; `git diff --check` clean; `bash -n tests/smoke.sh` and `zsh -n` on the script pass. No "assume Y".
- **Both paths**: the fswatch path is fixed. The no-fswatch fallback (`skills/watch/references/arming.md` "the same snapshot diff in a plain 2s `sleep` loop") names no format, so it inherits the change. `--skills` fingerprint untouched. HFS+ and one-second-timestamp volumes are flagged in the card's Risks.
- **Fail-before**: OWN RUN agreed with FIXER RUN.
  - Scratch worktree at merge-base `550aedc4` with only the branch's `tests/smoke.sh`: `--only watch` twice, rc 1 both, "two same-second same-size writes not both reported:" with one `CHANGED Twice.lanework/...` line.
  - Branch worktree: `--only watch` twice, `smoke: 10 passed (sections: watch)` both.
  - The assertion discriminates (E2): with the old format the same block prints 1 line, not 2.
- **Test adequacy**: sits in `sec_watch` behind the same `command -v fswatch` guard as the comment-post case, stops its watcher by its own PID the same way, `ok` line named like its neighbours. Timing caveat in Notes 1.
- **Blast radius**: actual = expected: 2 files, 13 insertions, 3 deletions (`snap()` line, header sentence, one test block). No other snapshot-format text under `skills/`, `tests/` or `README.md` (only an unrelated lock-age `stat -f %m` in `commit-board.sh`). `check-refs.sh`: 282 references, 0 missing; `check-sizes.sh`: 61 rows, 0 wrong (own runs).
- **Population**: fail-before 2 of 2 red; pass-after 2 of 2 green (plus the fixer's 3); timing 5 runs idle and 6 under load, all 11 printed 2 `CHANGED` lines.

**Hypotheses**, written after reading the card thread (which already held the fixer's FAIL-BEFORE and PASS-AFTER records, since the brief has the whole thread read first) and before reading the lead's hand-off of the phase reports. 2 of 7 held, both as notes.

1. Under load the burst snapshot after write 1 is delayed past write 2, so the case is red with the fix: partly held. No red in 6 loaded runs, closest gap 0.081 s (Notes 1).
2. Under load write 2 slips into the next second, so the case passes on the old code: held, 1 of 6 loaded runs (Notes 1).
3. An old-format state file left from the previous version floods `CHANGED` or diffs wrongly on the first burst after upgrade: refuted. Line 89 `snap > "$STATE"` overwrites the state file at start, before any diff. A watcher still running the old script keeps its own old-format file until it is re-armed.
4. A path with spaces breaks the field split: refuted, measured. Board `My Board.lanework`, lane `la ne`, card `c d`, two same-size writes 0.7 s apart: two `CHANGED My Board.lanework/la ne/c d/index.md` lines. `%Fm` prints no space.
5. A comma-decimal locale changes the mtime field: refuted, measured. `stat -f '%Fm %z %N'` prints the same output under `de_DE.UTF-8` as under the default locale.
6. The `comm -3` column-2 tab shifts the fields once the mtime gains decimals: refuted, the tab stays in field 1.
7. The fallback loop in `arming.md` carries its own copy of the format that also needs the edit: refuted, it is prose with no format.
