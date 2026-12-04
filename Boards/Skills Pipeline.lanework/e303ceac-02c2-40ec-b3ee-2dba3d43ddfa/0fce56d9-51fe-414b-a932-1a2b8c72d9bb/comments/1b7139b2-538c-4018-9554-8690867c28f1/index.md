---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:39:42Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:39:42Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence, round 2: arm-pass.sh sorts and cuts its comment rows bytewise; the tab-then-`#` shape is pinned**

- **Cases** (`70c0e41a`): `kind: human<TAB># me` added to BKY and AKY. In `sec_arm_pass`, a card in Ideas holds two comments: one has a byte that is not UTF-8 (`\351`) in its first body line, the other in its `session`. The Issues card has an unanswered ask. Run under `en_US.UTF-8` and C: want exit 0 and the Issues `unmarked` row.
- **Fail-before** (measured, the sources at `9a80de5c`): `--only arm_pass` → 49 passed, then `arm-pass.sh under LC_ALL=en_US.UTF-8, a non-UTF-8 byte in an earlier lane's comments: want exit 0 and the later lane's unmarked row, got 2:` / `sort: Illegal byte sequence`. The tab shape already passed there: the fix commit cut it.
- **Fix** (`92ff3908`): the `awk | sort | cut` after `row()` in `skills/watch/scripts/arm-pass.sh` runs all three under `LC_ALL=C`.
- **Other stages** (measured, probe on a throwaway board): a `\351` in each field, earlier lane: body, session, name, `in-reply-to`, kind, the `at` stamp, an `ask` value and an `@` line. `arm-pass.sh` → exit 0 with the same 3 rows under `en_US.UTF-8` and C. `lint-waiting-clears.sh` → exit 1 with the same 3 lines in both, nothing on stderr. Its second awk and the bash `read` loops are unchanged. arm-pass's `[[ > ]]` compares only `uat`, which the strict UTC pattern makes ASCII.
- **Sort order** (measured; the key is the whole row: input field 3 = the raw `created.at`, then the comment uuid, then the path). Canonical `YYYY-MM-DDTHH:MM:SSZ` stamps with lowercase hex uuids sort the same in both. They differ where the stamp is missing or not in that form, or for mixed case:
  - No `at` (an empty key): first under `en_US.UTF-8`, last under C.
  - A stamp with no `Z`, with a space, or with an offset.
  - Uppercase against lowercase: `B1` before `b1` under C.
  - Non-ASCII: `é` after `z` under C.
  - The old order already followed the caller's locale; it is now one order for every caller. It decides only the fields that take the last row with no UTC check: the owner comment for the `comment` line and the session for `unstaked`. The ask and the owner answers to it use the strict stamp, so they are unaffected.
- **Pass-after** (measured): `--only arm_pass` 50 passed; `--only lint_waiting` 24 passed; `--only static` 6 passed.
