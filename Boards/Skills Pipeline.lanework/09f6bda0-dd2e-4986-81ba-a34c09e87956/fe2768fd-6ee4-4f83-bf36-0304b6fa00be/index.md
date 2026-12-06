---
schema: 1
kind: card
title: "The merge reader reads a comment in a value as part of a key or a value"
order: 22528
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T22:24:36Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:45:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T07:15:48Z
---
The merge skill's own frontmatter reader reads a comment in a value as part of a key, an item or a value, and a merge then writes that into the board or loses labels without saying so.

## What is wrong

`skills/merge/scripts/lanework-merge.py` has its own reader (`parse_value`, `Flow`, `block`, `scalar`). Measured on main by calling `parse_value`, `merge_doc` and `board_singles` directly; no git and no merge driver ran.

| written | what a merge does today |
|---|---|
| `labels: [{text: a, # why` with `kind: {type: text}}]` under it | writes a `"# why kind"` key; the entry has lost its `kind` |
| `config` `labels: [{type: prio, # the scale` with `single: true}]` under it | writes `"# the scale single": true`; `board_singles` stops counting the kind |
| a comment's `reactions: [{emoji: x, # c` with `by: {name: a}}]` | writes a `"# c by"` key |
| a `#` straight after `,` or `{` | the same wrong key |
| `{a: 1 # why` with `b: 2}` under it | reads `a` alone, `b` dropped (libyaml refuses the value) |
| `type: "skill" # c`, `title: "abc" # note` | read as `skill" # ` and `abc" # not`; the second shows in the loss line |
| a comment holding `}` or a comma | does not parse; the later side's lines are kept whole |
| `labels: # why` over a block list, changed on one side | that side reads as no labels: its addition is gone and the other side's removals apply. No loss line |
| the same on both sides | the whole `labels` key is removed. No loss line |
| `- # why` over a mapping entry, or `- # {text: old}` | writes an item or key holding `#`; the first loses the entry's real keys |
| `config` `labels: # why` over its list | writes `{labels: "# why"}`, or the comment's characters one by one as items |
| a quoted scalar whose continuation line starts with `#` | that line is dropped: `title: "p` then `# q"` reads empty |

A comment on a line of its own, and one after a one-line plain or `{…}`/`[…]` value, are read rightly.

## Proposal

Read the comment as a comment, by the rule ruled on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc).

- A `#` outside quotes opens a comment at the start of a line or after a blank. Inside `{…}` or `[…]` it also does straight after `{`, `[` or `,`. Anywhere, it also does straight after a closing quote or a counted closing `}` or `]`, as libyaml reads it. The pass tracks that a quote or a closer has just closed; it never tests the previous character, so `a"#b` stays one plain value.
- The comments come out line by line, before the lines are joined. This is a second copy of the rule in `uncomment` (`lib.sh`) plus the no-blank case: the merge script is copied alone into the clone's git dir and can load nothing beside it.
- `parse_value` runs it on the key's lines first, then drops only blank lines, no longer every line that starts with `#`.
- `Flow.mapping` refuses a plain value holding a colon followed by a blank. A colon with no blank after it stays part of the value, as stamps need.
- `block` takes two changes that removing the comment exposes. A dash with nothing left and no deeper line is an empty item, as libyaml reads it; today a bare dash swallows the siblings after it. A bare dash at its key's indent counts as a list item.
- A merge never writes an empty item: one is left out of every list in a `labels`, `reactions` or `config` value the merge writes, nested lists included. The board's validator fails a `null` there.
- `parse_value` refuses a value `block` did not read to its last line, so a list never loses the entries after one it misread.
- `block` refuses a mapping line that opens with `{` or `[`: no plain key starts so, and such a value on the line below its key cannot be read.
- A value that still cannot be read takes the path it takes today: the later side's lines, byte for byte.

Not: calling `uncomment` in `lib.sh` or `heal-board.py` (the installed copy has neither); refusing every commented value (a value the app reads well would lose the union of labels); waiting on the app's healer or the heal port (this reader is no port); deciding what a rewrite does with the comment.

One worker, sonnet, adversarial review: the driver runs on every pull with no agent present.

