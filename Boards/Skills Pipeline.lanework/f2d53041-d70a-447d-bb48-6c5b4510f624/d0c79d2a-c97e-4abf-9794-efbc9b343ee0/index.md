---
schema: 1
kind: card
title: "A name, model or session that is not UTF-8 reaches the board or crashes the script"
order: 26624
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:23:09Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Every script that stamps a name, model or session refuses a value that is not valid UTF-8: exit 2, nothing written, one line naming the value.

## What is wrong

Measured on throwaway boards with `main` at `88fea03f`, with a Latin-1 byte in `--name`, `--model` or `--session`:

| Script | `en_US.UTF-8` | `LC_ALL=C` |
|---|---|---|
| `post-comment.sh` | Exit 1, nothing written, `a brace in the stamp` | **Exit 0, a comment that is not UTF-8 lands**, validator or not |
| `settle-question.sh`, `resolve-ticket.sh` | Exit 1, nothing written, a brace message | **Exit 0, the bytes land in the card**, validator or not |
| `move-card.sh` | Exit 1, nothing written, a brace message | **The card moves and takes the bytes**: exit 1 after the move with a validator, 0 without |
| `label-card.sh` | Exit 1, nothing written, a brace message | Validator: exit 1, nothing written. **No validator: exit 0, the bytes land** |
| `file-card.sh`, `file-question.sh`, `file-ticket.sh`, `file-record.sh` | Exit 1, nothing written, a brace message | Traceback, nothing written |
| `found-board.sh` | Traceback, no folder | Traceback, no folder |
| `post-ask.sh` | Exit 1, nothing written, `the question fails lint-ask.sh` | The same |

- Under `en_US.UTF-8`, each exit-1 row with a brace message first prints `awk: towc: multibyte conversion failure`. The `post-ask.sh` row does not.
- `CLAUDE_MODEL` with a bad byte behaves as `--model` does (run on `file-card.sh`).
- `lease.sh check` on a card never held accepts a bad `CLAUDE_CODE_SESSION_ID` (exit 4).
- A valid accented and CJK name, model and session post cleanly in both locales.
- Not run: `claim-ticket.sh`, `start-card.sh`, `lease.sh stake` and `renew`, which run git.

The check that should catch all of it is `stamp_args_ok`, which fourteen scripts call before their first write.

Repro, from the repo root:

```sh
T="$(mktemp -d)"; B="$T/R.lanework"; unset CLAUDE_CODE_SESSION_ID
skills/lanework/scripts/found-board.sh "$B" --index skills/lanework/templates/pipeline-index.md --lanes skills/lanework/templates/pipeline-lanes.md --var project=r --var verified=make --model m
echo ok > "$T/body"
skills/work/scripts/file-card.sh "$B" Ideas t --body "$T/body" --model m
CID="$(basename "$(ls -d "$B"/*/*/)")"; BAD="$(printf 'caf\351')"
LC_ALL=C skills/work/scripts/post-comment.sh "$B" "$CID" --body "$T/body" --model m --name "$BAD"; echo $?   # 0
LC_ALL=C skills/work/scripts/move-card.sh "$B" "$CID" Shaping --model m --name "$BAD"; echo $?               # 0
```

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0/c35462d1-2a38-4945-9a91-cf996be161c6): one check in `stamp_args_ok`, for all fourteen callers.

