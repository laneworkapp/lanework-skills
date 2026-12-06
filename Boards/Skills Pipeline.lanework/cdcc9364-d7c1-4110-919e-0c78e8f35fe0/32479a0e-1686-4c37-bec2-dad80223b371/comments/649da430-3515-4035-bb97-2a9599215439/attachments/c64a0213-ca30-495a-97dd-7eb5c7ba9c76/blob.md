# Walk

- **Context**: card body, all ten comments, repo `CLAUDE.md`, board guide and sheet, the three attachments. The four follow-up cards and [the plain-spelling readers card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3) read: the Issues cards match counsel's three causes, none repeats 365d72e3, and the Ideas card's attached table is byte-identical to the record's.
- **Diff from the merge-base**: no branch and no diff. The tree read is the detached worktree at `8197922a`; `git status` there was empty before and after. `skills/` does not differ from `88fea03f`.
- **Correctness vs done-when**:
  - Read whole: `heal-descriptors.py`, `arm-pass.sh`, `resolve-ticket.sh`. `arm-pass.sh` rows 4, 7 to 10, 58, 62 and `resolve-ticket.sh` rows 19 to 23, 42 agree with the code; no missed name found in either. `heal-descriptors.py` rows 28 to 30, 43 to 48, 69 agree; one result is missing (blocking 2).
  - Cited lines opened for a sample of rows across sections A, C, E and F: the literal is there.
  - 36 scripts counted; 23 have rows, 13 are listed as having none.
  - 69 rows numbered 1 to 69. Result labels: 18 WRONG, 22 REFUSES, 27 SILENT, 1 split, 1 with none of the three (row 66).
- **Project conduct**: no file under `skills/` changed. No assumption stated as fact beyond the findings.
- **Both paths**: not applicable, no behaviour changed.
- **Fail-before**: not applicable, no fix.
- **Test adequacy**: the attached cases script was read whole, then run: 43 cases, exit 0. Differences from the attached log are ids, card order and scratch paths only. G1 to G6 rerun: 289 lines, 258 distinct.
- **Blast radius**: board writes only.
- **Population**: record's counts carry their totals. "Every line cited is among them": of 255 line numbers got by expanding the table's ranges, 96 are not printed, all inside or at the end of a cited block (rows 7, 8, 28, 29, 30, 32, 34, 47).

## Own run for blocking 2

Throwaway pipeline board at `8197922a`. `Proposed` retitled `Review`; the Shaping body replaced with `Where ideas get worked out.`

```
lane set: pipeline
lanes outside the set, left as written: Review
lane Shaping: insert-actor customised: add "An agent develops it into a proposal with scope, risks and a recommendation, and moves it to Proposed once its open questions are answered." after its first sentence
1 changes in 1 files
```

Shaping body after `--apply`:

```
Where ideas get worked out. An agent develops it into a proposal with scope, risks and a recommendation, and moves it to Proposed once its open questions are answered.
```

## R41 as rerun, the row in question

```
title: "Active"                    lint-leases=1 arm-pass=1 heal-outside-set=0 move-card=unstaked
title: "\\u0041ctive"              lint-leases=0 arm-pass=1 heal-outside-set=1 move-card=unstaked
```
