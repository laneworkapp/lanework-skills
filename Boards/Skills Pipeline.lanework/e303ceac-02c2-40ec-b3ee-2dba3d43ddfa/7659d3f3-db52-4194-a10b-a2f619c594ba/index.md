---
schema: 1
kind: card
title: "label-card silently drops a labels line it does not read, on a board with no validator"
order: 234496
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T22:25:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:37:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`label-card.sh` run on a card whose `labels` value it does not read to the end says so and writes nothing, instead of rewriting the list without the unread lines.

## What is wrong

`union_labels` (`skills/lanework/scripts/lib.sh`) parses the `labels` lines with `hb.block` from `heal-board.py` and takes the value without looking at how far the parser got. What it did not read as part of `labels` is left out of the rewrite. On a board with no validator `label-card.sh` then exits 0 and the entry is gone from the card.

Measured on throwaway boards. Every row is invalid YAML, and a board that carries the validator already refuses it as read, unchanged.

| what the card holds | where the line goes |
|---|---|
| an item indented less than the first (4 then 2, 2 then 1) | the parser stops there |
| `junk here` or `foo: bar` at the items' indent | the parser stops there |
| a block-map entry's key indented short (`   rank: 3` under `  - text: a`) | the parser stops there |
| a short-indented line in a nested map or list inside a `- ` entry | an inner read stops and its position is ignored |
| a `- ` item at column 0 under an indented list, or a tab before an item | read as a second key beside `labels`, then ignored |

Repro, from the repo root:

```sh
B="$(mktemp -d)/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo x > "$B.body"; C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$B.body" --model m)
# edit $C/index.md: add before `created:`
#   labels:
#       - {text: a, kind: {type: text}}
#     - {text: b, kind: {type: text}}
skills/work/scripts/label-card.sh "$B" "$C" newone --model m   # exit 0, b is gone
```

## Proposal

`union_labels` refuses when a `labels` line is not read as part of `labels`: one line naming the card and the first such line, exit 1, nothing written. Three tests, all on the read that feeds the rewrite:

- the parse of the `labels` lines reaches their end;
- every inner read of a `- ` entry's mapping reaches its end too;
- the parse yields no key but `labels`.

The first alone, which is the counsel record's wording, misses the last two rows of the table. The inner reads are checked from `lib.sh`, by wrapping `hb.block` on the module it has loaded; a prototype did this without editing `heal-board.py`.

Decided, following the counsel record:

- Refuse, never repair or re-indent.
- `heal-board.py` is not edited, and no other parser is added.
- Only `labels` is checked, not the rest of the frontmatter.
- The check runs for every caller, with or without `--card`, and on every board. A call that would have added nothing to such a card now exits 1 instead of 0.

The message goes out through the one-line death and the `--card` name that [label-card prints a traceback for a card it cannot read or write](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) adds.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `union_labels`: the three tests and the message; its comment block |
| `skills/work/scripts/label-card.sh` | header: the exit-1 causes gain a `labels` line it does not read |
| `docs/scripts/work.md` | the same cause in the `label-card.sh` exit-1 row |
| `docs/scripts/lanework.md` | the same in the `union_labels` row |
| `tests/smoke.sh` | the cases below, in `sec_board_writes` |

Build after `fix-label-read` merges, or on its branch. That branch holds only its test cases so far, and `--card` is not on `main`.

- [Restamps miss spaced or quoted order and modified keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`fix-restamp`) edits `label-card.sh` and `lib.sh` in other places: one landing branch and one run if both are open.
- [Move heal-board to heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`fix-heal-bom`) changes the module `union_labels` loads, not `block`. Run the cases again after whichever lands second.
- [A comment inside a multi-line brace value](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) later moves `uncomment` out of the same lines of `union_labels`. Never build the two in parallel.
- `fix-side-note` and `fix-utf8` share only `tests/smoke.sh` and, for the first, a comment in `lib.sh`.

## Verification

On a throwaway board with no `.schema`, `CLAUDE_CODE_SESSION_ID` unset. Each of these fails before the change (exit 0, text gone):

- each row of the table, both indent pairs, both stray lines, a nested map and a nested list, the column-0 item and the tab: exit 1, no `Traceback`, one line holds the card's path and the unread line, no staged temp path, the card byte for byte as before;
- one of them with a label the card already has: exit 1.

These pass before and after:

- the same cards on a board with the validator: exit 1, unchanged (the new line now comes first);
- still labelled, every entry kept: a block list at 2 spaces, at 4 and at column 0, block-map entries, `kind` written first, a nested list at its key's indent, comment and blank lines, a flow list, a flow entry wrapped over two lines, a text wrapped over two lines;
- the existing filing and label cases, unchanged.

Then `bash -n` on both scripts and the sections `tests/scope.sh main` names (`lib.sh` is a full-run row).

## Done when

- The repro exits 1 with the card unchanged and one line naming the card and the unread line.
- Every row of the table does the same.
- No well-formed list above is refused.
- The header and both docs pages say it.

## Risks

- **Text lost on lines the parser does read.** These pass all three tests and still write on a board with no validator. A repeated key in one entry (a second entry missing its `- `, or `{text: a, text: b}`) keeps the last value. A key line indented long is folded into the value above (`"a rank: 3"`). A block scalar (`text: >-`), which is valid YAML, becomes `">- long name"`. A board with the validator refuses all three. Not in this card: [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/545d1da8-6e45-46c6-b65e-8f0f91f412f4).
- **A column-0 `foo: bar` between items** starts a new top-level key, so the items under it are not part of `labels`. They stay on disk and the card stays broken, but `label-card.sh` still writes to it.
- **The heal has the same kind of loss**, on boards with a validator too: [A heal silently drops a labels line it cannot read](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534). Not changed here.
- **A lane's `card-defaults`** is read by the same parser. Nothing on disk is lost there; no work.
- **The board's `config.labels`** is read by it too. Not measured; outside this card.
- **False refusal.** The three tests refused none of 310 `labels` values under `Boards/`, `tests/` and `skills/`, nor any of 15 lists as the emitter writes them, long block entries included. Two of the 310, templates with placeholders, do not parse today either.

## Open calls

None.

## Recommendation

Build: a check on the read turns a silent loss on the card-rewriting path into a refusal (one worker, sonnet, adversarial review).

## Source

Found by the shaper of [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70).
