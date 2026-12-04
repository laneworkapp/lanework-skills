---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:32:10Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:32:10Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both cards' done-when hold on my own runs: the dry-run wording now comes from the same predicate as the insert, a trailing comment no longer hides a lane, and applied output and digest are unchanged for every pre-existing case; 3 notes.

- **Stance**: adversarial (the fixer's Phase-1 UNCERTAINTY was not "none")
- **Round**: 1
- **Card**: [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68)
- **Card**: [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676)
- **Branch**: `card/heal` at `27b6e303`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh:3777 @ 27b6e303` "'order|s/^order: ([0-9]+)$/order: \1 # x/'": the `order` sub-case passes at the merge-base too, so the `order()` half of 534b76df has no fail-before. An unreadable order only moves a lane to the end of the report, and the lane still gets `fill-body`. Measured on a scratch board with Proposed (`order: 3072 # x`) and Done both emptied: at `550aedc4` the dry run lists `lane Done` before `lane Proposed`; on the branch it lists `lane Proposed` before `lane Done`. Fix: in that sub-case, also empty Done and assert the Proposed line comes before the Done line.
2. `skills/heal/scripts/heal-descriptors.py:323 @ 27b6e303` "a plain value ends at the first # that follows a blank" against `skills/lanework/scripts/heal-board.py:1231 @ 27b6e303` "title carries ` #`, which YAML reads as a comment: quote it by hand": with a plain `title: Proposed # gate`, the data-repair pass in the same `/heal` dry run tells the owner to quote the title (which would make it `Proposed # gate`, outside the set), while heal-descriptors fills the body of `Proposed`. Neither output is wrong against YAML, but together they point the owner in two directions. Relatedly, `title: # only` reads as `# only` here (YAML: null; heal-board: "title reads as null") and would now be named on the outside-the-set line. Pre-existing tension, not introduced by this branch; worth a card if the lead wants the two scripts to say the same thing.
3. `README.md:45 @ 27b6e303` "Measured with `wc -w` on 2026-10-10 (...)": the heal counts were re-measured (594 and 905, both agree with `wc -w`), but the date list still dates heal to 2026-10-10. `check-sizes.sh` passes either way.

**Checked**

- **Correctness vs done-when**:
  - b0fea4ff: on one scratch board with Ideas opening with a heading, Issues with a list, Proposed with a fence, Active with a tag, Done with two blank lines then a numbered item, and Tasks in prose, the branch dry run says `above the body, as its own paragraph (it opens with markup)` for the five markup lanes and `after its first sentence` for Tasks. `--apply` put the sentence above the markup in all five and after the first sentence in Tasks. `insert_after_first_sentence` and the detail both call `opens_with_markup(d.body)` on the same input, so they cannot disagree.
  - 534b76df: quoted `title: "Proposed"   # gate`, plain `title: Proposed # gate` and `order: 3072 # x` each give `lane Proposed: fill-body` on the branch. At `550aedc4` the first two print `0 changes in 0 files`. The title and order lines are byte-identical after `--apply`, and the board validates. A board with a `Rejected` lane prints `lanes outside the set, left as written: Rejected`. With Deferred (order 50) and Rejected (order `9000 # last`) the line lists them in lane order: `Deferred, Rejected`.
  - `title()` against PyYAML on 24 title lines, each with LF and CRLF endings. The new reading agrees with YAML on every line YAML reads as a string: a `#` inside double or single quotes, `Pro#posed`, `'It''s'` with and without a comment, escaped quotes with a comment, `"x" # c "y"`, `'x' # c 'y'`, `"" # c`, `Bug #42`. Where it differs, the old reading differed the same way: an unclosed quote, junk after a quote, `title: # only`, and `\t` escapes. It is more lenient than YAML in two places: a tab before `#`, and `order: 3072#x` reads as 3072 where YAML reads a string. No crash on any input.
- **Project conduct**: the skill change and the README count are separate commits with plain messages. No board writes on the branch, no `.DS_Store`, no machine paths in the diff. One rule, one file: `descriptors.md` § Match gains one clause, and nothing else restates it. Nothing in the branch has the shape "couldn't resolve X, so assume Y".
- **Both paths**: wording covers markup-led and prose bodies. Title parsing covers double-quoted, single-quoted and plain values. The info line is checked with and without extra lanes: the branch smoke uses the `Heal Me` board, a matched pipeline board, as the negative, and the `Rejected` board as the positive control. On a board that matches no lane set, `find_changes` returns early, so no info line can print there. It does also print on `--apply` runs, which is harmless.
- **Fail-before**: FIXER RUN checked, OWN RUN agreed.
  - Own run: the branch's `tests/smoke.sh` checked out into the scratch worktree at `550aedc4`, then `--only lane_actors` fails on the first new case with `lane Ideas: want 'above the body'` and `... after its first sentence`. That is b0fea4ff's stated observable.
  - The second new case cannot run there, because the section stops at the first failure. I replayed each sub-case by hand with the merge-base script: the quoted and plain titles print `0 changes in 0 files`, and the Rejected board has no outside-the-set line. All three fail before and pass on the branch. The order sub-case passes at the merge-base (Note 1).
- **Test adequacy**: both new cases sit in `lane_actors` beside the round-1 and round-2 heal cases. They build fresh boards, so the existing cases stay unedited, which b0fea4ff's done-when requires. Each failure branch echoes the output. The `mkcm` fixture guard fails if `sed` did not insert the comment.
- **Blast radius**: the cards name `heal-descriptors.py`, `descriptors.md` and `smoke.sh`. The diff also touches `README.md`, but only the heal word counts that `check-sizes.sh` requires. The smoke change only adds lines; no existing assertion was edited.
- **Downstream**: the only importer of `heal-descriptors.py` is the merge signer test in `tests/smoke.sh`, and it uses only `scalar()`. Nothing under `skills/` parses dry-run lines. Smoke greps `^lane <X>: <code>`, `^N changes` and `digest`, and none of them can match the new line.
- **Digest**: on the same mixed board (9 changes), the dry runs at `550aedc4` and at `27b6e303` print the same digest, `59556c3c7efae4d7`. On two copies of it, `--apply --expect` with the old script and with the new one left byte-identical files apart from the `modified` stamps.
- **Scoped gate** on the branch worktree: `smoke: 54 passed (sections: heal_board, lane_actors, heal_descriptors)`, `check-refs: 282 references, 0 missing`, `check-sizes: 61 rows, 0 wrong`. `wc -w` gives 311, 594 and 905, matching the README.
- **Population**: the PyYAML comparison covers 24 title lines × 2 line endings and 5 order lines, and every divergence is listed above. The applied-output comparison covers 9 changes over 9 files on one board.

**Hypotheses**, written after reading both card bodies and their threads up to the START records, and before reading the fixer records ([on b0fea4ff](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68/3a106028-307e-434c-8a7f-e65751c5d9b9), [on 534b76df](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676/4f147e0d-c8f0-44ee-9fe8-7e57bde89359)), the diff or the merge-base script. 2 of 17 held, both as notes.

1. A `#` inside quotes cuts the title: refuted (`"A # B"` and `'A # B'` read whole).
2. A plain `#` with no blank before it cuts the title: refuted (`Pro#posed` is kept).
3. `'It''s'` is misread: refuted, with and without a comment.
4. An escaped quote ends the value early: refuted.
5. A malformed quote crashes the script: refuted (it falls back to the raw text, as before).
6. A title that is only a comment is mishandled: held, but pre-existing. It reads as `# only` where YAML reads null, and it would now show on the info line (Note 2).
7. CRLF or a BOM breaks the reading: refuted. CRLF gives the same results as LF, and the BOM path is untouched.
8. The applied output or the title line changes: refuted (byte-identical title and order lines; the mixed board's files are identical apart from the stamps).
9. The info line or the wording leaks into the digest: refuted (same digest at both shas on one board).
10. Something parses the dry-run output and trips on the new line: refuted (no parser exists; the smoke greps cannot match it).
11. The info line lists in-set lanes or misses titled extra lanes: refuted.
12. The wording and the insert disagree on some body: refuted (one predicate; checked for a heading, list, fence, tag, numbered item after leading blanks, and prose).
13. A prose body with no sentence end gets wording that misstates the insert: not a mismatch. The sentence joins the end of the first paragraph, which is the first sentence. Reasoned, not run.
14. The second smoke case does not really fail at the merge-base: held for the order sub-case only (Note 1).
15. The order comment handling misreads other forms: refuted for `-5 # c` and quoted orders. It is lenient on `3072#x`, which is harmless.
16. The README counts are off: refuted (`wc -w` agrees).
17. The `descriptors.md` change contradicts another file: refuted.
