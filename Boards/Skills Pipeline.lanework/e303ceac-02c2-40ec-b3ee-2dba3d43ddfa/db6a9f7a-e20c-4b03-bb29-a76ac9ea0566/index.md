---
schema: 1
kind: card
title: "The compaction guard misses five groups of lossy shapes: a dash item, a ? item, a tab in a line's blanks, a blank line or a stray line in a wrapped value"
order: 256000
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T11:50:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T19:09:17Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A script write leaves a frontmatter key as written when the reader would take it for something it is not, in the five shapes the guard of [the compaction-guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7) still lets through, and the docs row says what the guard does.

## What is wrong

`compact_fm` run directly on a throwaway file, as `lease.sh` runs it at every stake, renew and release (`compact_fm "$stage/index.md"`). Each file below is rewritten on `main` (`4cbe68b5`), exit 0, from a read that differs from libyaml 0.2.5's. Layouts matter: a flow on the key's own line that is already one line stays as written, so the red cases use the block, wrapped and nested forms.

Lines of a key are shown joined by ` / `; `(blank)` is an empty line; `<TAB>` a tab.

| Shape | Written today | libyaml |
|---|---|---|
| `tags:` / `  - - x` / `  - y` | `tags: ["- x", "y"]` | `[["x"], "y"]` |
| the same with `  - -` alone; with `  - -<TAB>x`; a `- - y` under `- x:`; a wrapped `tags: [- x,` / `  y]`; a nested `- [- x, y]` | `["-", "y"]`, `["-\tx", "y"]`, `[{x: ["- y"]}]`, `["- x", "y"]`, `[["- x", "y"]]` | a nested list; the tab, the wrapped flow and the nested flow refused |
| `tags:` / `  - ? a` / `  - b`; with `  - ?` alone; a wrapped `tags: [? a,` / `  b]`; a nested `- [? a, b]` | `["? a", "b"]`, `["?", "b"]`, `["? a", "b"]`, `[["? a", "b"]]` | a mapping `{a: null}` |
| `tags:` / `  <TAB>- "k: v"` (a tab after spaces, the first entry) | `tags: {"- \"k": "v\""}` | refused |
| `icon:` / `  <TAB>glyph: star`; `icon:` / `  glyph: star` / `  <TAB>tint: red`; `icon:` / `  a:` / `    <TAB>b: c` | `icon: {glyph: "star"}` and the like: a file libyaml refuses is written valid | refused |
| `tags:` / `  - a b` / (blank) / `    c`; `icon:` / `  glyph: a` / (blank) / `    b`; `tags: [a, "b` / (blank) / `  c", d]` | `["a b c"]`, `glyph: "a b"`, `["a", "b c", "d"]` | the line break stays in the scalar |
| `icon: {"a` / (blank) / `  b": 1, c: 2}` (a quoted flow key over lines) | `{"a b": 1, c: 2}` | refused |
| `icon: {glyph: star,` / `  tin` / `  t: x}` (a plain flow-mapping key over a line break) | `{glyph: "star", "tin t": "x"}` | refused |

