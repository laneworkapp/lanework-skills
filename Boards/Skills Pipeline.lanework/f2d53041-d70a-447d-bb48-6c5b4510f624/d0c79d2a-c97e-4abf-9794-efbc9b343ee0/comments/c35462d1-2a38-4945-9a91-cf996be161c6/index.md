---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:26:32Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:26:32Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `stamp_args_ok` refuses a stamp value that is not valid UTF-8, exit 2, nothing written; one check for all fourteen callers**

Traced on throwaway boards with `main` at `88fea03f`, a Latin-1 byte and a cut-off two-byte sequence in `--name`, `--model` and `--session`, and a Latin-1 byte in `CLAUDE_MODEL`. No smoke section run.

- **Traced**: the wrong message is the mild case. Under `LC_ALL=C` the byte reaches the board.
  - `file-card.sh`, `en_US.UTF-8`: exit 1, nothing written, an `awk: towc` line. `LC_ALL=C`: a traceback. As the card says, for all three values and for `CLAUDE_MODEL`.
  - `post-comment.sh` and `move-card.sh`, `en_US.UTF-8`: exit 1, nothing written, the `awk: towc` line.
  - `post-comment.sh`, `LC_ALL=C`: **exit 0, a comment that is not UTF-8 lands**, with or without a validator on the board.
  - `move-card.sh`, `LC_ALL=C`: **the card moves and its `index.md` is no longer UTF-8**. With a validator: exit 1 after the move, and the next `move-card.sh` refuses the card as read. Without one: exit 0.
  - `found-board.sh`: a traceback in both locales, no folder.
  - A valid accented and CJK name posts cleanly in both locales.
  - Not run: `label-card.sh` and `post-ask.sh` past their own argument checks, the discovery and plan scripts, `start-card.sh`, `lease.sh`.
- **Approach**: the check goes in `stamp_args_ok`, per value, after the control-character check and before the padding and reserved-name checks. Exit 2, nothing written, a line naming which value (`name`, `model`, `session`) and never printing it. Reasons: every stamping script already calls it before its first write, so one check ends every outcome above in both locales; exit 2 is what the function gives a control character, the nearest case; a check in each script, or at `by_of`, would be fourteen patches or a refusal after staging.
  The test is the value helper [the file-card title card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) adds to `lib.sh`: the strict decode, so the verdict matches the validator's. No second decoder. A value of plain ASCII starts no new process: fourteen scripts and every `lease.sh` call pay nothing for the usual stamp.
  The body and title of the card widen: the fault is a bad byte written to the board under `LC_ALL=C`, not only a wrong message.
- **Not**:
  - Not a hand-written byte test in bash. It would pass or fail an encoded surrogate, an overlong pair or a code point above U+10FFFF differently from the validator.
  - Not `LC_ALL=C` around `stamp_lines_ok`. That locale is the one in which the byte lands.
  - Not a transcode, a replacement character or a dropped value. A stamp is written as given or not at all.
  - Not a new message at the `stamp_lines_ok` call sites. `a brace in the stamp` stays as the last guard; a bad byte no longer reaches it.
  - Not the Python signers (`heal-board.py`, `heal-descriptors.py`, `lanework-merge.py`, `migrate-asks.py`). They take `--name` or `--model` without `stamp_args_ok` and were not run. The proposal traces one bad byte through each and names the result in Risks; a fault there is a follow-up card.
  - Not `docs/scripts/work.md`'s exit-2 rows, which list no stamp cause today, the control character included. A gap of its own; named in Risks.
  - Not the title, label and body of the filing scripts: the card linked above and its follow-up.
- **Split and order**: one worker. Build after the card linked above is on `main`, which itself waits for [the non-UTF-8 post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`). No dependency on the other four fixes in flight. Approved together, the two cards share one landing branch and one full run, this one second. Files: `skills/lanework/scripts/lib.sh` (the check and the comment above `stamp_args_ok`, which is the one list of the shared exit-2 causes), `docs/scripts/lanework.md` (the helper row, the `--name` and `--model` rows of `found-board.sh` and `lease.sh`, their exit-2 rows), `docs/scripts/discovery.md` and `docs/scripts/plan.md` (each exit-2 row that names the control character), `tests/smoke.sh`. No script other than `lib.sh` changes. Tests first, in their own commit, red.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff changes a check `stamp_args_ok` already makes, touches `by_of`, `stamp_lines_ok` or a reader's locale, or edits a calling script.
- **Verify**: new rows in the table of refused stamp values in `sec_braces`, which already runs every stamping script, each under `en_US.UTF-8` and `LC_ALL=C`:
  - A Latin-1 byte and a cut-off two-byte sequence in `--name`, in `--model` and in `--session`; a Latin-1 byte in `CLAUDE_MODEL` with no `--model`. Each: exit 2, a line naming the value, no `Traceback`, no `awk:` line, no brace message, the board byte-identical. `found-board.sh`: no folder.
  - Before, under `LC_ALL=C`: `post-comment.sh` exits 0 and `move-card.sh` moves the card. Both rows must be red first.
  - A valid accented and CJK name, model and session still stamp, validator clean, in both locales (passes before and after).
  - The verdict agrees with the validator's on an encoded surrogate, an overlong pair and a code point above U+10FFFF.
  - A value with a control character and a bad byte keeps the control-character message. The existing rows pass unchanged.
  - `tests/smoke.sh --only braces` for red and green; `lib.sh` is a full-run row in `tests/scope.sh`.
  - The closing record gives the changelog sentence: a name, model or session that is not UTF-8 is refused by every script; it could reach a comment or a moved card before.
- **Open calls**: none
- **Back if**:
  - The value helper lands on `main` in a shape that cannot be called once per value without a file, or does not land.
  - The helper and the validator disagree on any shape.
  - A stamping script turns out to write before it calls `stamp_args_ok`, or not to call it.
  - A caller of `lease.sh` mishandles its new exit 2 for a bad `CLAUDE_CODE_SESSION_ID`.
  - The fix needs a change to `by_of`, `stamp_lines_ok`, `require_model` or any calling script.
