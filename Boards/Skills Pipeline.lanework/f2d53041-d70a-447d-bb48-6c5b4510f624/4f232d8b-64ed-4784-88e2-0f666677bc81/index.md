---
schema: 1
kind: card
title: "A heal drops comments inside values it rewrites outside labels"
order: 13312
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-05T16:09:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:11:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A heal that rewrites a value outside `labels` keeps the comments a person wrote there: on a card the comment is quoted in a record before the rewrite, and on a board or a lane the value is left as written with a skip line.

## What is wrong

Both healers delete `#` comments when they rewrite a value. Measured on throwaway boards, main's `heal-board.py` beside the board healer, both at heal v10, with the same dry run, files and records in every case.

| rule | where | today |
|---|---|---|
| H02 | a stamp written as a block | comment lines and trailing comments are deleted |
| H03 | a block `icon`, the `iconColor` line | deleted, `iconColor`'s own line comment too |
| H04 | a block `modified`, the `modified-by` line | deleted. The record for a differing name quotes the name, not the comment |
| H05, H06, H15, H16 | `config` | every comment inside it is deleted, one on a removed subkey too. When H16 removes the whole `config`, the comment on its line goes as well |
| H18, H19 | a lane `filter` | a trailing comment is deleted (H17 rewrites the list first). A whole comment line leaves the filter unhealed with **no line at all** |
| H01 | `title` | nothing lost: a commented title is skipped or not repaired |
| H20 | a lane `stack` | nothing lost: a comment on the key's line is kept, and a `stack` with comment lines under it is skipped |

- Apart from the rows above, a comment on the line of a key that stays is kept.
- None of the deletions is named in the dry run, and none posts a record for the comment.
- A comment inside a `{…}` value written over several lines is misread, not dropped. That fault is [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc)'s, not this card's.
- H20 also removes the old `stacked:` flag line. No set of weights was found that reaches this (reasoned from the fit, and tried on 2170 weight lists).

Repro, from the repo root:

```sh
B="$(mktemp -d)/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo x > "$B.body"; C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$B.body" --model m)
# in $C/index.md add before `created:`
#   icon:
#     # why a star
#     glyph: star
#   iconColor: red # the team colour
# in the Ideas lane's index.md add before `created:`
#   filter:
#     - {by: modified, op: older, value: 3d} # stale ones
skills/lanework/scripts/heal-board.py "$B"                              # H17, H18, H03: no word of a comment
skills/lanework/scripts/heal-board.py "$B" --apply --name x --model m   # all three comments gone, no record
```

## Proposal

A comment that a repair would remove is a dropped fact, under the catalog's two standing rules ("A dropped fact gets a record first", "No thread, no drop").

**What counts**, for H02 to H06, H15, H16, H18 and H19:

- a comment on any line of a rewritten value after the key's line, whole or trailing, including inside a `{…}` or `[…]` written over several lines;
- a comment on, or inside, a key the repair removes (`iconColor`, `modified-by`, a `config` left empty).
- Not a comment on the line of a key that stays: it is carried as today.

**On a card's documents** (the card, its comments, relations and attachments):

- The repair runs. One record on the card quotes the keys' lines as first written, before any rule touched them, and says the comments were not carried over.
- The dry run says on the repair line that a comment goes to a record.
- A comment inside a `{…}` or `[…]` written over several lines is counted here once the reader reads such a value rightly, which [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) delivers.
- A `comments` folder that is a link leaves the file as written, as for any dropped value.

**On a board or a lane** (the board's settings and a lane's attachments included):

- The key is left as written and a `skip` line says a comment inside it holds the repair back. The rest of the file still heals.
- `config` is rewritten whole, so one comment in it holds back H05, H06, H15 and H16 together.
- H03 holds back on a comment in `icon` or `iconColor`; H02 and H04 on a comment in `modified` or `modified-by`.
- H18 and H19 print the skip for a whole comment line too, which today is silent.
- Cards still heal against the definitions H05, H06 and H15 would have written, as they do for today's skips.

**Not**:

- No moving a comment above its key so the repair can run: it cuts the comment from the entry it explains and nothing says it moved.
- No record on some other card for a board or lane value: no card owns that fact.
- No rewriting one part of `config` around its comments: a larger change to the writer than this loss earns.
- H07 to H14 and H17 belong to [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7). H01 and H20 need no change.

Two parts, in order:

1. **The app's healer**: the behaviour above, its catalog wording and a heal-version move. That work is tracked in the app's repository, not on this board.
2. **Here**: port it into `heal-board.py` at that version, with the record, skip and dry-run wording copied byte for byte, and read the port against the board's `HEAL.md` as the repo sheet says. Part 2 starts when this board's healer states a heal version above [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91)'s and its catalog names the comment skip. It lands after the fix on [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc), and after [the labels port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7): same script, same stamp, same smoke section. Where one heal version carries both, one fixer takes both ports, labels first.