## Files

- `skills/merge/scripts/lanework-merge.py`: the comment pass, `parse_value`, `Flow.mapping`, `block`.
- `skills/merge/references/rules.md`: one line saying that a `labels`, `reactions` or `config` value that cannot be read gets the later side's lines, ties ours.
- `docs/scripts/merge.md`: the same, and that comments in a value are read as comments.
- `tests/smoke.sh`: the cases below, in `sec_merge`.

## Verification

Cases call `parse_value`, `merge_doc`, `board_singles` or the driver on throwaway files. Expected readings are written out in each case, as YAML gives them, not taken from `heal-board.py`.

Fail today:

- Each wrong-key row above, with both sides changing the key: real keys and items only, none holding a `#`, both sides' additions kept.
- The `config` shape leaves the kind single in `board_singles`.
- `labels: # why` on one side and on both: every added label kept, a `labels` key still there.
- `config: # why` and `labels: # why` under `config`: the kinds merge as a list.
- `- # why` over a mapping entry reads as that entry. A dash holding only a comment reads as an empty item and its siblings stay siblings, at its key's indent too.
- `- # {text: old}` beside a real entry, both sides adding a label: the merged card holds the real entries only, and the board's validator passes it.
- `type: "skill" # c` and `title: "abc" # note` read as `skill` and `abc`.
- A quoted scalar whose continuation line starts with `#` reads whole.
- `{a: 1 # why` then `b: 2}`, `{color: #ff0000,` then `b: 1}`, `{a: b: c}`, and `{glyph: star, # why tint: x}` on one line do not read; in a merge the key keeps the later side's lines byte for byte.

Pass before and after:

- A `#` inside quotes; `a#b` and `x#c`.
- A quoted scalar over two lines with ` #` in the middle of its second line.
- A comment on a line of its own; a comment after a one-line plain or `{…}` value.
- A stamp and an app-written label entry and `config`, read unchanged.

Then the sections `tests/scope.sh main` names pass.

## Done when

- No case above writes a key or item holding a `#` or an empty item, and none loses a label without it being in a case marked unreadable.
- `rules.md` and `docs/scripts/merge.md` say what an unreadable value gets.
- The sections `tests/scope.sh main` names pass.

## Risks

- Once read rightly, the comment is dropped by a rewrite of the key, like every other comment in a rewritten key, until [the merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) lands. Accepted.
- A value that cannot be read still keeps the later side's lines with no loss line, so the earlier side's addition is gone. That is the same card's work. It includes shapes this reader cannot read with or without a comment: a `{…}` or `[…]` value that opens on a dash line and runs over lines, or that starts on the line below its key. Refused after this card, so read as unreadable: a quoted scalar over lines under a block entry; an anchor, tag or block scalar on a dash line with lines under it. The same for a `{…}` value that opens on a dash line and runs over lines: main read it only when it came last in the list and its opening line's comment held a closer (the comment's own `}` closed the value), and refused it with any other comment or none; with an entry after it main wrote `[{e: "b c"}]`. The branch refuses all of them, so a value main read by accident is now unreadable. A smoke row marks it.
- Still misread, unchanged: `[a: b]` reads as one string; a top-level `|` or `>` reads as that character; an anchor or tag on a one-line item reads as a bare scalar; text after a value's last closer is ignored. Filed on [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231).
- A commented-out item on a dash line is dropped when the key is rewritten, like any comment. That is [the merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622)'s work.
- A clone with the driver installed runs its old copy until `install` runs again or a pass refreshes it. The release note should say so.
- Ruby's libyaml 0.2.1 refuses a colon inside a plain value in `{…}`, stamps included, so it cannot serve as the expected reading there.
- [The restamp card for the Python scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) edits the same file elsewhere; whichever lands second rebases.

## Open calls

None.

## Recommendation

Build: a merge with no agent present writes a person's comment into the board, or drops labels without a word.

## Source

Found by [counsel](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc/81522df3-908d-43c5-a724-7ff788aba046) while shaping [the same misreading in the heal](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). Scope ruled in [counsel's record on this card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be/b51a0680-ab8b-433e-b4ba-de66451a9640).
