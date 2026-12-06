# Review walk: fix-hidden-keys at a6f1b998

Hypotheses written after reading the card body, counsel's plan and the diff, before opening the fixer's record and attachments.

- **Context**: card body, all nine thread comments, the heal card's body (its two shape tables, part 2's test table), counsel's plan 476e087d and the START record read. LINKED CONTEXT real: the comment card's `hide_commented` is the hiding means used (span name blanked); no sibling work duplicated.
- **Diff from the merge-base**: merge-base `1457fde0`, head `a6f1b998` read off the branch. `lib.sh` +96/-2 (HIDDEN_KEYS_PY between `COMMENT_RULE_EOF` and `compact_fm`, inside counsel's range `frontmatter_of`..`union_labels`), `docs/scripts/lanework.md` one row, `tests/smoke.sh` +64 at the tail of `sec_lease`. `heal-board.py` and `lease.sh`: empty diff.
  - main moved to `e0139ecd` (guide floor 130) since the base: its `lib.sh` hunk is at `guide_version` (line ~195), outside the range; `git merge-tree` of main and the branch is clean. Back if not fired. Main's smoke also updates the Lease board's guide line, so the new cases run on the landing branch against floor 130 (lead's full run).
- **Correctness vs done-when**: every shape in the body's table plus the heal card's tables reaches `compact_fm` unchanged on the branch; healthy keys beside faulty ones still compact; patched reader functions restored; guard errors hide the key and the write lands; no script-written key hidden. Four shapes remain as the docs row says (see Notes).
- **Project conduct**: separate red and fix commits, plain messages, paths staged explicitly; no `heal-board.py` edit; no `__pycache__` (all runs `python3 -B`). No "assume Y".
- **Both paths**: the lease path (stake, renew, release) and the filing path (`found-board.sh --index`) both covered by smoke; a lane's own key never reaches compaction (body). CRLF covered by my population run.
- **Fail-before**: FIXER RUN (record fade01ff) plus OWN RUN at the function level: the 19 smoke shapes extracted from `tests/smoke.sh` at `a6f1b998` and fed to `compact_fm` from the base tree and the branch tree on throwaway files: base rewrote 19 of 19, branch left 19 of 19 byte for byte, exit 0 both. `tests/smoke.sh` not run, per the lead's instruction.
- **Test adequacy**: one contiguous block at the tail of `sec_lease`, helpers `hkey`/`hkv` local, cases asserted by bytes (would fail if the fix were wrong: E2 holds), validator verdict compared, the lease landing checked per write; pins green at both ends per the record.
- **Blast radius**: matches counsel's plan exactly (three files, the named ranges).
- **Population**: own run, in-process base (`heal_layout` without the guard) against branch (with it), every `index.md` under `Boards/`, `tests/`, `skills/` of the main checkout's working tree, each as LF and as CRLF: 3257 files, 6510 reads, 4 unreadable, 132 base compactions, 0 hidden, 0 differ. Control in the same harness: a seeded stray-line card, hidden by test 1 and different from base in both LF and CRLF. App-writes fixtures (7 files x LF/CRLF): 0 hidden, 0 differ. History blobs not re-run (fixer's run 1 has them).

## Own repros (compact_fm, base tree vs branch tree, throwaway files)

False-hide attack, base and branch write the same bytes (none hidden): `a:b`, an `https://` URL with `?y=1`, a `lanework://` link, a timestamp in a map, quoted `"@x"` and `"x: y"`, `[]` and `{}` values, a bare `-` with a block under it, `labels: # note` above a block, quoted keys `"a b"` and `'c'`, spaced keys `a b`, non-ASCII `café` and `日本`, `a#b`, `10:30`, `C:\x`, a tab after spaces before a key (`  \tb: 2`, written as base does).

Missed-loss attack, hidden on the branch (base rewrote): `text` and `"text"` in one block entry and in one flow; `a` and `'a'`; `a` and `a ` (padded); `"a"` and `"\u0061"`; `1` and `"1"`; a key twice at depth three; twice in a list of maps inside a map; twice in a flow inside a block entry; twice in a block entry's flow value (`kind:` twice); twice at depth two under a list; a tab line after an entry, at column 0 and after spaces; `a: x:<TAB>y` (libyaml refuses it: ScannerError).

Missed, rewritten on both sides as before:

- `tags:\n  \t- "k: v"` -> `tags: {"- \"k": "v\""}`; `labels:\n  \t- {text: a}` -> `labels: {"- {text": "a}"}`. libyaml: ScannerError. Validator: `labels` fails before (unparseable-yaml) and after (type), so the signal stays there; an unknown key would pass after.
- `tags:\n  - - x\n  - y` -> `tags: ["- x", "y"]`. libyaml `[['x'], 'y']`. Validator passes before and after: a silent change of meaning.
- `icon: {glyph: star,\n  junk here\n  tint: x}` -> `{glyph: "star", "junk here tint": "x"}`. libyaml (pure and C) refuses; the board validator passes it before and after. Text kept.
- `tags:\n  - foo\n\n    bar` -> `["foo bar", ...]` (libyaml `foo\nbar`): the body pins a blank line inside a value as compacted.
- `[? a, b]` one line: already compact, not rewritten; wrapped would be.

Guard error and leakage: a quoted item `"x\uZZZZ"` and a 1500-deep flow nest under `extra`, beside a healthy list: `hide_unread` -> `{'extra': [0]}`, all five patched functions (and `inline`) identical to the originals after the call, `heal_layout` compacted the healthy key, `extra` byte for byte.

Hostile stamp identities: name, model and session each `a: b`, `a:`, `%x`, `@x`, a backtick, `-x`, `x#y`, `a:b`, `日本`, written through `by_of` into `modified` and a 3-line `claimed`: 9 files x LF/CRLF, base and branch both compact `claimed`, 0 hidden, 0 differ. `yaml_quote` quotes every one of them, so tests 4 and 5 never see them.

Seen, unchanged (base code): `hide_commented` raises `ValueError` on a quoted key-shaped line with a bad escape (`- "\uZZZZ"` directly under the key), so `compact_fm` exits non-zero and `lease.sh`'s write returns 1. Not this card's lines.

## Hypotheses (8, 6 held as no-break, 2 confirmed as limits)

1. Patching `hb.block` misses recursive calls because the reader binds names locally. Refuted: `block`, `scalar`, `inline` resolve through module globals; Flow methods are class attributes.
2. An exception inside a wrapper leaves the patches in place for `heal_layout`. Refuted: try/finally; checked after a ValueError and a RecursionError.
3. Test 1 (`i == 0 and j < len`) misfires on a nested call. Refuted: only the top call and the dash-line sub-block start at 0; population 0 hidden.
4. Test 4 false-hides URLs, timestamps or `a:b`. Refuted: `:` must precede a blank or the end.
5. Duplicate detection misses quoted spellings. Refuted: `split_key` and `Flow` both unquote; `\u0061` too.
6. A script's own stamp trips test 4 with a hostile model. Refuted: `yaml_quote`.
7. A tab-indented first entry still misreads. Confirmed (Note 1).
8. A nested `- - x` still misreads. Confirmed (Note 2).
