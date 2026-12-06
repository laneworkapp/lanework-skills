---
schema: 1
kind: card
title: "file-card mishandles a title, label or body that is not UTF-8"
order: 30720
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-05T22:25:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
`file-card.sh` refuses a title, a `--label` or a body that is not valid UTF-8 before anything is written.

## What is wrong

Measured on throwaway boards with `main` at `88fea03f`, under `en_US.UTF-8` and `LC_ALL=C`:

| Input that is not valid UTF-8 | Outcome today |
|---|---|
| Title, no label, `en_US.UTF-8` | Exit 1, nothing written, **the wrong message**: `a brace in the stamp` (the awk in `stamp_lines_ok` dies) |
| Title, no label, `LC_ALL=C` | Traceback from `compact_fm`, exit 1, nothing written |
| Title with `--label` or a lane default, both locales | Traceback from `union_labels`, exit 1, nothing written |
| `--label` text, good title, both locales | `UnicodeEncodeError` traceback, exit 1, nothing written |
| Body, board with a validator, both locales | **The card lands.** Exit 1, `not-utf8`, the failing card left in the lane |
| Body, board with no validator, both locales | **The card lands, exit 0** |

- Title shapes run: a Latin-1 byte, a cut-off two-byte sequence, an encoded surrogate, an overlong pair, a code point above U+10FFFF.
- A valid accented and CJK title with a label files cleanly.

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
printf 'caf\351\n' > "$T/body"
skills/work/scripts/file-card.sh "$B" Ideas t --body "$T/body" --model m; echo $?                    # 0 on this board (no validator)
echo ok > "$T/body"
skills/work/scripts/file-card.sh "$B" Ideas "$(printf 'caf\351')" --body "$T/body" --model m --label x   # traceback
```

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8/f04cca92-f6c3-431a-9c3e-be88e7e6a5e1): check the inputs, not the readers.

**1. A helper in `lib.sh` for values, beside `utf8_free`: `utf8_arg <what> <value>`.**

- Returns 1 with `<script>: <what> is not valid UTF-8; nothing written` on stderr, else 0. The value is not echoed.
- Same verdict as `utf8_free`, so as the validator: Python's strict decode (`python3 -I`), fed the value's bytes on stdin. Measured: the five title shapes fail and a valid accented string passes, in both locales.
- Only a decode failure refuses.

**2. `file-card.sh` checks its inputs before the stage folder is made.**

- After the empty-title check: the title (`the title`), then each `--label` value (`a --label`). A failure exits 2.
- Right after the body's frontmatter check: `utf8_free "$BODY"`. A failure exits 1 with the file guard's note.

Not changed: `union_labels`, `compact_fm`, `stamp_lines_ok`, `stamp_args_ok`, `heal-board.py`, any reader's locale. No transcoding and no replacement character. No check after the `mv`: the validator already runs there.

**Order**: build after [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`) is on `main`: this card calls its `utf8_free`. When last read, that branch held test cases and no `utf8_free` yet.

One worker, sonnet, standard review (adversarial if the diff touches `union_labels`, `stamp_args_ok` or a reader's locale). Tests first, in their own commit, red.

## Files

- `skills/lanework/scripts/lib.sh`: `utf8_arg` and its comment.
- `skills/work/scripts/file-card.sh`: the calls; the header's "Exit 1, nothing written" list gains a body that is not valid UTF-8, its exit-2 list a title or `--label` that is not.
- `docs/scripts/work.md`: the same two causes in the `file-card.sh` exit-1 "nothing written" row and the exit-2 row.
- `docs/scripts/lanework.md`: a `utf8_arg` row in the helper table; the `utf8_free` row names `file-card.sh` if it lists its callers.
- `tests/smoke.sh`: the cases below, in `sec_board_writes`, beside the `file-card.sh` refusals.

## Verification

New cases on a throwaway board, each under `en_US.UTF-8` and `LC_ALL=C`.

| Case | Before | After |
|---|---|---|
| Latin-1 byte in the title: alone, with `--label`, with a lane default | Brace message or traceback | Exit 2, line names the title |
| Cut-off two-byte sequence, encoded surrogate, overlong pair, code point above U+10FFFF in the title | Brace message or traceback | Exit 2, line names the title |
| Bad byte in a `--label` | Traceback | Exit 2, line names `--label` |
| Bad byte in the body, board with a validator | Exit 1, card in the lane | Exit 1, the guard's note |
| Bad byte in the body, board with no validator | Exit 0, card in the lane | Exit 1, the guard's note |
| Valid accented and CJK title, label and body | Files, validator clean | Unchanged |

- Every refusal: no `Traceback`, no `awk:` line, no brace message, no new card folder.
- The validator reports `not-utf8` on a file holding each of the title shapes, so helper and validator agree.
- Match stderr and cut it with `LC_ALL=C`: BSD `sed` and `cut` fail on these bytes under a UTF-8 locale.
- The existing filing cases pass unchanged.
- `lib.sh` is a full-run row in `tests/scope.sh`: the whole of `tests/smoke.sh` is owed before merge. `bash -n` on both scripts.

## Done when

- Both repro commands exit nonzero with one line that names the bad input, and no card folder is added.
- Every case in the table passes.
- The header and both docs pages say the same.
- The build's closing record gives the changelog sentence and names the narrowing: a body with a bad byte was filed before (exit 0 on a board with no validator) and is refused now.

## Risks

- **Narrowing**: the body case on a board with no validator exits 0 today and is refused after.
- **Stamp values**, left as they are: [A name, model or session that is not UTF-8 gives the wrong error](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0).
- **Other filing scripts**, left as they are, and they can reuse the helper: [The other filing scripts share file-card's fault with a title that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723).
- **Board files** are not inputs this card checks. A bad byte in the lane's `index.md` with a card default is already refused in one line (measured).
- **A piped `--body` is already lost**: `--body <(...)` and `--body /dev/stdin` file an empty card, exit 0 (measured at 2 and 3000 lines), because the frontmatter check reads the pipe first. It is [its own card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd). The new body check changes nothing for a pipe: the frontmatter check drains it first, so the card is filed empty as today.
- **Branches in flight**, textual overlap only: [the carry-on stderr card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) edits another line of `file-card.sh`; it, [the label-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) and [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) add to `sec_board_writes` or `lib.sh`. Whatever has merged first, branch from it.
- [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) also works on script headers and `lib.sh`.
- Back to counsel if: `utf8_free` lands in another shape or does not land; helper and validator disagree on any shape; a bad byte still reaches the staged file from an input other than the stamp values; the fix needs a change to `union_labels`, `compact_fm`, `stamp_args_ok` or `heal-board.py`.

## Open calls

None.

## Recommendation

Build, once `fix-utf8` is on `main`: one check at the door ends all five cases in both locales.

## Source

Found by the shaper of [the label-card traceback card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70).
