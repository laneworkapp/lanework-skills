---
schema: 1
kind: card
title: "A smoke check in board_writes never runs: has_bom is called where lib.sh is not loaded"
order: 37888
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T09:59:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
In `tests/smoke.sh`, `sec_board_writes` calls `has_bom` where `lib.sh` is not loaded, so the "remedy" case can never fail on a surviving mark. A smoke run prints `has_bom: command not found` twice (C and UTF-8).

## What is wrong

- **Repro**: `bash -c 'has_bom x'` prints `bash: has_bom: command not found`. In the case after "a marked card is refused with the heal as the remedy", the line `has_bom "$(ls "$BHW"/*/"$BHI"/index.md)" && { echo "heal-board.py --apply left the mark on the card ($L)"; exit 1; }` exits 127 on the call, the `&&` skips the failure branch, and nothing is checked.
- **Effect**: a false green. No real failure hides today, because the next line's `move-card.sh` refuses a card that still carries its mark. Came in with commit ef68470e.
- **The stated fix is wrong**: `bomlib has_bom` would exit 127 the same way. `bomlib` is defined inside `sec_founding` (the line `bomlib() { bash -c 'source "$1"; shift; "$@"' ...`) and each section runs in a subshell of its own, so it does not exist in `sec_board_writes`.
- **Sweep** (asked for in the first comment): every other bare `lib.sh` function call in `tests/smoke.sh` sits in a sourcing subshell (`( . "$SK/lanework/scripts/lib.sh"; ... )`, as `gv`, `esc`, `ko` and the `sec_cite_as`, `sec_plan` and `sec_braces` cases do). This is the only instance; no helper defined inside one section is called from another.

## Proposal

In that case's loop, call `has_bom` through a subshell that sources `lib.sh`, and assert both sides:

1. Before the heal (after the `bom_refused` line), the card must carry the mark: `has_bom` true, else fail with "the marked card does not carry the mark before the heal ($L)".
2. After `heal-board.py --apply`, the mark must be gone: the existing message.

A helper that cannot run now fails the first assertion instead of reading as "no mark". Hold the path in a variable so both calls name the same file. Define the one-line helper inside the section (`hb() ( . "$SK/lanework/scripts/lib.sh"; has_bom "$1" )`), beside its use.

**Not** hoisting `bomlib` to the top-level helpers: right in itself, but a line outside every section makes `tests/scope.sh` say `full` for a two-line fix. **Not** a static check for undefined helpers in `sec_static`: one instance does not pay for a bash parser.

## Files

- `tests/smoke.sh`: `sec_board_writes`, the case after "a marked card is refused with the heal as the remedy" gains the helper and the before-heal assertion, and the after-heal line calls the helper. No other file.

## Verification

- **Fail-before**: on main the run's stderr holds `has_bom: command not found`; with the heal line removed in a scratch copy of `tests/smoke.sh`, the case fails only later, at the `move-card.sh` after the heal; after the fix it fails at "left the mark", the check this card exists for.
- **Pass-after**: `tests/smoke.sh --only` the sections `tests/scope.sh main` names for the landing branch passes, in both locales, and the run's stderr has no `command not found`.
- `tests/scope.sh --check` stays clean (the map already treats `lib.sh` as full).

## Done when

- The case asserts the mark present before the heal and absent after, through a helper that runs.
- The run's stderr holds no `command not found`.
- With the heal line removed in a scratch copy, the case fails.

## Risks

- Low. One section, test-only. If the helper is mistyped the first assertion fails loudly, which is the point.

## Open calls

None. Settled by the counsel record: the call stays in the section, `bomlib` is not hoisted, no static check.

## Landing

One worker (sonnet), one landing branch with [Smoke fails commit_board when started under nohup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428): same file, one run for both. Standard review. Expected scoped run: `static`, `board_writes`, `commit_board` (confirm with `tests/scope.sh main`; back to the lead if it names `full`).

## Recommendation

Build, with the counsel's form of the fix (a sourcing subshell, not `bomlib`), batched with the nohup card.

**Found by**: the adversarial reviewer of card 796fa76d, measured at the merge-base.
