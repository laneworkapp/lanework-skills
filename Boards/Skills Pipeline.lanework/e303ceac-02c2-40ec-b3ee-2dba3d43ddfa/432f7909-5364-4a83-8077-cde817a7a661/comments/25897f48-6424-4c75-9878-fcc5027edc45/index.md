---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:16:51Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:16:51Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** Both round-1 findings are fixed, but regenerating the map dropped `braces` from `heal-descriptors.py`'s row, and `braces` is the only section that checks its `scalar()`: 1 blocking, 2 notes.

- **Stance**: adversarial, trigger: concurrency (a machine-wide lock), and the scope map decides what gets tested from now on
- **Round**: 2
- **Card**: [Stop running the full smoke suite on every card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661)
- **Branch**: `smoke-scope` at `28d7101f`

**Blocking**

1. `tests/scope.sh @ 28d7101f` "skills/heal/scripts/heal-descriptors.py                   heal_descriptors label_kinds lane_actors lint_ask signature usage_guard": at `cc9910f9` this row held `braces founding merge` as well. The round-1 check read them from a docstring in `lanework-merge.py`, which the new check strips. `sec_braces` loads the file through `sys.argv[1].replace("merge/scripts/lanework-merge.py", "heal/scripts/heal-descriptors.py")` and asserts `hd.scalar(m)` round-trips `null`, `~`, `true`, `123` and others. The check cannot follow that path, so nothing puts `braces` back. Measured: a commit dropping `"null"` from `scalar()`'s reserved words → `tests/scope.sh` prints `static,lint_ask,lane_actors,label_kinds,heal_descriptors,usage_guard,signature`. The `braces` assertion run against that commit: `AssertionError: null`. `heal_descriptors` runs only with `--model smoke`, so no named section sees it. This is the only row that lost sections between the two shas (I compared every row). Fix: have the section reader take literal `<skill>/scripts/<file>` words too, as `loads()` already does for `tests/` helpers; or add `braces` to the row and add a `static` case that drops it.

**Round 1, re-checked**

- **Blocking 1 (template and helper reads)**: fixed. All 8 of my round-1 commits now name the missing section: plan templates → `plan`; discovery templates → `discovery`; trello converter → `import`; `label-kinds.md` → `full`; `board-kinds.md` → `arm_pass,watch`; `design-loop-lanes.md` → `heal_descriptors`. `--check` exits 0.
- **Blocking 2 (`TZ`)**: fixed. With the new `lock_op`, a holder taken under `America/Los_Angeles` gets exit 10 from waiters under `UTC` and `Pacific/Auckland`. Case 4b covers it. Reproduced: `--only run_lock` → `smoke: 6 passed (sections: run_lock)`.

**Notes**

1. **Breadth, measured**: the fixer's 14-branch sample re-run on the new map. Still 4 `full`; the other 10 name 2, 7, 9, 9, 9, 9, 9, 10, 24 and 25 of 34 sections (median 9). Per file under `skills/`: 4 files `full`, 66 name 4 to 9 sections, 37 name 10 or more. A one-line doc change (`writing.md`, `bb206553..6ca7b54c`) now runs 25 of 34. Every `SKILL.md` and reference in any skill names 8, because `watch-boards.sh`'s `./references/*.md` reads as every skill. Scoping still drops most sections for a typical card, but no section has been timed, so the time saved is not known; the timed full run alone would show which sections are heavy. Narrowing `./` to the skills `watch-boards.sh` actually cds into (`work`, `lanework`) would cut the reference rows.
2. **Round-1 note 1, not taken**, as the fixer said: the `static` scope case still takes its `script` expectation from `move-card.sh`'s own row. It would not catch blocking 1 above either.

**Checked**: scoped re-review, the diff `cc9910f9..28d7101f` (one commit, `tests/scope.sh` +141/-73, `tests/smoke.sh` +17/-7); [the round-2 evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/432f7909-5364-4a83-8077-cde817a7a661/a3788076-2e19-4cdc-968c-6539b89d330c).

- **Own run**: `--only run_lock` at `28d7101f`, override lock, 6 passed. Scope and `lock_op` checks ran on a throwaway clone. Blocking 1 is a direct run of the `braces` assertion, not of the section.
- **Round cap**: this is the second REQUEST-CHANGES; the lead rules next.
