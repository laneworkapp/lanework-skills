---
schema: 1
kind: card
title: "migrate-asks reads the waiting key only as waiting or waiting :"
order: 35840
labels:
  - {text: "migrate", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T09:24:07Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:33Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
`migrate-asks.py` does not find the comment a card is waiting on when the card spells the key `"waiting":` or `'waiting':`, so an old question to a named handle with no options is left unconverted.

## What is wrong

`waiting_comment` in `skills/migrate/scripts/migrate-asks.py` finds the key with `re.match(r"waiting\s*:", ln)`. The validator and the app read `"waiting":` and `'waiting':` as `waiting`. Repro on main, the function loaded from the script, one card per spelling, each with a `comment` uuid:

| spelling of the key | `waiting_comment` |
|---|---|
| `waiting: {comment: <uuid>}` | the uuid |
| `waiting : {comment: <uuid>}` | the uuid |
| `"waiting": {comment: <uuid>}` | None |
| `'waiting': {comment: <uuid>}` | None |
| `"waiting":` with `comment: <uuid>` on the next line | None |
| `waiting: {comment: <old>}` then `"waiting": {comment: <new>}` | `<old>` (the app reads the last entry: `<new>`) |
| two plain `waiting` keys, `<old>` then `<new>` | `<old>` |

Effect: the reverse of what the first version of this card said. Nothing is converted that should not be. `convert` takes `waiting` only on one path, a comment with no options that opens with a named handle (the rules row "opens with a named handle, the comment's own card has `waiting.comment` = this comment"). With `None` it returns nothing: the open ask stays an old question, with no `convert` line and no `skip` line, so the dry run never says it was passed over. Asks with options and `@anyone` asks never read `waiting`. A card with two `waiting` keys picks the first entry's id where the app picks the last, so a comment named only by the last entry stays as it was, and one named only by the first converts.

The shell readers take the key from `FM_KEY_FN` in `lib.sh`; this reader is Python with its own pattern. [The Python restamps card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) rules one key function per Python script and no shared module; this card does the same here.

## Proposal

- One small function in `migrate-asks.py`, `fm_key(line)`, mirroring `fm_key` in `lib.sh` (`FM_KEY_FN`) with a comment naming it: the text before the first colon, blanks before the colon dropped, one pair of quotes round it dropped, `""` with no colon, a line that starts with a blank never a key. Accepted limit as in `lib.sh`: a quoted key holding an escape matches no key.
- `waiting_comment` tests a line with `fm_key(ln) == "waiting"` in place of the regex. The block-continuation lines (a leading blank or tab, or `- `) and the cut of the comment id stay as they are.
- A repeated `waiting` reads from its last entry, as the validator and `fm_last` do: each `waiting` key starts a fresh segment, and the id comes from the last segment. A last entry with no readable `comment` gives None; an earlier entry is not used instead.
- Not changed: the `ask` test in `convert` (it already takes a quoted and a spaced key), reading awk text out of `lib.sh` (the script reads `lib.sh` for the guide floor only), and any shared Python module.

## Files

| path | change |
|---|---|
| `skills/migrate/scripts/migrate-asks.py` | `fm_key` mirror; `waiting_comment` uses it and reads the last entry |
| `skills/migrate/references/rules.md` | the `waiting` row of the Conversion table, and the "Cards are read for `waiting` only" line: any spelling the validator takes, the last entry |
| `docs/scripts/migrate.md` | the Reads row: same few words |
| `tests/smoke.sh` | cases in `sec_migrate` |

`docs/skills/migrate.md` ("its card's `waiting` points at that comment") needs no change.

## Verification

On a throwaway board in `sec_migrate`, red in its own first commit, green after the fix:

- an old no-options question to a named handle, on a card with `"waiting":` and one with `'waiting':`, each in flow and block form: planned as "ask with no options" and converted
- two `waiting` keys, `<old>` then `<new>`, plain and mixed with a quoted one: the question named by `<new>` converts, the one named only by `<old>` does not
- green before and after: `waiting:` and `waiting :` convert; a named-handle question nothing points at stays untouched with no output; every existing migrate case
- the converted board passes the board validator
- `tests/scope.sh main` names the sections for the change (today `guide_floor`, `label_kinds`, `migrate`, `usage_guard` with static)

## Done when

- `waiting_comment` returns the id for every spelling of the key the validator accepts, and for a repeated key the last entry's id
- the new cases fail on main and pass on the branch, the converted board validates, and the sections `tests/scope.sh main` names pass
- `rules.md` and `docs/scripts/migrate.md` state the spelling and the last-entry rule

## Risks

- Reading the last entry changes the answer on a card holding two `waiting` keys, which the validator already refuses or the app reads by its last. A dry run comes first and a missed read leaves a comment as it was, so the cost is low.
- Another card edits `migrate-asks.py` or `tests/smoke.sh` (the Approved leftovers card touches a comment in the script): either order, a rebase over `tests/smoke.sh`.
- No order against [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) or the Python restamps card: they share only `tests/smoke.sh`, in other sections.

## Open calls

None. Settled by counsel's record: one mirror per script, last entry wins, not merged into the shell card.

## Recommendation

Build, one worker on one branch, sonnet, standard review. Back to Shaping if the last-entry read changes an existing migrate case, another key reader in `migrate-asks.py` takes the plain spelling only, or the Python restamps card lands with a shared Python key function.

## Source

Split from [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), on counsel's call. Plan: counsel's record on this card.
