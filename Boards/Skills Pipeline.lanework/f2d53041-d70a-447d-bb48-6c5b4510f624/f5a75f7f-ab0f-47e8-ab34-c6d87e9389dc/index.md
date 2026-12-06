---
schema: 1
kind: card
title: "A comment inside a multi-line brace value is read as part of a key name"
order: 2048
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T16:38:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:11:39Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A comment inside a `{…}` or `[…]` value written over several lines is read as a comment, as the app reads it, so no heal writes it into the file as part of a key or an item.

## What is wrong

The reader joins the value's lines with a blank before it parses them, and its flow parser has no comments. Measured on throwaway boards with main's `heal-board.py` (heal v10) and this board's healer (v11), which read every shape below alike.

| written | read today |
|---|---|
| `{glyph: star, # why`, then `tint: x}` | keys `glyph` and `# why tint` |
| `[a, # why`, then `b]` | items `a` and `# why b` |
| `tint: x # why`, then `}` on its own line | `tint` is `x # why` |
| the same comment in a nested map, under a block list item or under a block key | the same wrong key |
| a comment holding a quote, or a tab before the `#` | the same wrong key |
| a comment holding `}` or a comma | the value does not parse |

- A comment on a line of its own is already read rightly.
- The real key after the comment is lost. A lost `tint` is gone from the icon, and a lost `kind` leaves a label with a `# why kind` key instead. The board's validator passes the wrong `icon` key.
- A heal writes the wrong reading into the file (H17 on any key, H09 on a label entry).
- Script writes do too, with no heal run. Guarding them is [the script-write guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1)'s work:
  - `lease.sh` compacts the whole card on `stake`: the first shape in `icon` became `{glyph: "star", "# why tint": "x"}`. `renew` and `release` use the same write (by reading).
  - `file-card.sh` into a lane whose `card-defaults.labels` is the list shape filed a label named `# why b`.
- `label-card.sh` on a commented `labels` value comes out right: `union_labels` takes the comments out itself, with `uncomment` in `lib.sh`.
- A value that does not parse once read leaves the whole file unhealed with a skip line only where a rule reads that key (`icon`, `labels`). On any other key nothing is printed.

## Proposal

Inside a flow value, a `#` outside quotes opens a comment that runs to the end of that line when it stands at the start of a line, after a blank, or straight after `{`, `[` or `,`. This holds in `{…}` and `[…]`, nested, after the last entry, on a line of its own, and in a flow value under a block list item or a block key. It is how the app's parser reads it (libyaml 0.2.1, probed through Ruby).

- The comments come out line by line, before the lines are joined. `uncomment` in `lib.sh` already does this and read every shape in the table rightly in a prototype on a copy. It moves into `heal-board.py`, takes the no-blank rule as it moves, and the script paths call it there.
- A value the app cannot parse once the comment is out is left as written. The flow parser also has to refuse a plain value holding `: ` inside `{…}`. Without that, `{color: #ff0000,` then `b: 1}` would be written as `color: "b: 1"` (measured on the prototype).
- Not refusing the whole commented value: the app reads it well, and a refusal would leave it unhealed for good.
- What a rewrite does with the comment once it is read belongs to [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) and [the card for the other values](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81), not to this one.
- The merge skill's own reader is [a card of its own](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be).

Two parts, in order, following the ruling on the labels card that the app's healer changes first. On a board the app has opened, only the app's healer runs, and a port ahead of it would differ from it at the same heal version.

1. **The app's healer** takes the whole reading, so the port has something to match: the comment rule, the `#` straight after `{`, `[` or `,`, and the refusal of a plain `{…}` value holding `: `. That is work for a card of its own on the app's board, apart from [the app card for the comment change](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/7afbb903-c3ad-407c-9cf1-7075cf7384be). It needs no ruling on comments and can ship first. No such card was found on the app's pipeline board.
2. **Here**: the same reading in `heal-board.py`, at the heal version this board's healer then states. Gate: this board's healer, run on a throwaway card holding the first shape, writes no `# why tint` key. v11 writes it.
   - It comes after [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), which brings the script to v11.
   - It lands before the labels port or with it. Where one heal version carries both, one fixer takes both, this one first.
   - It lands after [the script-write guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1), which waits on nothing.

One worker, sonnet, adversarial review: every script loads this reader through `lib.sh`, and a wrong reading is written into files.

## Files

- `skills/lanework/scripts/heal-board.py`: `uncomment` arrives with the no-blank rule; `Doc.get` and `Doc.last` use it in place of the whole-comment-line filter; `Flow.mapping` refuses a plain value holding `: `; `HEAL_VERSION`.
- `skills/lanework/scripts/lib.sh`: [the script-write guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) lands first. This port then moves `uncomment` into `heal-board.py`, with the script paths calling it there. The compaction guard stays.
- `CLAUDE.md`: the heal stamp.
- `docs/scripts/lanework.md`: the `H17` row says that a comment trailing a line inside a value does not leave it alone.
- `tests/smoke.sh`: the cases below.

## Verification

Heal cases are `heal_pair` cases, so they run beside the board's healer once it passes the gate. Each fails before the change unless marked.

- Each shape in the table reads with its real keys and items only, and a heal writes no key or item holding a `#`.
- `{a: 1,#c` then `b: 2}` reads `a` and `b` only.
- The same with the `#` straight after `{`, and straight after `[`: only the real keys and items.
- A `#` inside quotes, and one inside a word (`color: a#b`, `x#c`), stay part of the value (passes before and after).
- A quoted scalar over two lines holding ` #` is unchanged (passes before and after).
- A comment on a line of its own: read rightly, and H17 leaves the key (passes before and after).
- `icon: {glyph: star, # why tint: x}` on one line does not parse: a skip line, the file as written.
- `{color: #ff0000,` then `b: 1}`, and `{a: 1 # why` then `b: 2}` with no comma: the file is left as written.
- `label-card.sh` on a commented `labels` value still ends right (passes before and after).
- The full `tests/smoke.sh` passes (both scripts are `full` rows in `tests/scope.sh`), with no side-by-side skip note.

## Done when

- No case above puts a key or an item holding a `#` into a file by heal.
- This board's healer and the port give the same dry run, files and records on the heal cases.
- `HEAL_VERSION` and the `CLAUDE.md` stamp state the board healer's version.

## Risks

- Until the app moves, both healers keep writing the wrong key. Script writes are guarded by [the script-write guard card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1).
- Once read rightly, a heal's rewrite (H17) drops such a comment without a word, as it does a trailing comment today, until [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7)'s change lands.
- A comment on the key's own line inside a value still open (the first shape) is inside the value, and a rewrite does not carry it: `key_comment` returns nothing there. Follow-up records on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) and [the card for the other values](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) give each body its one line.
- The refusal also reaches a value with no comment: `{a: b: c}` reads today as `b: c` and will not parse after. libyaml refuses it too.
- A card with an unquoted `color: #ff0000` inside `{…}` reads today and will not parse after. libyaml refuses it too.
- A quoted scalar whose continuation line starts with `#` fails to parse today and will read whole.

## Open calls

None of its own. The order against the app follows the ruling on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7).

## Recommendation

Build: a person's note turns into a wrong key and the real key is lost.

## Source

Found while shaping [A heal drops comments inside values it rewrites outside labels](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81); ruled its own card by counsel there.
