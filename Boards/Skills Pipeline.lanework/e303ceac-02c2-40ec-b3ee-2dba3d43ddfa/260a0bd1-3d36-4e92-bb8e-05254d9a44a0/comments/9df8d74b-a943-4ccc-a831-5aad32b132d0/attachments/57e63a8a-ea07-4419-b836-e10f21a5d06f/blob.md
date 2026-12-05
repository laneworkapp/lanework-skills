- **Context**: card body, counsel record [d3c7c406](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0/d3c7c406-5658-4b9c-9095-b9ef45e2cea4), shaper record, START, fixer plan and build record read whole. The branch also carries [the arming.md card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd152732-dee5-4745-923d-94e95131531f) (commit `37251b44`); its diff touches no file this card touches except `README.md` § Sizes, other rows. No duplication of a sibling.

- **Correctness vs done-when**: each done-when line checked on `2029bd07`.
    - `A` + U+102B converts as an option: `convert()` on `label_myanmar_aa/before.md` gives 3 options, byte-equal to `after.md` (own run).
    - 25-character label ending in U+102B: `label_len` 25, `is_option_label` False, `doubtful_label` False; the comment converts with B and C, byte-equal to `after.md` (own run).
    - Scan shows nothing joined by the script and not by Swift: own Swift 6.4.2 run over every code point from U+0080 that `extends()` accepts: 2,577, of which Swift leaves unjoined 0. Positive control, same harness at the merge-base: 2,608, unjoined 31, exactly the card's list.
    - `tests/check-sizes.sh`: 67 rows, 0 wrong (own run); `wc -w` gives 1,351 for `rules.md`.
    - Operator precedence in `extends()`: `category M and not in NOT_SPACING_MARKS or c in ...` parses as intended (`and` binds tighter); the probe above exercises it.

- **Project conduct**: skill change in its own commit, plain message, no board writes in the branch commits. Rule lives in one file (`rules.md`), the code cites it. No "assume Y" shapes. One factual slip in a code comment (Note 1).

- **Both paths**: three callers of `extends()`: `label_len`, `joins_first`, `inexact`. All three probed on both shas.
    - `joins_first("Aါ")`: True before, False after.
    - `inexact` of a label holding only one of the 31: True before, False after, so a long label holding one is no option, not doubtful. Exact by reasoning: the 31 are GCB=Other, so they join only after a Prepend (GB9b), and every Prepend is already `inexact`.
    - A label mixing one of the 31 with an ordinary mark (24 letters + U+102B + U+0301): `label_len` 25, `doubtful` True: the ordinary mark still drives the doubtful path.
    - Reverse direction (Swift joins, script does not): the 27 assigned are all prepend characters; own probe: all 27 are `inexact`. Unchanged by this diff; the fixer's and shaper's reading of counsel's back-if as not met holds.

- **Fail-before**: OWN RUN agreed with FIXER RUN. Scratch worktree at `0bdfb386` with the two branch fixtures checked out: `tests/smoke.sh --only migrate` failed at `migrate case label_myanmar_aa: not its after.md` (the first option line left in the body, 2 options). The suite stops at the first case, so the count path was run through `convert()` directly on the unchanged script: `label_myanmar_long` raised `the key would be malformed (ask-label-invalid): fix by hand`, the card's observable. Discriminating: each fixture fails on the old predicate and passes on the new one.

- **Test adequacy**: two fixture folders under `tests/fixtures/migrate/`, named like `label_lead_mark`, `label_marks_long`, `label_sara_am`; picked up by `sec_migrate`'s glob, compared byte for byte.

- **Blast radius**: expected (card Files): script, `rules.md`, two fixtures, README sizes. Actual: the same 7 paths for this card. Docs pages read, no edit needed: neither describes the joining rule (grep for grapheme, combining, joins, mark). No churn.

- **Population**: scan counts carry their denominators (2,577 of 2,577 checked; control 2,608). Smoke `--only merge,migrate`: see the comment's Checked.

**Hypotheses**, written before reading the [fixer's build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0/3f424955-b6ad-49b5-8422-fb53f45a6ca1). 6 of 6 refuted (no defect found where expected); 1 incidental finding (Note 1).

1. `and`/`or` precedence in `extends()` mis-grouped, subtracting the 31 from ZWJ or tag ranges too: refuted, probe and scan.
2. The constant's ranges miscount (not 31, or a non-Mc member): refuted, 31 members, all Mc on Python's Unicode 16.0 tables.
3. Subtracting the 31 leaves `inexact()` thinking the count is exact where it is not: refuted by reasoning (GB9b only, Prepend already inexact) and the mixed-mark probe.
4. The long fixture is not red before (old script treats it as option, writes it): refuted, it is a skip before, a match after.
5. The new key label `Aါ` fails the ask-key rule or validator: refuted, converts and passes `sec_migrate` (see comment).
6. Another skill file restates the joiner rule and is now stale: refuted, grep of `skills/` for combining mark and grapheme outside `migrate` finds nothing.
