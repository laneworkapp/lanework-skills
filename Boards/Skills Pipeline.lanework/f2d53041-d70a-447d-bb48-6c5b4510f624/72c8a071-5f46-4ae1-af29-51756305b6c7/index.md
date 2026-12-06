---
schema: 1
kind: card
title: "A heal that rewrites labels drops the comments inside the list"
order: 12288
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-05T13:53:01Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:11:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
A heal that rewrites a card's `labels` keeps the comments a person wrote there by quoting them in a record on the card first, the same in the app's healer and in `heal-board.py`.

## What is wrong

Both healers rewrite the list and drop its `#` comments. Measured on throwaway boards, main's `heal-board.py` beside the board healer, both at heal v10, same dry run, files and records in every case.

- **Lost**: a comment line inside a block `labels` list (column 0 between entries too) and a comment trailing an entry. No record, and the dry run does not mention comments. Seen under H07, H08, H09, H10, H11 and H13.
- **Kept**: a comment on the `labels:` line, and a column-0 comment after the last entry.
- **Only sometimes recorded**: when the same card drops another fact from `labels` (an entry's own `rank`, H14's extra entry), the record quotes the `labels` lines and the comments survive there. An H12 record does not quote them, so beside an H09 rewrite the comments are lost although a record is posted.
- **H17 too**: a `labels` list whose only comment trails an entry is rewritten by H17 (layout only) and the comment goes. H17 leaves a key alone only for a whole comment line.

Repro, from the repo root:

```sh
B="$(mktemp -d)/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo x > "$B.body"; C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$B.body" --model m)
# edit $C/index.md: add before `created:`
#   labels:
#     - {text: "a"}
#     # between
#     - {text: "b"} # trailing
skills/lanework/scripts/heal-board.py "$B"                              # two H09 lines, no word of a comment
skills/lanework/scripts/heal-board.py "$B" --apply --name x --model m   # both comments gone, no record
```

The [label-write fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f) sends users to the heal when it refuses an unreadable entry, so the loss gets easier to reach.

**The same loss in other rewrites**, measured:

| where | lost | kept | goes to |
|---|---|---|---|
| root `priority:` (H11, H12) | comments inside it and on its line | | this card |
| `config`, lane `filter` (H17) | a comment trailing an entry | a whole comment line: the key is left as written | this card |
| `config` (H05) | every comment inside it, with no record and no skip line | | the other-collections card |
| lane `filter` (H18, H19) | a comment trailing an entry | a whole comment line: the key is left as written | the other-collections card |
| `icon` (H03) | comments inside it | | the other-collections card |
| lane `stack` (H20) | none seen | comment on the key line; a block `stack` is left as written | nowhere |

The other-collections card is [Heal also drops comments inside config and icon values it rewrites](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81). A board or a lane has no thread, so that card settles record against skip there. Nothing of it is built here.

## Proposal

A comment inside a rewritten `labels` value counts as a dropped fact. This follows the catalog's rule that a dropped fact gets a record first.

- The repair still runs. The record quotes the card's `labels` lines as written, then says the comments were not carried over. This holds when the record already exists for another fact (H12) and does not yet quote them.
- The dry run says that a comment goes to a record.
- A comment on the `labels:` line stays on that line and is no dropped fact.
- Root `priority:` (H11, H12), in the same pass, card and record: a comment inside the removed key or on its line is a dropped fact, and the record quotes the key's lines.
- H17 leaves a key alone when its value holds any comment, one trailing an entry included, not only a whole comment line. It changes layout only, so leaving the key costs nothing and needs no record. A comment on the key's line is still carried through the rewrite.
- Scope: H07 to H14, which rewrite `labels` through the labels pass, plus this H17 condition.
- Not skipping the key under H07 to H14, as H17 does: a skip leaves the label unreadable and unseen.
- Not keeping the comments in place: a short list is written on one flow line, which has nowhere to hold them.

Two parts, in order:

1. **The app's healer**: the behaviour above, its catalog wording and a heal-version move. That work is tracked in the app's repository, not on this board.
2. **Here**: port it into `heal-board.py` at that version, with the record, skip and dry-run wording copied byte for byte, and read the port against the board's `HEAL.md` as the repo sheet says. Part 2 starts when this board's healer states a heal version above [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91)'s and its catalog names the comment record.

One worker, sonnet, standard review.

## Files

- `skills/lanework/scripts/heal-board.py`: `heal_labels` finds the comments in the written `labels` and root `priority:` lines and records them; `heal_layout` leaves a value holding any comment; `HEAL_VERSION`; the docstring's H17 line and record paragraph.
- `skills/lanework/references/writes.md`: § Healing, a comment inside `labels` or a root `priority:` is named among what gets a record.
- `README.md`: § Sizes, the counts that change with `writes.md`.
- `CLAUDE.md`: the heal stamp.
- `docs/scripts/lanework.md`: `heal-board.py` section, the Writes row (a record for dropped comments) and the `H17` row (any comment inside a value leaves it alone).
- `tests/smoke.sh`: the cases below, in `sec_heal_board`.

## Verification

New `heal_pair` cases, so a run beside a board healer at the same version compares dry run, files and records. Each fails before the change unless marked.

- A kindless block `labels` list with two comment lines and one trailing comment, no other dropped fact: the dry run names the comment; after `--apply` a record quotes the original lines, the labels are healed, and a second run finds nothing.
- The same with an H12 root key beside it, a comment inside that key: the record quotes the `labels` lines and the key's lines.
- An H11 root `priority:` with a comment on its line and one inside it: the record quotes the key's lines.
- A `labels` list in a verbose layout whose only comment trails an entry: left as written, with no H17 line.
- A comment on the `labels:` line only: no record, the comment stays (passes before and after).
- A rerun after an interrupted apply posts no second record.
- The side-by-side runs use this board's healer, once it passes the gate in the Proposal.
- `tests/smoke.sh` passes whole, with no side-by-side skip note.

## Done when

- The repro leaves both comments quoted in one record on the card, and the dry run said so.
- A comment in or on a removed root `priority:` is quoted in a record.
- H17 rewrites no value that holds a comment.
- Port and app healer agree on the cases above.
- `HEAL_VERSION`, the `CLAUDE.md` stamp, `writes.md` and the docs page say what the bytes do.

## Risks

- A card whose `comments` folder is a link now has such a repair left as written with a skip line, as for any dropped value.
- A record is posted on cards that got none before, on a heal the app runs unasked.
- `compact_fm` in `lib.sh` calls `heal_layout`, so a script's write also leaves a value with a trailing comment in its old layout. By reading, not run.
- [The byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) moves the same script to heal v11. Build that first: this port takes a later version and edits the same file, `CLAUDE.md` and `sec_heal_board`. Not one fixer's job: the two wait on different app releases.

## Open calls

- ~~**What a heal does with a comment inside `labels`.** A (recommended): record it, then rewrite. B: leave the key unhealed and print a skip. C: no change, the docs say comments are removed.~~ **ruled 2026-12-05: A, record the comment on the card, then rewrite.**
- ~~**Order against the app.** A (recommended): the app's healer first. The app-side change is filed in the app's repository, and this card waits until this board's healer states a heal version above the byte-order-mark port's and its catalog names the comment record. B: port ahead in `heal-board.py` now and differ from the app's healer at that version until it catches up.~~ **ruled 2026-12-05: A, the app's healer first.**

The body above is written for A on both.

## Recommendation

Build: a heal silently deletes text a person wrote, and the fix is one more kind of dropped fact in a record the heal already posts.

## Source

Found while shaping [label-card drops a comment inside a block labels list, and a case-only match adds nothing](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f).