- A nested `- - x` is the worst: the validator passes the file before and after, and the meaning changes.
- A tab after spaces on a mapping line is rewritten at any line, not only the first. On a list only the first entry is: a tab on a later list line, or a tab with no spaces before it, is already left (test 1).
- Measured on `main` and found different from the earlier records: a one-line flow on the key's own line (`tags: [- x, y]`, `tags: [? a, b]`) is left as written; a blank line inside a quoted scalar in a block (`- "b` / (blank) / `    c"`) is left; a plain value wrapped over lines in a flow (`[a,` / `  b` / `  c, d]`) is read as libyaml reads it. These are pins, not misses.
- The docs row of `compact_fm` says the guard fires on "`: `"; the code also fires on `:` before a tab.

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/db6a9f7a-e20c-4b03-bb29-a76ac9ea0566/a142221b-9d6f-4ce3-975c-c94c5e542ac5): widen `hide_unread` at three places, by the means already there (the loaded copy of `heal-board.py`'s reader patched for one read, tests reported by number). Not a YAML library, not `heal-board.py`, `uncomment` or `union_labels`, not the control-character escape ([its Issue](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc)).

- **Test 4** gains the leading `-` and `?`. A plain scalar the reader took, starting `-` or `?` followed by a blank, a tab or nothing (`- x`, `-`, `?`, `? a`), hides the key. Inside a flow value `-` alone is text (`[-]`, `{a: -}` stay), `-` with a blank after it is the shape, and `?` is an indicator whatever follows (`[?x]` is a mapping to libyaml). That needs to know which plains came from `Flow.value`: record them in the existing `w_value` wrapper. `- ?a`, `- -x`, a label `-x` stay text.
- **Test 6**: a tab in the leading blanks (spaces, then a tab) of any line under the key past its first. Wide on purpose: no writer emits one, and leaving a key is byte safe.
- **Test 7**: (a) a blank line inside a scalar that runs over lines, (b) a plain or quoted flow-mapping key that crosses a line break. A blank line between entries or after a comma is no scalar.
  - One way that held in a scratch prototype: a second read of the key's lines where each continuation line's `strip()` (the only call the reader's join loops make on a line object) returns a marker first, a carriage return when a blank line preceded it, a line feed otherwise, through a `str` subclass. Both are blanks to the flow reader, so it steps over them at a token start. Fire when a string read holds a carriage return (a blank inside a scalar) or a mapping key holds either (a key over a line). A `ParseError` on that read is no fire.
  - `hide_unread` must hand `judge_key` the blank-line information it now drops (`content` filters blanks out): keep a flag per line. The worker may find a simpler way; the pins and the fuzz decide.
- The exact edge of each test is the one the fuzz proves, not the wording here. A guard error still hides the key, as 0.
- The docs row: "`:` before a blank or tab", the new tests named, and "what is left" rewritten to what the fuzz shows.

## Files

- `skills/lanework/scripts/lib.sh`: `HIDDEN_KEYS_PY` (`judge_key`, `hide_unread`), its comment block ("Five tests" → seven) and the `compact_fm` comment. Nothing else in the file.
- `docs/scripts/lanework.md`: the `compact_fm` row.
- `tests/smoke.sh`: the guard's block in `sec_lease` (`hk_keys`, `hk_names`, `hk_texts`, the pins `hp_*`). `hkey` stops at a blank line, so a blank-line case needs its own reader of the key's lines (the whole file compared, or `hkey` told to run on through blank lines).
- The change lands on [the bad-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/aef56b99-d072-4d39-a6d4-76c94877e925)'s branch, on top of its commit: one worker, one branch from `main`.

## Verification

Red first, on the branch's first commit after the bad-escape commit.

- Real `lease.sh stake`, `renew` and `release` on a throwaway board, one card per shape: every row of the table (nested dash in its five forms, `?` in its four, the tab on a list and on a mapping at the first, a later and a nested line, a blank in a plain block scalar, in a quoted flow and in a flow key, a stray flow key). Each: exit 0, the lease landed, the key's lines byte for byte, the validator's verdict unchanged.
- Pins, green before and after: every pin of the guard card (`pa` to `pn` and the faulty-shape cases); `- ?a`, `- -x`, `[-,` / `  a]`, `{glyph: -,` / `  tint: x}`, a label `-x`, a tab inside quoted text, a tab between `key:` and its value, a blank line between entries, a blank line after a comma, a one-line flow key with a blank in it, a plain value wrapped over two lines in a block and in a flow: all written as on `main`.
- The three proof runs of [the guard card's build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/fade01ff-c388-4c12-986a-7720bb9572dd), with the harness attached there, base = `main`: population 0 files differ and 0 keys hidden (the bad-escape commit too); re-layout 0 hidden; fuzz with tabs, a leading `-` and `?`, blank lines and wrapped scalars in the alphabet, the count of documents holding each stated (0 proves nothing), 0 false hides under libyaml and the system ruby's. One accepted hide, counted apart: a tab-led continuation line inside a flow value, a quoted scalar or a wrapped plain scalar (libyaml reads those; test 6 hides them). Each limit the fuzz still lists goes into the docs row.
- A prototype of the three widenings in scratch ran 24000 generated documents (tabs, blanks, wrapped lines, `-` and `?` items): 3754 rewritten on `main` with a changed or newly valid read, all hidden; no false hide; 494 accepted tab hides. That is a hint, not the proof.
- `bash -n`; `heal-board.py` unchanged against `main`; `tests/scope.sh main` names `full` (`lib.sh`): owed once, on the landing branch.

## Done when

- Every shape in the table is left byte for byte with the lease landing, every pin holds, the proof runs show no false hide, and the docs row says "`:` before a blank or tab" and what is left.

## Risks

- A tab-led continuation of a flow value, a quoted scalar or a wrapped plain scalar is valid YAML and now stays as written: the one accepted hide. A key left as written is byte safe.
- The tests sit over a hand-written reader: a shape they do not name may remain.
- Never beside a branch that edits `lib.sh` between `frontmatter_of` and `union_labels`. None does on `main` now (checked: the live branches touch `lib.sh` elsewhere or not at all). In Approved, [file-card and UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) adds a helper to `lib.sh` outside the range and [lease.sh and a non-UTF-8 byte](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0) leaves `lib.sh` alone; [the Active cut-the-text card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) also touches `lib.sh` comments and `smoke.sh`: rebase the branch on `main` before the full run.
- Back to counsel if a test can be had only by turning a pin of the guard card or by editing `heal-board.py` or `uncomment`; if the population run hides a key that compacts on `main`; if the fuzz lists a new limit that turns a file libyaml refuses into a valid one; if `main` moves inside that `lib.sh` range.

## Open calls

None.

## Recommendation

Build: a routine lease write changes the meaning of a card's key (a nested list into text, a refused file into a valid one) with no sign (sonnet to build, one branch with the bad-escape card; adversarial review at opus for the branch).

## Source

Found by the fixer and the adversarial reviewer of the guard card ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/920165e4-5643-4540-be01-43b90af4690b), notes 1 to 3; [closing record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7/f9ac2eba-c032-4286-991f-e017609f1733)).
