---
schema: 1
kind: card
title: "heal-descriptors reads a null title as text where heal-board reads null"
order: 194560
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T17:17:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`heal-descriptors.py` reads a plain title spelled `~`, `null`, `Null` or `NULL` as null, as `heal-board.py` and YAML do, so such a lane is no longer listed under a name it does not have.

## What is wrong

`Document.title` in `skills/heal/scripts/heal-descriptors.py` returns `None` for a title that is only a `#` comment, and returns every other plain value as text. `heal-board.py`'s `heal_title` reads the four spellings above as null and prints `title reads as null: write its text by hand`. So the two disagree on which lanes have a title.

Repro (measured): found a pipeline board on a throwaway path, empty the Proposed lane's body, and add extra lanes whose `title:` lines are `~`, `null`, `Null`, `NULL`, `null # x`, `"null"`, `Nullable` and `nULL`. The dry run of `heal-descriptors.py <board>` prints:

```
lanes outside the set, left as written: ~, null, Null, NULL, null, null, Nullable, nULL
```

It should name only the quoted `"null"`, `Nullable` and `nULL`.

## Proposal

- In `Document.title`, on the plain branch only, cut the trailing ` #` comment as today, then return `None` if what is left is exactly `~`, `null`, `Null` or `NULL`. The four are written out in place, matching the tuple in `heal_title`.
- The lane then drops out at the existing `if not d.title()` filter in `find_changes`, as a comment-only title already does. No new output line: `heal-board.py` already tells the owner about the title.
- Quoted values return before this branch and stay text. The match is case-sensitive.

Routes rejected: reusing `heal-board.py`'s `scalar` would also turn `true` and numbers into non-strings, and a lane titled `2026` would drop out or crash. A case-insensitive match would disagree with YAML. An info line for a null title would be a second instruction about the same fault.

## Files

- `skills/heal/scripts/heal-descriptors.py`: `Document.title`.
- `tests/smoke.sh`: one block in `sec_lane_actors`, beside the comment-only title case.
- `docs/skills/heal.md` and `docs/scripts/heal.md`: neither says how a null title reads, so no edit is expected.

`heal-board.py`, `read-board.sh` and `lib.sh` are not touched. A board with a null title fails the validator, so the readers need no rule for it.

## Verification

One block in `sec_lane_actors` on a throwaway pipeline board with the Proposed body emptied. The board does not validate, so the case does not call `validate`.

- Extra lanes for `~`, `null`, `Null`, `NULL` and `null # x`: the `lanes outside the set` line names none of them, and `lane Proposed: fill-body` still prints.
- Lanes titled `"null"` (quoted), `Nullable` and `nULL` are still named. This fails if the check is put ahead of the quote branches or made case-insensitive.
- Fail-before: the block run against the unchanged script fails, with the line shown above. Pass-after: `tests/smoke.sh --only lane_actors`.
- `--only heal_board` and `--only heal_descriptors` pass unchanged, then the full run.

Measured during shaping on a scratch copy with the change: the line became `lanes outside the set, left as written: null, Nullable, nULL`, where the first is the quoted lane, and both dry runs wrote nothing.

## Done when

- The dry run on the board above names only `"null"`, `Nullable` and `nULL` outside the set.
- The new block was red on the unchanged script and is green after.
- `heal-board.py` is byte for byte unchanged.
- The digest and output for a board without such titles are unchanged.

## Risks

- The change only narrows what a dry run reads. A null-titled lane matches no template title, so no body write is added or removed.
- For `null # x`, `heal-board.py` skips with its message about ` #`, not the one about null. The owner is still told to edit the title.
- [heal-board reads through a byte-order mark where the app's healer does not](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) leaves `heal-descriptors.py` out of scope, so the two do not collide in `Document.title`. No fold.

## Recommendation

Build: a two-line change that makes the two heal scripts agree.

## Source

A note from the review of [Heal passes and the read disagree on a plain title with a space before a number sign](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403c7645-0532-45d0-bc6b-cfcd378104b8).
