---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:43:23Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:43:23Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: three one-line fixes are built, two listed items are dropped, and the docs line waits for the restamp fix.**

- **Approach**:
    - `migrate-asks.py:121`: take "Cham" out of the comment's script list. None of the 31 code points is Cham; U+AA7B and U+AA7D are already covered by "Myanmar".
    - `docs/scripts/lanework.md`: the `fm_title` row says it reads by the line and key rule of the `fm_value` row, by pointing at that row, not restating it. The awk-fragment list names `FM_KEY_AWK`.
    - `tests/smoke.sh:3572` (`sec_arm_pass`): `arm-pass.sh | awk '… exit }'` reads to the end of its input and prints the first match only. The worker sweeps the section for the same shape; this is the one a pattern search finds.
- **Not**:
    - `|| true` on line 3572: it would also hide a real `arm-pass.sh` failure.
    - The live-lock `kill -0`: no change. The `^exit ` grep beside it catches an early exit, so the check is redundant, not wrong. Dropped from the body.
    - The merge bound: no change. The per-key limit is on record in the review on [the retired-key merge](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7), no shipped text claims the narrower one, and a comment edit in `lanework-merge.py` would contend with six open cards on that file. Dropped from the body.
- **Split and order**: one worker, one branch. It lands after [the restamp keys fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195), which rewrites the same awk-fragment line to name `FM_KEY_FN`. It shares its branch and its run with [the heal order sub-case](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88614853-98c5-4609-9908-8534646bc8d5) (same file, another section). The other four fixes in build touch other hunks of `tests/smoke.sh` only. [The dead virama test](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4) edits `migrate-asks.py` in another function: either order.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: the sections `tests/scope.sh main` names pass. No new smoke case: nothing here changes what a script does. The docs line is read against `lib.sh` as merged.
- **Open calls**: none
- **Back if**: the restamp fix lands with `FM_KEY_AWK` renamed or gone; the sweep finds the pipe shape outside `sec_arm_pass`.
