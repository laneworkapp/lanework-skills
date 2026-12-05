---
schema: 1
kind: card
title: "by_kind misses kind:human with no blank, a quoted next key and a second kind key"
order: 200704
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "watch", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-04T23:52:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:45Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`by_kind` finds and ends a `kind` value by one key rule, so a few hand-written shapes read as the app reads them.

## What is wrong

`by_kind` (in `BY_KIND_AWK`, `skills/lanework/scripts/lib.sh`) finds the first `kind:` with `match(blk, /kind:[ \t]*/)` and cuts a bare value at the next key only when that key is letters, digits, `_` or `-`. Measured on a throwaway board, with the board's validator copy:

| `created.by` as written | validator | `by_kind` today | should be |
|---|---|---|---|
| flow `kind:human` | passes (a key named `kind:human`, no kind) | `human` | none |
| flow `kind:agent` | passes (no kind) | `agent` | none |
| block `kind:human` | refused | `human` | none |
| block `kind: human`, next line `"q": y`, `'q': y` or `.x: y` | passes | the value runs on into the next line | `human` |
| `kind: human x:y` | passes (one value) | `human` | `human x:y` |
| `"kind": human` or `'kind': human` | passes | none | `human` |
| `{subkind: robot, kind: human}` | passes | `robot` | `human` |
| two `kind:` keys in one map | refused (`duplicate key`) | the first | unchanged |

What it does: an owner's reply written with `"q": y` after the kind is not seen (`arm-pass.sh` prints `unmarked`, `lint-waiting-clears.sh` prints `NO-QUOTE`), and a reply written `kind:human` or `kind: human x:y` is taken as the owner's.

Repro: a card with an agent ask and a reply `in-reply-to` it whose `created.by` is one of the shapes, then `skills/watch/scripts/arm-pass.sh <board>` and `skills/work/scripts/lint-waiting-clears.sh <board>`.

None of these shapes is written by the app or by a script.

## Proposal

One key rule in `by_kind`, used both to find `kind` and to cut a bare value:

- A key is a quoted string or a run of non-blank characters, followed by a colon and then a blank or the end of the block.
- `kind` is found as such a key, bare or in either quote, at the start of the map or after a blank, `{` or `,`.
- A bare value is still cut at `,` or `}`, then at a blank before `#`, then at the next key by the same rule.

Two `kind:` keys keep reading as the first. Such a file does not load in the app and the validator already fails it; the header says so. No duplicate detector: counting `kind:` in the joined block cannot tell a key from the same text inside a quoted `name` or `session`.

The header of `BY_KIND_AWK` states the rule. The `arm-pass.sh` header also gets a note on its sort, written from a run: comment rows sort bytewise by `created.at` as written, and a comment with no stamp sorts after every stamped one (measured), so `unstaked` can name it as the latest.

Not changed: how the callers join the block's lines, and the separate patterns `row()` uses for `session`, `name` (`by_val`) and `kind: agent` (`isag`). Those belong to [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9), which builds after this card and reuses the key rule.

## Files

- `skills/lanework/scripts/lib.sh`: `BY_KIND_AWK` and its comment.
- `skills/work/scripts/lint-waiting-clears.sh`: the header sentence on how the kind is read.
- `skills/watch/scripts/arm-pass.sh`: the header sentences on the owner test and the sort.
- `docs/scripts/work.md` (`lint-waiting-clears.sh`) and `docs/scripts/watch.md` (`arm-pass.sh`): one sentence on the key rule where each describes the kind read. The `BY_KIND_AWK` line in `docs/scripts/lanework.md` is checked and stays if still true.
- `tests/smoke.sh`: the rows below, in `sec_lint_waiting` and `sec_arm_pass`.

## Verification

New rows in the existing shape tables of both sections (`BKY`/`BKN`, `AKY`/`AKN`), each under `LC_ALL=C` and `en_US.UTF-8`, red before and green after:

- The owner's: `kind: human` followed by `"q": y`, by `'q': y`, by `.x: y`; `"kind": human`; `'kind': human`; `{subkind: robot, kind: human}`.
- Not the owner's: flow `kind:human`, block `kind:human`, `kind: human x:y`.
- One row in `sec_lint_waiting`: an ask whose `by` is written `kind:agent` is no ask.

Every existing kind row passes unchanged, the `v2:` key and `human#me` rows above all. `tests/smoke.sh --only lint_waiting,arm_pass`, then the whole file.

## Done when

- Every row of the table above reads as its last column says, in both locales.
- No existing smoke case changes.
- Both script headers, the `lib.sh` comment and the docs pages state the same rule.

## Risks

- Between this card and the next one, two hand-written shapes split the two readers of an ask: `arm-pass.sh` still calls `kind:agent` an agent through `isag`, while `lint-waiting-clears.sh` no longer does; and `"kind": agent` becomes an agent to the lint while `isag` still misses it.
- Known limits, unchanged: a plain next key with a space in it (`a b: y`) is cut only at its last word, and `kind:` inside a quoted `name` is still found.
- `discovery/scripts/settle-question.sh` runs the lint on the card it stages, so it follows the new reading.
- [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) edits `lib.sh` and `sec_arm_pass` too. No shared function; never in parallel.
- Order: this card first, then the `session` and `name` card, never in parallel.

## Recommendation

Build: small, no open call, and it settles the key rule the next card needs (one sonnet worker, standard review).

## Source

Notes from the review of [Answer kind read as not the owner's in block-form comment and digit-key shapes, and with Unicode spaces](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0fce56d9-51fe-414b-a932-1a2b8c72d9bb).
