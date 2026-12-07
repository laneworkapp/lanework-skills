---
schema: 1
kind: card
title: "A labels write loses or alters text in lines it does read, on a board with no validator"
order: 233472
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:28:06Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T04:36:59Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`label-card.sh` refuses a card whose `labels` it would misread, naming the card and the fault, instead of rewriting it with the text lost or changed.

## What is wrong

`union_labels` (`skills/lanework/scripts/lib.sh`) reads every line of these shapes and still reads them wrong. On a board with no validator the write goes through, exit 0:

| what the card holds | what is written |
|---|---|
| a key twice in one entry (a second entry missing its `- `, or `{text: a, text: b}`) | the last value only; `a` is gone |
| a key line indented too far | `text: "a rank: 3"` |
| a block scalar, `text: >-` over `long name` | `">- long name"` |
| an anchor, alias or tag | taken as text |

The board validator refuses these. Reproduced on `main` with throwaway cards.

## Proposal

Two more tests on the read that feeds the rewrite, as the counsel record rules:

- **A key read twice** in one mapping, block or flow, at any depth of an entry. Seen by wrapping the reader's own key reads (`hb.block`, `hb.split_key`, `hb.Flow.mapping`, `hb.Flow.value`) on the loaded module.
- **A plain value YAML cannot hold**: an unquoted string value that holds a colon followed by a space or the end, or begins with `|` `>` `&` `*` `!` `%` `@` or a backtick.

Either one: one line naming the card and the fault, exit 1, nothing written, on every board and for every caller, also when the call would add nothing. For a block scalar the line says to write the text on one line.

Decided, following the record: refuse, never repair; `heal-board.py` is not edited; no second scan of the text for keys; block scalars and anchors are not taught to the reader; `007` read as `7` stays.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lib.sh` | `union_labels`: the two tests, their messages, its comment block |
| `skills/work/scripts/label-card.sh` | header: the two exit-1 causes |
| `docs/scripts/work.md` | the same in the `label-card.sh` section |
| `docs/scripts/lanework.md` | the same in the `union_labels` row |
| `tests/smoke.sh` | the cases below, in `sec_board_writes` |

## Order

- Build after [the dropped-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba), or on its branch: same lines, same wrapping of `hb.block`, same message path. That card in turn waits on [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) (`fix-label-read`); `--card` is not on `main`.
- [The restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`fix-restamp`) open at the same time: one landing branch.
- Never beside [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).
- [The heal v11 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`fix-heal-bom`) changes the module being wrapped: run the cases again after whichever lands second.
- No dependency on `fix-side-note` or `fix-utf8`.

## Verification

On a throwaway board with no `.schema`, `CLAUDE_CODE_SESSION_ID` unset.

- Fails before (exit 0, text changed): each shape in the table, block and flow, a nested `kind`, `>-` and `|`, and one call that adds only a label the card has. After: exit 1, no `Traceback`, one line with the card's path and the fault, no staged temp path, the card byte for byte as before.
- Passes before and after, still labelled: the same keys in two entries, `kind` first, a quoted text holding `: ` or starting with `>`, a text wrapped over two lines, `a:b`, a timestamp.
- The dropped-label card's cases and the existing label and filing cases, unchanged.
- `bash -n` on both scripts, then the sections `tests/scope.sh main` names (`lib.sh` is a full-run row).

## Done when

- Each shape in the table exits 1 with the card unchanged and one line naming the card and the fault.
- No well-formed list above is refused.
- The header and both docs pages say it.

## Risks

- **A double-quoted text broken with a trailing `\`** passes the board validator. YAML reads `"foo\` over `bar"` as `foobar`; the write makes it `"foo bar"`. Neither test catches it. A space is added and no word is lost. Accepted by the counsel record.
- **A blank line inside a wrapped text** is read as a space, where YAML reads a line break. Accepted by the counsel record.
- **A second top-level `labels:` key** passes the board validator. The write adds to the first and the app reads the last, so the new label does not show. Nothing is lost; not in this card: [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c1f9bd3-4523-490c-9d3e-a28fff42c965).
- **A lane's `card-defaults`** is not read by these tests, so a misread text there would still be copied into a new card. The lane's own file is not changed; not in this card.
- **The heal makes the same misreads**, on boards with a validator too: [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534).
- **False refusal.** The counsel prototype, run again on `main`, refused none of 315 `labels` values in the repo.

## Open calls

None.

## Recommendation

Build, after the dropped-label card: a silent change to card data becomes a refusal (one worker, sonnet, adversarial review).

## Source

Split from [the dropped-label card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba), where the probe output is attached to the shaper's record.
