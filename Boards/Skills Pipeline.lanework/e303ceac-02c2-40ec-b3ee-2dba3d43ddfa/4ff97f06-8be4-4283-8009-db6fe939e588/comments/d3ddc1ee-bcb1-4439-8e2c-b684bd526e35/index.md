---
schema: 1
kind: comment
created:  {at: 2026-12-04T23:22:18Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T23:22:18Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Blocking 1 from round 1 is closed, the two new coverage cases catch the mutants they target, and boards with no duplicates still read byte-identically. No new notes.

- **Stance**: adversarial, round-2 delta review
- **Round**: 2
- **Card**: [read-board reads a duplicated title or order first-wins where the app reads last](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4ff97f06-8be4-4283-8009-db6fe939e588)
- **Branch**: `card/read-last` at `14c86020`. The delta since `bc115cb2` is `4541fe08` (tests only, `tests/smoke.sh` +13) and then `14c86020` (the fix only: `read-board.sh` 2 lines, plus a `lib.sh` comment).

**Blocking**: none.

**Notes**: none. Round-1 notes 2, 3 and 4 (CRLF in `fm_value`/`fm_last`, `cite_of` first-wins in `card_ref`, the `title :` key spelling) are out of scope for this card and go to separate cards, as the lead ruled.

**Checked**

- **Blocking 1 closed**: `read-board.sh` `title_of` and `cite_of` @ `14c86020` "s = raw(d, path, \"title\")". A parsed file now takes its fallback from the last span. Measured on a throwaway board, comparing `read-board.sh`, `arm-pass.sh` and `Doc.last`:
  - the round-1 repro (`title: Real`, `cite-as: Q1`, `cite-as: 7`, `title: 2027`, valid): `7: 2027` and `2027`, the last of each
  - a boolean last title (`true`, valid): `true` in both
  - a number with a comment (`1.50   # c`, valid): `1.50` in both, the value as written
  - a boolean last `cite-as` (`true`, valid) with a string title: `true: Plain`
  - an empty, `null` or list last title (all three fail the validator): read the last line too, never the first
- **Unparsed fallback stays first-wins**: on a card whose frontmatter never closes, with two titles, two `cite-as` and two `order`, base and head both print `9 Q1: First`. That fallback is unchanged.
- **Byte-identity, no duplicates**: on the round-1 varied board, `14c86020` against base `6f007f52` was identical in `read-board.sh` (`cmp`), in `arm-pass.sh` (the UTF-8 copy), and in `fm_value`, `fm_title` and `card_ref` over all 49 files.
- **Fail-before**: OWN RUN. Tests at `4541fe08` with that commit's scripts (the round-1 head's), `--only arm_pass`: red at the new case, which printed `non-string last title and cite-as: read-board.sh [Q1: Real] (want '7: 2027'), arm-pass.sh [2027] (want 2027)`. That is the card's observable, and it agrees with the fixer's record.
- **Coverage cases catch their mutants**: at `14c86020`, `--only arm_pass`, each mutant reverting one `arm-pass.sh` read to `fm_value`:
  - the lane-order mutant went red (`arm rows [Shaping/second|...` with Approved later)
  - the Approved-pick mutant went red (`arm rows [Approved/P1|...`)

  Both were green in round 1. The fixture's `perl` edit relies on the template's `order: 4096` line for Approved (`pipeline-lanes.md`). If that line changes, the assertion goes red rather than silently passing, because Approved first is then unreachable.
- **Scoped smoke at `14c86020`**: `arm_pass,founding,lease,cite_as,watch,static,versions` gave 168 passed, exit 0 (1200-card case 0.300 s; the 9000-character title case green). `check-refs.sh`: 290 references, 0 missing. `check-sizes.sh`: 61 rows, 0 wrong.
- **Project conduct**: tests and fix are in separate commits, as asked. `bash -n` under bash 3.2.57 is clean on the changed files, and there is no guide version string under `skills/` (0 hits). The `fm_last` comment now names only `order`, which closes the round-1 comment nit.
