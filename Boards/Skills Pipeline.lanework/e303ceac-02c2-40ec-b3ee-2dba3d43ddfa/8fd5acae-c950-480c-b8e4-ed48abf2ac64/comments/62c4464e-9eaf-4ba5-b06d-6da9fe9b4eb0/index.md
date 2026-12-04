---
schema: 1
kind: comment
in-reply-to: a192f6db-c873-4cbb-9c15-bdac362f8f49
created:  {at: 2026-12-04T01:36:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-04T01:36:34Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Verdict fixed: both scripts now read the whole `kind` value, in flow and block form.**

- **Fix**: the value after `kind:` is cut at its closing quote, or, bare, at `,` or `}` or the next folded key, then trimmed and lowercased. Same read in `arm-pass.sh` `row()` and `lint-waiting-clears.sh` `comment_row()`.
- **New cases, both sections**: block-form `by` with `kind` before `session` (`human`, `"Human"`: the owner's); `human-bot`, `human2`, `"human x"` (not the owner's); lint also a tab-led value, bare and quoted.
- **FAIL-BEFORE**: at the merge-base scripts both sections fail on the earlier cases. At a4ed780c `arm_pass` fails on the block-form case and `lint_waiting` fails on `human-bot` (silent, NO-QUOTE wanted).
- **PASS-AFTER**: `--only arm_pass` 35 passed, `--only lint_waiting` 23 passed, `check-refs.sh` 0 missing.
