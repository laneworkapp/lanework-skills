---
schema: 1
kind: card
title: "lint-stamps misses a stamp's inner keys in a quoted or spaced spelling"
order: 242688
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T14:58:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T15:56:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`lint-stamps.sh` finds a future `created.at`, `modified.at` or `waiting.since` under any spelling of the inner key that the validator passes (`{"at": ...}`, `{at : ...}`, a block `"at":` or `at :`, `'since':`), and names the field in its plain form.

## What is wrong

`skills/work/scripts/lint-stamps.sh` reads the inner key of a stamp in two places, and both match the plain word only: `top()` compares the text at a key slot with `name ":"`, and the block branch tests `^[ \t]+name:`. A quoted or spaced inner key is no match, so the stamp is never read. Reproduced on throwaway single-file cards, main `6966f0a5`; the validator passes every card below and prints nothing, and each stamp is in 2099:

| Card holds | Prints today | Wanted |
|---|---|---|
| `modified: {"at": ...}` or `created:  {"at": ..., by: {...}}` | nothing | `modified.at`, `created.at` |
| `modified: {at : ...}` | nothing | `modified.at` |
| `modified: {by: {...}, "at": ...}` | nothing | `modified.at` |
| block `modified:` then `  "at": ...` | nothing | `modified.at` |
| block `modified:` then `  at : ...` | nothing | `modified.at` |
| `waiting: {for: anyone, 'since': ..., comment: ...}` | nothing | `waiting.since` |
| the same card with plain `since:` | `waiting.since` | unchanged |

Neither the app nor the heal writes such a spelling: the app writes a stamp on one line in plain words, and the heal's H17 keeps a stamp's words plain and is never fired by quoting or spacing. No app-written fixture under `tests/fixtures` holds one. It is still worth fixing: the heal leaves such a stamp as written and the validator passes it, so the lint is the only check on a stamp another writer made, and `json.dumps` emits `{"at": "..."}`.

## Proposal

Depends on [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90): that card splices `FM_KEY_FN` into the awk program and sets the key by `fm_key`. This card reuses that function and lands after it, never before (the same lines of the script, the same smoke section, the same docs section). In one batch its branch starts from that card's branch.

One key rule, no second pattern, no edit to `lib.sh`: the inner key is compared by `fm_key`, which drops blanks before the colon and one pair of quotes.

1. **Flow form (`top`).** At a key slot of the outermost mapping (after the opening brace or a depth-1 comma, blanks skipped), test `fm_key(rest of the line from the slot) == name`. When it matches, the value is what follows the first colon of that rest. A quote at a key slot is tested before it opens the quoted-string skip, so `"at":` and `'since':` are read as keys; a quoted string anywhere else is never a key (a value slot, or `name: "at: 2099-..."`). Depth counting is unchanged, so a key one level down (`by: {"at": ...}`) is not the stamp's.
2. **Block form.** An indented line under the current key counts when `fm_key` of the line with its leading blanks removed equals `name`; the value is what follows the first colon. Indentation depth is read as the plain pattern reads it today (not widened).
3. **Both names, all three stamps**: `at` under `created` and `modified`, `since` under `waiting`.
4. **Output unchanged**: `created.at`, `modified.at`, `waiting.since`, whatever the file's spelling. The quote strip and the `Z` compare after the value are not changed. A plain board prints the same bytes.

Accepted limits, as `fm_key` states them: a quoted key holding an escape or a colon is not decoded and matches nothing; a key that only starts with the name (`"attic":`, `atx:`) is no match; a complex key (`? at`) fails the validator and stays unread.

Left out, read and not run: seven other scripts read an inner `at` only in its plain spelling: `lease.sh`, `post-comment.sh`, `post-ask.sh`, `lint-waiting-clears.sh`, `lint-leases.sh`, `arm-pass.sh` and `settle-question.sh`. They are other files, and some gate a write. They belong with [the four readers of a comment's created key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99), which touches four of the same lines; a note goes there naming them. This card does not touch them.

## Files

| Path | Change |
|---|---|
| `skills/work/scripts/lint-stamps.sh` | `top()` and the block branch compare the inner key by `fm_key`; header says the inner key is found in any spelling the validator passes |
| `docs/scripts/work.md` | `lint-stamps.sh` section only: the Reads row and the bullets say the inner key (`at`, `since`) is read in any spelling the validator passes, and the field is named plain |
| `tests/smoke.sh` | `sec_lint_stamps`: the cases below, after those of the outer-keys change |

No edit to `lib.sh`.

## Verification

Red cases first, in their own commit. Cards are single files on a throwaway board (the script takes one); every fixture card passes the board validator; a future stamp is 2099, a past one the clock-relative past.

- Red today, one finding each, exit 1, named `created.at`, `modified.at` or `waiting.since`: `{"at": ...}`, `{'at': ...}`, `{at : ...}`, a quoted inner key after `by` in the same mapping, a block `"at":`, a block `at :`, and `since` in the same spellings under `waiting`.
- Green before and after: each spelling with a past stamp is silent; a future stamp inside a quoted value (`name: "at: 2099-..."`) is silent; a future `"at":` one level down under `by` is silent; a key that only starts with `at` (`"attic":`) is silent; a CRLF card with a quoted inner key reads as the plain one; every existing case in the section; a plain board prints the same bytes.
- `bash -n` on the script; `tests/smoke.sh --only <the line tests/scope.sh main prints for it>` (`lint_stamps` and the sections named with it). The full run is owed on `main`.

## Done when

- Each red case prints its one line and exits 1; each green case stays silent or unchanged.
- A plain board prints the same bytes as before.
- The script header and the `docs/scripts/work.md` section say the inner key is read in any spelling the validator passes.
- `lib.sh` is untouched, and no second key pattern is added to `lint-stamps.sh`.

## Risks

- The block branch and `top()` share the one comparison: a green case that cannot stay silent without a second key pattern sends the card back.
- Lands only on top of the outer-keys change; a different shape of that change moves the splice point and needs the plan read again.
- The seven readers left out still miss the spelling until their card lands; the card says so in its note.

## Open calls

None. Settled by the counsel record: build small, after the outer-keys change, the other readers left to their own card.

## Recommendation

Build, after [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90) lands. Tier: sonnet to build; standard review (the lint writes nothing).
