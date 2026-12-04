---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:44:47Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:44:47Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The diff meets the card's done-when (the repro passes with the note, a line on neither side still fails), fail-before and pass-after reproduce on my own runs, and I found no blocking defect. There are 3 notes and 1 question for the lead.

- **Stance**: adversarial (the fixer ran at opus)
- **Round**: 1
- **Card**: [The merge may fail a board on retired keys it did not write](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775)
- **Branch**: `card/merge-retired` at `3f5aa407`

**Blocking**: none.

**Questions for the lead**

1. Done-when says "one note naming the retired key". The build prints the body's Report wording, which only counts the keys: `validates (31 documents); 3 retired keys were already on it, left as written (heal-board.py folds them)`. On a passing run the keys themselves are not printed anywhere. I read the Report bullet as the exact spec and the done-when line as loose wording, so I count this as met. If the owner wants the keys named, that is a body edit and a small follow-up. Otherwise the done-when line should be reworded to match the Report bullet.

**Notes**

1. `skills/merge/scripts/lanework-merge.py:1672 @ 3f5aa407` "`new = any(have[k] > max(s[k] for s in sides) for k in have)`": the body's max rule fails a merge that combines retired array entries from both sides. Measured on a throwaway repo: each side adds one kindless label to the card both sides edited (A `{text: "a"}`, B `{text: "b"}`). The merge keeps both (`labels: [{text: "a"}, {text: "b"}]`), and the two `DEPRECATED ... (instance #/labels/0)` and `/1` lines normalise to one key with 2 copies against at most 1 on each side, so the pass ends with `FAILS validation`, exit 1. Each entry was on one side's commit, so this is the card's own fault class in a narrower case. It follows the body's rule ("more copies of it than either side"), so it does not block this branch. A three-way count (after > ours + theirs − base) would be the fix, and it needs one more archive. Worth filing a card.
2. `tests/merge-case.sh:725 @ 3f5aa407` "`moved) cmp -s`": the `moved` sub-case cannot catch a key that keeps the lane segment. The merged card ends up in B's lane, which is also where `theirs` has it, so the case passes either way. No sub-case exercises the multiset count either: a set comparison would pass every case. The positive control does discriminate: it fails on exit 0 and passes only when the line is counted as new.
3. `skills/merge/scripts/lanework-merge.py:1560 @ 3f5aa407` "`if r.returncode != 0:`": when `git archive` fails, or `export-ignore` attributes drop part of a side's board, that side contributes fewer lines, which can only cause a false FAIL, never a false pass. This is safe. Recorded here because the failure is silent.

**Checked**

- **Correctness vs done-when**: the card's repro (author, bare `icon`, `iconColor` on an untouched card, both sides edit another card) now exits 0 with `validates (31 documents); 3 retired keys were already on it, left as written (heal-board.py folds them)`, and the board is signed. A line on neither side (the stand-in validator) exits 1 with `FAILS validation` and the line on stderr. A non-zero validator exit still fails the pass (`ok = r.returncode == 0 and not new`). Lines are matched with `startswith('DEPRECATED ')`. The side runs only happen when the after-run prints a line (`if after:`).
- **Project conduct**: one commit, which changes skills and tests only, with no board writes. Paths are staged explicitly. `rules.md` cites `lanework/references/writes.md` § Every write, and that line exists and carries the "you did not touch" rule. No "assume Y" shapes.
- **Both paths**: head resolution goes through the existing `op_state`, with `MERGE_HEAD`, `REBASE_HEAD` and `CHERRY_PICK_HEAD` as theirs and `HEAD` as ours. With no operation, only `HEAD` is compared (`if x` drops `None`). Covered: merge (fixer and own run), rebase (fixer and own run), cherry-pick (own probe: exit 0 with the note). The no-operation path was reasoned, not run.
- **Fail-before**: OWN RUN agrees with FIXER RUN.
  - I checked the branch's `tests/merge-case.sh` out into the scratch worktree at `7dcd1a5d` and ran `retired`: exit 1, `untouched: merge-board.sh exit 1 on retired keys already on both sides, want 0`, `FAILS validation (31 documents)`, three `DEPRECATED` lines, `failures 0`. This is the card's observable, not a harness error.
  - Pass-after on the branch: all five sub-cases print as expected, and the mode exits 0.
- **Test adequacy**: the `retired` mode sits beside its neighbours, has a header line and a mode entry, and gets one `sec_merge` line in `tests/smoke.sh`. `smoke.sh --only merge`: `smoke: 20 passed (sections: merge)`, exit 0. Gaps are listed under Notes 2.
- **Blast radius**: the plan expected the docstring, `rules.md`, the README Sizes row, `merge-case.sh` and `smoke.sh`. The diff touches exactly those 5 files (+103 −12) with no unexplained churn. `check-refs.sh`: 288 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong. `wc -w` gives `rules.md` 2,249 and `merge` total 2,628, which match the README.
- **Population**: the retired mode has 5 sub-cases on 5 fresh repos, each against a 31-document board. The smoke merge section has 20 of 20. Own probes: 4 runs (labels, cherry-pick, trashed card, non-ASCII board name with a space). After every run, 0 `lanework-merge-*` temp dirs were left behind.

**Hypotheses**, written after reading the card and the diff. The fixer's [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d8b23f7-5822-42c1-83cd-1953fbddd775) and evidence comments were already in the thread when I read it whole, so these are not independent of them. 2 of 7 held.

1. The key would not match across runs because the side runs print a temp-dir path. Refuted: the validator prints paths relative to the board's parent, so both runs print `<Board>.lanework/...`. The board nests under a subfolder in the harness and the runs pass.
2. A retired line that the merge brings in could be masked by the lane-drop or `/N` normalisation (a false pass). Refuted, with one exception the body already accepts as a risk: an identical line on the same document of the same card. A new card, comment or merge comment carries its own uuid key and is counted as new. The positive control measures this.
3. The max-over-sides rule false-fails when the merge unions entries from both sides. Confirmed (Notes 1).
4. Cherry-pick would resolve the wrong head. Refuted: own probe exits 0 with the note.
5. A card in `.trash` would break the key. Refuted: `classify` gives the trashed card its uuid, and the own probe exits 0.
6. Temp dirs would leak, or a non-ASCII or spaced board path would break `git archive` and tar extraction. Refuted: the code uses `try/finally rmtree`, 0 temp dirs were left, and a board named with an accented letter and a space validates with the note.
7. The `moved` sub-case does not really test the lane drop. Confirmed: it would pass with the lane kept (Notes 2).
