---
schema: 1
kind: card
title: "The merge reader leaves a comment after a quoted key's colon in a flow value uncut"
order: 247808
labels:
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T09:18:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:28Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The merge script's copy of `uncomment` cuts a `#` straight after a quoted key's colon in a flow value, as `lib.sh` does. **No build of its own: [the reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231) is the build card.** One fixer, one branch, one review, one run; this card's work is the second commit of that branch.

## What is wrong

The two copies of the comment rule (`lib.sh` `uncomment` inside `COMMENT_RULE_PY`, and `uncomment` in `lanework-merge.py`) disagree on one value the app reads. Run on main with `parse_value` and a merge:

| Written | YAML and `lib.sh` | Merge script |
|---|---|---|
| `labels: [{"text":#why` then `a}, x]` | comment cut: `[{text: a}, x]` | not cut: `{text: "#why a"}` written into the key |
| `{'a':#w}` (single-quoted key) | cut | not cut |

The cause: `lib.sh` keeps a flag for "a quote just closed" through the `:` of a quoted key inside a flow value (`start, nh = True, bool(depth and qc)`), so a `#` right after takes a comment. The merge copy clears its `closed` flag at the `:`.

The widening on the thread (block-scalar text, plain values over several lines) is closed by [the reader card's](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231) refusals: `parse_value` raises on both, so the copies never disagree on a value that is read. Measured on a prototype of both cards, over 97,000 fuzzed values the merge reader still reads, no value YAML accepts is cut differently by the two copies; the only differences left are junk YAML refuses (`k: : |- #c`).

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650/12a16902-ff8e-4deb-905a-89a8e4a7ea5f). The second copy stays; one rule is added.

- In `uncomment` of `lanework-merge.py`: inside a flow value (`depth` > 0), a `#` straight after the `:` of a quoted key opens a comment. The flag must be set by a closing quote alone, not by a counted `]` or `}`: `lib.sh` keeps it separate (`qc`), so `[{a}:#w]` stays uncut in both.
- State the contract in both comment blocks: wherever the merge reader reads a value, its comment cut equals `lib.sh`'s; where the copy cannot tell, the value is refused. The `lib.sh` side is a comment line only: no code in `lib.sh` changes.
- **Not**: one shared source (`lanework-merge.py` is installed alone into a clone's git dir, and the `lib.sh` rule leans on `heal-board.py`'s `split_key`); a port of the `lib.sh` holder, continuation and cut-short logic, which only matter for values the reader now refuses.

## Files

- `skills/merge/scripts/lanework-merge.py`: `uncomment` (the rule and its docstring).
- `skills/lanework/scripts/lib.sh`: one comment line above `COMMENT_RULE_PY`, naming the merge copy and the contract. No code.
- `tests/smoke.sh`, `sec_merge`: the cases below, beside the comment-in-a-value block.
- `docs/scripts/merge.md`: the bullet on a comment in a frontmatter value names "straight after a quoted key's colon in a flow value".
- `skills/merge/references/rules.md`: only if it states where a comment opens (it does not today); no change expected.
- `README.md`: Sizes counts, only if a `skills/` file's words change.

## Verification

Cases in the reader card's cases-first commit, red on main.

| Case | On main | After |
|---|---|---|
| Both sides add a label, one side's `labels` holds `[{"text":#why` then `a}` | `{text: "#why a"}` written | read as YAML does: `{text: a}` plus both additions |
| Single-quoted key, and a `}` before the colon (`[{a}:#w]`) | key wrongly holds `#w` / uncut | cut / uncut as `lib.sh` |
| A block scalar holding ` #` text; a several-line plain value whose second line opens with a quote holding ` #` | misread | refused: the later side's lines byte for byte |
| One seeded corpus over both copies | the copies cut differently | every value PyYAML accepts is either refused by `parse_value` or cut the same by both |

- **The corpus** is generated from tokens, not random characters: 300,000 random strings from a plain alphabet found 0 differences on main, because `"a":#` almost never comes up. Tokens must include `"a":`, `"a": `, `'a':`, ` # c`, `|`, `>`, `|-`, `>+`, `{`, `[`, newline plus two blanks, and a quote opening a continuation line. A fixed seed; the case asserts only on values PyYAML accepts, because on values YAML refuses the copies still differ (`k: : |- #c` then a `#` line) and no rule is promised there. It must fail on main (the quoted-key shape is in it) and pass after.
- The `lib.sh` copy is run as `lib.sh`'s own callers run it: source `lib.sh` in a subshell, load `heal-board.py` as `hb`, `exec` `COMMENT_RULE_PY`, call `uncomment`, keep its first return value.
- `bash -n`; the full run on the branch, shared with the reader card.

## Done when

- The quoted-key colon shape is cut by both copies and read as YAML reads it.
- The seeded corpus fails on main and passes on the branch, both copies stating the contract.
- Block-scalar and several-line values are covered by the reader card's refusals, with a merge case each.

## Risks

- The corpus is the only proof the copies agree; a token set that misses a shape proves nothing. The token list above is the floor.
- `lib.sh` is a `full`-row script, so a comment edit there widens the smoke scope: the full run is owed anyway.
- **Back to counsel if**: the corpus finds a value the reader reads and the copies cut differently, outside the three shapes named; the fix needs `lib.sh` code changed.

## Open calls

None.

## Recommendation

Fold into [the reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231): the same functions, the same smoke section, one branch, one review, one run. This card moves with it and closes when that branch lands.