One worker, sonnet, standard review.

## Files

- `skills/lanework/scripts/heal-board.py`:
  - a helper that returns the comments a repair of a key would remove;
  - `heal_stamps`, `heal_retired_keys`, `heal_modified_by`: record on a card, skip elsewhere. `heal_file` starts its list of facts before `heal_stamps`;
  - `heal_config`: the one comment condition ahead of H05, H15, H06 and H16;
  - `heal_filter`: the skip line, for whole comment lines too;
  - `HEAL_VERSION`; the docstring's record and skip paragraphs.
- `skills/lanework/references/writes.md`: § Healing, comments among what is recorded on a card and left on a board or lane.
- `README.md`: § Sizes, the counts that change with `writes.md`.
- `CLAUDE.md`: the heal stamp.
- `docs/scripts/lanework.md`: `heal-board.py` section, the Writes row (record for a dropped comment, skip on a board or lane) and the Output row's skip reasons.
- `tests/smoke.sh`: the cases below, in `sec_heal_board`.

## Verification

New `heal_pair` cases, so a run beside a board healer at the same version compares dry run, files and records. Each fails before the change unless marked.

- A lane `filter` with a retired date `value` and a trailing comment: a skip line, no H18 line, the file byte for byte as written after `--apply`.
- The same for H19 with a whole comment line: a skip line.
- A board `config` with a comment line, once each beside a retired definition (H05), a missing `priority` definition with a card that uses it (H06), a retired roster (H15) and an empty `collapse-empty` (H16): a skip line, none of the four repair lines, the board file unchanged, the cards healed and passing the validator.
- A card with a block `icon` holding comments beside a commented `iconColor`: the dry run names the comment; after `--apply` one record quotes both keys' lines, the mapping is written, and a second run finds nothing.
- The same for a card's block `modified` stamp (H02) and a commented `modified-by` line (H04), and for a block stamp on a comment document.
- A lane block `icon` and a lane block stamp with comments: skip lines, file unchanged.
- A card `icon` holding only `glyph`, written as a `{…}` over two lines with a comment, beside `iconColor`: the comment is quoted in the record, and the mapping holds only `glyph` and `color`. It needs [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc)'s fix.
- Each of the above without its comment: healed as today (passes before and after).
- A comment on a key's own line only: no record, no skip, the comment stays (passes before and after).
- A rerun after an interrupted apply posts no second record.
- The side-by-side runs use this board's healer, once it passes the gate in the Proposal.
- `tests/smoke.sh` passes whole, with no side-by-side skip note.

## Done when

- The repro leaves both card comments quoted in one record, and the lane `filter` as written with a skip line; the dry run said both.
- No rule in H02 to H06, H15, H16, H18 or H19 removes a comment without one of the two.
- Port and app healer agree on the cases above.
- `HEAL_VERSION`, the `CLAUDE.md` stamp, `writes.md` and the docs page say what the bytes do.

## Risks

- A skip can leave a value the app does not read. A retired H19 clause filters nothing until healed, and H05's retired `kind:` and bare `glyph:` spellings are not read (both from the guide, not run in the app). The skip changes nothing the owner sees today, names the file, and the validator still flags what it flagged before. A whole comment line already holds H19 back today, silently.
- A skipped H05 or H15 leaves the board file failing the validator or `DEPRECATED`, as before the heal. Measured with a prototype skip: cards healed in the same run (H06, H15, H05 cases) pass.
- One comment anywhere in a block `config` holds back four rules on that board until a person moves it.
- Records appear on cards that got none before, from a heal the app runs unasked.
- Until the labels card's H17 change lands, H17 still rewrites a commented `config` or `filter` ahead of these rules. Hence the order.
- Until the fix on [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) lands, a commented `{…}` over several lines is still misread ahead of these rules.
- [The byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) edits `heal_file` and the same smoke section and takes heal v11. This port takes a later version.

## Open calls

None of its own. The two on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7) govern this one, and the body above is written for A on both:

- What a heal does with a comment. A: as written here. B: every case here is a skip, cards included. C: no script change, and this card folds into that card's docs change.
- Order against the app. A: the app's healer first. B: port ahead in `heal-board.py`.

## Recommendation

Build: a heal silently deletes text a person wrote, and the catalog's own two rules already say what to do instead; after the labels card, not folded into it.

## Source

Counsel's check of [A heal that rewrites labels drops the comments inside the list](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7).
