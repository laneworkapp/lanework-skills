---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:23:01Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:23:01Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan: smoke cases first, then one `by_kind` in lib.sh**

- **Cases**: one block after the kind loop in `sec_lint_waiting`, one after the kind loop in `sec_arm_pass`. Shapes: block-form `kind: human # me`; `kind: human` then `v2: x`; `name:`, `kind: human`, `v2: x`; `kind: "human<nbsp>"`; each under `LC_ALL=C` and `en_US.UTF-8` → the person. `kind: human#me` → not the person, both locales.
- **Fail-before**: the `--only lint_waiting` and `--only arm_pass` sections at the base `1273b9bc`, cases committed alone.
- **Fix**: `BY_KIND_AWK` (`function by_kind(blk)`) in `skills/lanework/scripts/lib.sh`: quoted cut as today; bare value cut at `,`/`}`, then at a blank followed by `#`, then at the next key (letters, digits, `_`, `-`); trim tab, space and the card's Unicode White_Space set as whole UTF-8 byte sequences; `tolower`. Both callers spliced with it and run under `LC_ALL=C`; their headers name the comment cut and the Unicode spaces.
- **Decision**: the comment cut takes a tab before `#` as well as a space (YAML's blank set; block lines arrive joined by a space, so a tab survives only inside a line).
- **Untouched**: `title_of`, `fm_title`, `scalar_text` and their cases.
