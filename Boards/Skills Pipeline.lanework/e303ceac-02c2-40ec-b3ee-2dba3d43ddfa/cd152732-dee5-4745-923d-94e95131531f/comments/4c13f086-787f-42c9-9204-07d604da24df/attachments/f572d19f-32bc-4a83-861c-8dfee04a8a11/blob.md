- **Context**: card body, counsel record [7c2b9d2c](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd152732-dee5-4745-923d-94e95131531f/7c2b9d2c-0b69-444b-83fa-8b52c46e5614), shaper record, START, fixer plan and build record read whole. The branch also carries [the migrate spacing-marks card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/260a0bd1-3d36-4e92-bb8e-05254d9a44a0) (`2029bd07`); this card ends at `37251b44`. Shared file: `README.md` § Sizes, other rows, no overlap.

- **Correctness vs done-when**:
    - `arming.md` says no `fswatch` means no watch and quotes the message: `grep -F` of the script's message string against `arming.md` on the branch: 1 match; the script line `command -v fswatch >/dev/null || { echo "watch-boards.sh: needs fswatch (brew install fswatch)" >&2; exit 2 }`.
    - No file under `skills/watch` promises a fallback: `grep -rn -i -E 'sleep|poll|fallback' skills/watch` on the branch: 0 hits. Positive control, same grep at the merge-base: 1 hit, the stale bullet at `arming.md:43`.
    - All `fswatch` mentions across `skills/`: the new bullet, the filtering warning in `arming.md`, `work/references/traps.md` (filtering), and the script itself. None promises a fallback.
    - README sizes: `wc -w` 1,014 for `arming.md`; `tests/check-sizes.sh` 67 rows, 0 wrong (own run).

- **Project conduct**: one commit, skill change only, plain message. Telegraphic, unambiguous. No "assume Y".

- **Both paths**: only one path: the bullet describes the script's single refusal. Order of the arming steps unchanged, as the card says; the ordering consequence is Note 1.

- **Fail-before**: prose card, no test added by design (card and counsel). The existing case `watch-boards.sh: with no fswatch on PATH it prints 'needs fswatch' and exits 2 before the first snapshot` runs in `sec_merge`; own `--only merge,migrate` run (see the comment). REASONED that no red-before exists for a prose change; the grep control above is the discriminating check.

- **Test adequacy**: no new test; the existing smoke case is the right guard for the kept refusal.

- **Blast radius**: expected `arming.md` + README `watch` rows; actual the same two files. No churn.

- **Population**: grep zero carries its control (1 at the merge-base, 0 on the branch, over the 4 Markdown files and 2 scripts under `skills/watch`).

**Hypotheses**, written before reading the [fixer's build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd152732-dee5-4745-923d-94e95131531f/b717fc54-c43b-41c1-8599-84aef4c19a47). 3 of 3 refuted; 1 adjacent finding (Note 1).

1. The quoted message differs from the script's by a byte (quote style, parenthesis): refuted, `grep -F` match.
2. Another file under `skills/` (SKILL.md, events.md, responding.md, work) still promises or depends on a polling fallback: refuted by grep.
3. README sizes wrong after the edit: refuted, check-sizes passes.
