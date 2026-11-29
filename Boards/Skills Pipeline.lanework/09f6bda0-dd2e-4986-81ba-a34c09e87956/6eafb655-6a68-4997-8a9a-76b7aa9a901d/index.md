---
schema: 1
kind: card
title: "Merge: a plain file where a folder is needed leaves a re-homed card half placed"
order: 3072
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-11-29T00:46:17Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T03:33:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-11-29T04:03:12Z
---
When the placement pass has to move a card and a plain file sits where one of the card's folders must go, the pass stops halfway through that card. No text is lost, but the card ends up split across two folders, and in a stopped merge the whole pass dies with a Python traceback.

## What happens now (measured on throwaway repos)

Eleven variants, each with a hand-made plain file in the way, on `skills/merge/scripts/lanework-merge.py` at `main`:

| plain file at | result |
|---|---|
| `.trash/<card>/comments` or `attachments`, or the same under the card's old lane | report says `Not re-homed: … [Errno 20] Not a directory`, exit 1; the card is split across two folders and the board fails validation with a duplicate identity; in the `comments` case the restamp and merge comment are skipped |
| `.trash/<card>` or `<lane>/<card>` itself | report says `Not re-homed: … File exists`, exit 0; nothing moved |
| in the way of a card being restored | the card is not restored, or restored without its `index.md` |
| in the way during a stopped merge | raw traceback with absolute paths, no report; the pass aborts, so no other card in that merge is placed either |

In every variant the plain file is byte-for-byte intact and every source file is still on disk. A second run prints the same error.

**Cause**: the existing guards (`keep_beside`, the `lexists` test) look only at the final path, never at a parent that is a file. The raise sites are `os.makedirs` in `place_gone`, `rehome_card`, `write_atomic`, `post_losses` and `process_card`; `process_card` has no per-card catch.

## The fix

- One helper answers "is the nearest existing ancestor of this path something other than a folder".
- `place_gone`, `rehome_card`, `restore_deleted` and `process_card` ask it before they write. A blocked file goes down the existing "a different file already at its new place" branch: named in the report on every run, kept where it is, never moved.
- When a card's `comments` folder is blocked and the pass would need to write a merge comment, the card is not moved at all: it stays whole in its old folder and is named.
- `process_card` in a stopped merge: the blocked card stays unmerged and untouched, the pass carries on with the other cards, and no traceback prints. The closing line "Nothing is committed: commit the merge." is not printed while a card is still unmerged.
- A restored card that is blocked is named by its real title, not "untitled".

A trial of this on a scratch copy was 34 changed lines; all eleven variants then gave a report and no traceback, a second run changed nothing, and 14 `tests/merge-case.sh` modes still passed.

## What it touches

- `skills/merge/scripts/lanework-merge.py`
- `tests/merge-case.sh` and `tests/smoke.sh` (`merge` section): new cases
- `skills/merge/references/` only if a line there says what the report prints for a blocked file and is now incomplete
- `README.md` Sizes rows if a word count moves

## Verified by

- New smoke cases, each failing on the old script and passing on the new: a plain file at `.trash/<card>/comments`, at `.trash/<card>`, at `<lane>/<card>/attachments`, in the way of a restore, and in a stopped merge.
- Each case asserts: no `Errno` and no `Traceback` in the output; the plain file `cmp`s equal to what was placed; the card's `index.md` exists in exactly one folder where the card was not moved; the report names the card and the blocked file; a second run leaves the tree unchanged.
- `tests/smoke.sh --only merge,label_kinds` passes, then the full smoke.

## Done when

- No variant above prints `Errno` or a traceback.
- In a stopped merge with one blocked card, every other card is placed and the report does not say the merge is ready to commit.
- A blocked card is either whole in its old folder or placed with only the named files left behind; the report says which.

## Accepted

- Exit 1 stays where the plain file's own parent folder makes a second identity (a card-id folder with no `index.md`): the board really does fail validation until the person removes the file.
- Not covered: a symlink in the way, read but not tried.
