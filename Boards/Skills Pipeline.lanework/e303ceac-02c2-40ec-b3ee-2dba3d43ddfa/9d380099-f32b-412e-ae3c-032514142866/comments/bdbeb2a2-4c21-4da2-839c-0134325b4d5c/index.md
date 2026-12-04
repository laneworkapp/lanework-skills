---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:33:22Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:33:22Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Evidence** (fixer): branch `card/guide-gate` at `f0f5b45a` (tests `94194e72`, fix `f0f5b45a`), on main `25b00107`.

- PASS-AFTER, one `--only` run each: `lint_ask` 18 passed (14 before the new case), `post_comment` 14 passed (10 before), `discovery` 47 passed (failed at its case 12 before).
- Readers and wording, unchanged counts: `static` 6, `headers` 3, `lint_waiting` 23, `arm_pass` 43, `migrate` 13 passed. `check-refs`: 287 references, 0 missing. `check-sizes`: 61 rows, 0 wrong (README rows for `writing.md` and migrate `rules.md` updated).
- Control for the settle staging: the lib.sh fix with the old `cp ... || true` staging gives exit 1, `newest ask is <the keyed ask> and the record has no answer to it`; with the empty-file staging, exit 0 and the record in reply to the newer key-less `@` ask.
- Shape: `lib.sh` `guide_absent`, `guide_gate <board> <min>` (number at or above, else true only with no guide file), `guide_words`; `key_only_asks`, `waiting_lists_ok`, `ask_handle` call `guide_gate`. `cite_enabled` and `relations_enabled` untouched.
- Left out: the folded card's repeated-`--for` dedupe (only the refusal wording is in this card's Files and START scope).
