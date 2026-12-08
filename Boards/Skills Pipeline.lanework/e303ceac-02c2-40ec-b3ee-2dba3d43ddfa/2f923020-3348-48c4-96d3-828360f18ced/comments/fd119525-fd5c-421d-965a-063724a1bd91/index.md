---
schema: 1
kind: comment
created:  {at: 2026-12-06T19:33:30Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T19:33:30Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Plan: part 2, the splice in the module, the lib.sh readers and writers on it, and a gate in front of every writing script.**

- **Splice** (`frontmatter.py`): set or drop a top-level key by its span, every other line byte for byte, the file's line end kept. One quoting function, `quote`: the old stamp rule for a bare value, else double quotes, with every character libyaml will not read back raw written as `\uNNNN`. The new bytes go back through the gate before the rename; refused there, nothing written. CLI `set`, `drop`, `quote`.
- **Writers**: `fm_free <file>...` in `lib.sh`, beside `bom_free`. The first refused file gives `<script>: <path>:<line>: <rule>: <the written form>; nothing written` and 1. Every writing script calls it on the files it writes and decides from, before anything lands. Scanned siblings are skipped and named (`next_order`, `lane_by_title`); `next_cite` refuses, because its answer is written as a name (call 2).
- **Readers**: `fm_value`, `fm_last` (the same thing now: a repeated key is refused), `fm_title`, `scalar_text`, `comment_facts`, `next_order`, `lane_by_title` and `next_cite` read through the module. A refused file prints nothing and is named `unread` on stderr; the return stays 0. `board_index_files` gates every file it lists, so a lint names a refused one `unread` and exits 2.
- **compact_fm, union_labels, union_lane_defaults**: gated first. The heal's layout and label model stay, written through the splice and `quote`. compact_fm leaves a key as written when its new lines would read differently to the validator. `hide_commented`, `HIDDEN_KEYS_PY` and `COMMENT_RULE_PY` go.
- **Input gate**: `input_free` for body files and titles, and UTF-8 in `stamp_args_ok`, in the same message shape.
- **Kept for part 3**: `FM_KEY_FN`, `FM_KEY_AWK`, `BY_KIND_AWK` and `BY_READ_AWK`, which scripts splice; `priorities_of`; the scripts' own key patterns.
- **Tests first**, in `sec_shape`: a table with one row per writing script and a refused rule it writes through today; spliced writes; the re-read before the rename; the repro shapes of the absorbed cards where they still apply. The no-caller case goes. FAIL-BEFORE is recorded, then the change.
- **Verify**: the sections `tests/scope.sh main` names, run with `--only`, never `braces`.
