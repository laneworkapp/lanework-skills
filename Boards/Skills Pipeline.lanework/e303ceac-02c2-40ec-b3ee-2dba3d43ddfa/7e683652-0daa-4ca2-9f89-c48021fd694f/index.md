---
schema: 1
kind: card
title: "label-card drops a comment inside a block labels list, and a case-only match adds nothing"
order: 199680
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T18:18:27Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
A `labels` write keeps the comments a person wrote in the list, and an add that matches a label the app cannot read is refused with a message instead of doing nothing.

## What is wrong

Two defects in `union_labels` (`skills/lanework/scripts/lib.sh`), which `skills/work/scripts/label-card.sh` runs.

- **Comments are lost.** A comment line inside a block `labels` list, and a comment after an entry, are gone after an add. Only the comment on the `labels:` line survives, because `Doc.set` in `heal-board.py` replaces every line of the key and carries back that one alone. A column-0 comment between two entries goes too.
- **An add can silently do nothing.** When the new label matches, exactly or by case, an entry written in a retired spelling (`{text: "Old"}` with no `kind`, a bare string, a string `kind`, a `value:` for `text:`), `label-card.sh` exits 0, prints nothing and writes nothing. The app does not draw those entries, so the caller sees no label and no message.

Repro on a throwaway board, from the repo root:

```sh
B="$(mktemp -d)/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo x > "$B.body"; C=$(skills/work/scripts/file-card.sh "$B" Ideas t --body "$B.body" --model m)
# 1: edit $C/index.md to hold a block labels list with a comment line between entries and one after an entry, then:
skills/work/scripts/label-card.sh "$B" "$C" newone --model m   # both comments are gone
# 2: set the card's list to  labels: [{text: "Old"}]  then:
skills/work/scripts/label-card.sh "$B" "$C" old --model m      # exit 0, no output, file unchanged
```

## Proposal

**Comments.** A write through `union_labels` loses no comment text from the old `labels` value. Comment lines inside the list, and comments trailing a line of the list, come back in file order as comment lines directly under `labels:`, and the list is then written as a block whatever its length. A comment on the `labels:` line stays on that line, as today. They go to the top and not beside an entry because the write re-stamps, folds and reorders entries, so a comment has no entry left to stay beside. A call that adds nothing still writes nothing. The change is in `union_labels`; `heal-board.py` is a hand port of the board's healer and is not touched.

**Match.** Under `--strict`, when a requested label's text and kind (case aside) are held by no readable entry but by an entry that only reads after normalizing (`normalize_entry` gives a readable entry and the entry as written is not one), the call exits 1 with nothing written and one stderr line naming the entry's text as the card wrote it and `lanework/scripts/heal-board.py`. With several labels in one call the whole call is refused, as for every other strict refusal. Without `--strict` (lane default labels) the silent skip stays. A card that also holds a readable entry of the same text and kind stays a no-op.

Not chosen: writing the new label beside the unreadable one (after a heal the card holds both `Old` and `old`), or promoting the matched entry in place (that is the heal's repair, run on one entry with no record).

**Wording.**

- The `union_labels` comment "Run it before compact_fm" holds for the filing scripts, which run `compact_fm` after it. `label-card.sh` does not. Say which caller it means.
- `skills/lanework/references/writes.md` already says unreadable entries are "kept as written at the tail". That is not byte for byte: measured, such an entry comes back at the tail with its keys in order, a block entry folded to one line, strings quoted and a number in its plain form (`007` becomes `7`). Say that there and in the `label-card.sh` header.

## Files

- `skills/lanework/scripts/lib.sh`: `union_labels` keeps the comments, refuses the hidden match under `--strict`; its comment block states both and the `compact_fm` wording.
- `skills/work/scripts/label-card.sh`: header only (comment rule, the new exit-1 cause, the re-written wording).
- `skills/lanework/references/writes.md`: the "Labels and priority" line.
- `README.md`: the Sizes rows for `writes.md` and the `lanework` totals (`tests/check-sizes.sh` needs exact counts).
- `docs/scripts/work.md`: the `label-card.sh` section (what is written, the exit-1 row, the notes).
- `docs/scripts/lanework.md`: the `union_labels` row.
- `tests/smoke.sh`: the cases below, in `sec_board_writes`.

## Verification

New cases in `sec_board_writes`, each red before the change and green after unless marked:

- A block list with a comment line between entries, a column-0 comment between entries and a trailing comment on an entry: after an add, each comment's text is in the file exactly once, the `labels:` line comment is still on that line, the board validates and the heal finds nothing.
- A flow list with a comment on the line: the comment stays on the line (green before and after).
- An add matching a kindless entry by case, one matching it exactly, one matching a bare string: exit 1, the file byte-identical, the message names the entry and `heal-board.py`. The bare-string card fails the validator, so this one also proves the refusal comes first.
- A call with one new label and one hidden match: exit 1, nothing written.
- A lane-defaults union that meets a hidden match still skips it silently (green before and after).
- After `heal-board.py --apply` on the kindless card, the same add is a no-op with exit 0.

`tests/smoke.sh` passes whole.

## Done when

- The repro keeps both comments, and its second command exits 1 with a line naming `Old` and `heal-board.py`.
- Every existing label case passes unchanged.
- `writes.md`, the header and both docs pages say what the bytes do.

## Risks

- The heal the message points to can itself drop a comment: measured, on a list holding a retired entry and a comment, both the board's healer and `heal-board.py` rewrite the list (H09) and the comments go, with no record. `HEAL.md` leaves a commented list alone only under H17. This card does not change either healer.
- A lane default or a script that relied on the silent skip under `--strict` would now get exit 1. By reading, no filing script can: a new card has no entries of its own before its `--label` values.
- [The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8) also edits `label-card.sh` and `docs/scripts/work.md`, in other places. Do not build the two in parallel on the same lines. `lib.sh` is also edited by the other Shaping cards on the shell readers, in other functions.

## Recommendation

Build: two small changes inside `union_labels`, with one worker on one branch (sonnet, standard review; adversarial if the diff reaches `heal-board.py`).

## Source

Notes from the review of [label-card leaves stale and duplicate label entries on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064).