- **Where**: per value, in the loop that already runs, after the control-character check, so before the padding and reserved-name checks.
- **Test**: `utf8_arg`, the value helper [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) adds to `lib.sh`: `utf8_arg "the stamp $w" "$v" || exit 2`. No second decoder.
- **Line**: `<script>: the stamp name is not valid UTF-8; nothing written` (or `model`, `session`), beside `control character in the stamp name`. The value is never printed.
- **No cost for plain values**: call the helper only for a value holding a byte of 0x80 or above (`case "$v" in *[$'\x80'-$'\xff']*)`, under the function's `LC_ALL=C`). The pattern was run under macOS bash in both locales. The helper stays as the file-card fix writes it.
- **Comment**: the list of shared exit-2 causes above `stamp_args_ok` gains this one.

Not changed: `by_of`, `stamp_lines_ok` and its brace messages, `require_model`, any calling script, any reader's locale, the Python signers. No byte test of our own in place of the decode, no transcoding, no dropped value.

**Order**: build after the file-card fix is on `main`, itself after [the post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`). Neither helper is on `main` yet. Take `utf8_arg` by the name and message it lands with. Approved together, the two share one landing branch and one full run, this one second.

One worker, sonnet, standard review (adversarial if the diff changes a check `stamp_args_ok` already makes, touches `by_of`, `stamp_lines_ok` or a reader's locale, or edits a calling script). Tests first, in their own commit, red.

## Files

- `skills/lanework/scripts/lib.sh`: the check in `stamp_args_ok` and the comment above it.
- `docs/scripts/lanework.md`: the `stamp_args_ok` helper row; the `--model` and `--name` rows and the exit-2 rows of `found-board.sh` and `lease.sh`.
- `docs/scripts/discovery.md`: the three exit-2 rows that name a control character in a stamp value.
- `docs/scripts/plan.md`: the same, three rows.
- `tests/smoke.sh`: the cases below, in `sec_braces`.

## Verification

New rows beside the table of refused stamp values in `sec_braces`, each under `en_US.UTF-8` and `LC_ALL=C`. The control-character loop there leaves `lease.sh` out (only the reserved-name loop has it): the new rows include it.

| Case | Before | After |
|---|---|---|
| A Latin-1 byte and a cut-off two-byte sequence in `--name`, `--model`, `--session`, every stamping script | As in What is wrong | Exit 2, line names the value |
| A Latin-1 byte in `CLAUDE_MODEL`, no `--model` | Brace message or traceback | Exit 2, line names the model |
| `post-comment.sh` and `move-card.sh` under `LC_ALL=C` | Comment lands, card moves | Exit 2 |
| `lease.sh check` with a bad `CLAUDE_CODE_SESSION_ID` | Exit 4 | Exit 2, line names the session |
| `post-comment.sh` with that environment value and no `--session` | Exit 0, comment lands | Exit 1, nothing written, the session line |
| Encoded surrogate, overlong pair, code point above U+10FFFF in `--name` | Not run | Exit 2; the validator fails a file holding each |
| A control character and a bad byte in one value | Control-character message | Unchanged |
| Valid accented and CJK name, model, session | Stamps, validator clean | Unchanged |

- Every refusal: no `Traceback`, no `awk:` line, no brace message, the board byte-identical. `found-board.sh`: no folder.
- The new rows keep stderr (`svrefused` discards it) and match it under `LC_ALL=C`.
- The existing rows pass unchanged.
- `tests/smoke.sh --only braces` for red and green. `lib.sh` is a full-run row in `tests/scope.sh`: the whole suite is owed before merge. `bash -n` on `lib.sh`.

## Done when

- Both repro commands exit 2 with one line naming the name, and the card is neither commented nor moved.
- Every case in the table passes.
- The comment above `stamp_args_ok` and the three docs pages say the same.
- The build's closing record gives the changelog sentence (a name, model or session that is not UTF-8 is refused by every script; before, it could reach a comment or a card) and names the narrowing below.

## Risks

- **Narrowing**: a non-UTF-8 `CLAUDE_CODE_SESSION_ID` now also stops `post-comment.sh`, `move-card.sh`, `label-card.sh` and `resolve-ticket.sh`, which do not stamp it: their lease check exits 2 (`lease.sh check failed (exit 2)`, exit 1). Read: every caller of `lease.sh` handles that exit, `start-card.sh` and `claim-ticket.sh` included, and writes nothing.
- **Python signers**, not changed. They take their values without `stamp_args_ok`. None wrote a bad byte; the fault is a traceback in place of a message, left to [the Python signers card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8a2599ae-c2b2-4be3-a736-f624d4bb7a84):
  - `heal-board.py --apply`: a repair that posts a record ends in a traceback, nothing written; one that posts none exits 0 and never uses the name (both run).
  - `heal-descriptors.py`: its stamp line cannot be encoded (function run); read: the write fails before anything moves.
  - `lanework-merge.py`: its signer line cannot be encoded (function run); read: `resolve` would stop with a traceback when it posts a merge comment, possibly part way. `resolve` not run.
  - `migrate-asks.py` takes no `--name` or `--model`.
- **`docs/scripts/work.md`**: its exit-2 rows list no stamp cause today, the control character included. Left as it is.
- **Not this card**: bad bytes in [a comment body](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0), [filing titles and inputs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) and [a card `lease.sh` reads](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0).
- **Textual overlap**: the filing-scripts and `lease.sh` cards edit the same docs pages; [the label-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70), [the restamp keys fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) and [the carry-on stderr fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) add smoke cases. Branch from whatever has merged. None of them, nor [the heal v11 move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91), is a dependency.
- **Back to counsel if**: `utf8_arg` lands in a shape that cannot be called once per value without a file, or does not land; the helper and the validator disagree on any shape; a stamping script turns out to write before it calls `stamp_args_ok`; the fix needs a change to `by_of`, `stamp_lines_ok`, `require_model` or a calling script.

## Open calls

None.

## Recommendation

Build, after the file-card fix is on `main`: one check keeps a bad stamp value off the board and replaces every wrong message and traceback in the fourteen scripts.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8/f04cca92-f6c3-431a-9c3e-be88e7e6a5e1) on the file-card fix.
