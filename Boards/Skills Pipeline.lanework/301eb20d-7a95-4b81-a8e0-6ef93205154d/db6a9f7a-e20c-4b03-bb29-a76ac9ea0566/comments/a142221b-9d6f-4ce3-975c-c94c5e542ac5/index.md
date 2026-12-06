---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:57:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:57:24Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: one branch with the bad-escape card; the guard is widened at three places, each cut where libyaml and the reader part, and every pin of the guard card stays green**

- **Scope**: stands, not moot. On `main` at `4cbe68b5`, `compact_fm` run directly still rewrites every shape the body names. The same faults reach further than the body's list. Measured against libyaml 0.2.5, all rewritten today:
  - **dash**: `- - x`, `- -` alone, `- -<TAB>x`, a flow `[- x, y]`.
  - **`?`**: a flow `[? a, b]` and a block `- ? a` (libyaml reads a mapping). `- ?a` is plain text to both and stays compacted.
  - **tab**: a mapping too, the worst case: `icon:` then `  <TAB>glyph: star` is written `icon: {glyph: "star"}`, so a file libyaml refuses comes out valid.
  - **blank line**: inside any scalar that runs over lines, plain or quoted, block or flow (`[a, "b`, a blank line, `c", d]` loses its line break as well).
  - **stray line**: a plain key of a flow mapping that crosses a line break. A plain value that crosses one (`[a,` / `b` / `c, d]`, written `"b c"`) is read as libyaml reads it and stays compacted.
- **Approach**: in `hide_unread`, by the means already there (the loaded copy's reader functions patched for one read, the key's name blanked, each test reported by number):
  - test 4's list of leading characters gains `-` and `?` where they stand as indicators;
  - test 6: a tab in the leading blanks of any line under the key. Wide on purpose: no writer emits one, and leaving a key is byte safe;
  - test 7: a blank line inside a scalar that runs over lines, and a plain flow-mapping key that crosses a line break.

  The exact edge of each test is the one the fuzz proves, not the wording here.
- **Not**:
  - Not hiding every key with a blank line in it, nor every wrapped scalar: a blank line between entries, a plain value wrapped over two lines and a flow value over lines are pins of [the guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7) and stay compacted.
  - Not a YAML library as the judge at run time (ruby, PyYAML): a dependency on every lease renewal. It stays in the proof.
  - Not `heal-board.py`, `uncomment` or `union_labels`.
  - Not an escape that decodes to a control character (`"\u0000"` is written `" "`): that is `emit_str` in the port, another fault, not folded in.
- **Split and order**: one worker, one branch from `main`, shared with [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925): that card's commit first, then the red cases here, then this fix. Files: `skills/lanework/scripts/lib.sh` (`HIDDEN_KEYS_PY`, its comment block, the `compact_fm` comment), `docs/scripts/lanework.md` (the `compact_fm` row), `tests/smoke.sh` (the guard's block in `sec_lease`). Never beside a branch that edits `lib.sh` between `frontmatter_of` and `union_labels`.
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial, opus: every script sources `lib.sh`, and the fault is persisted text changed. Attack each new edge for a false hide (`- ?a`, `[-]`, `{a: -}`, a label `-x`, a tab inside quoted text or between `key:` and its value, a blank line between entries or after a comma, a one-line flow key with a blank in it) and for a miss beside it (the tab on a second or last line, under a nested mapping, `- ?` alone, a blank line inside a quoted flow key).
- **Verify**:
  - Red first, by real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape under Scope: the key's lines byte for byte, the lease landed, exit 0, the validator's verdict unchanged.
  - Pins, green at both ends: the guard card's pins, and each shape Scope says stays compacted.
  - The three proof runs of [the guard card's build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/fade01ff-c388-4c12-986a-7720bb9572dd), with its attached harness, base = `main`: population 0 files differ and 0 hidden; re-layout 0 hidden; fuzz with tabs, leading `-` and `?`, blank lines and wrapped scalars in its alphabet, the count of documents holding each stated (0 proves nothing). No false hide. One accepted hide, counted apart: a tab-led continuation line inside a flow value. Each limit the fuzz still lists goes into the docs row.
  - The docs row: "`:` before a blank or tab", and its "what is left" rewritten to what the fuzz shows.
  - `tests/scope.sh main` names `full`: owed once, on the landing branch.
- **Open calls**: none
- **Back if**:
  - a test can be had only by turning a pin of the guard card, or by editing `heal-board.py` or `uncomment`
  - the population run hides a key that compacts on `main`
  - the fuzz lists a new limit that turns a file libyaml refuses into a valid one
  - `main` moves inside that `lib.sh` range
