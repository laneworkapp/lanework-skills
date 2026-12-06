---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:37:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:37:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: six scripts refuse a body file that is not valid UTF-8 at their own door, exit 1, nothing written, with the file guard of [the post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc); the card widens to all six**

Traced in both locales: [the runs](attachments/514d8bb0-1b39-4a1e-b9ab-68a6b12dec6c/blob.txt). No smoke section run.

- **Traced**:
  - Lands, exit 0, both locales: `post-comment.sh --body`, `move-card.sh --comment`, `start-card.sh --comment` (byte after line 1), `resolve-ticket.sh --resolution`.
  - Lands under `C`, a bare `tr:` or `awk:` line under UTF-8 (nothing written): `settle-question.sh --ruling` and `--record`, `start-card.sh --comment` (byte on line 1, exit 2).
  - `post-comment.sh --ask` block: nothing written, but under UTF-8 an `awk:` line and the wrong `a brace in the stamp` message.
  - Already refused, exit 1, nothing written: `post-ask.sh --body` and `--option` (the lint says `not-utf8`), `--for` (exit 2).
  - A piped `--body` to `post-comment.sh` is lost today: an empty comment, or the heredoc's first line gone, exit 0.
- **Approach**: `utf8_free` on each input file, after the script's readable check and ahead of that file's first reader and of any stake, lease check or stage. Exit 1, the guard's note, as `bom_free` and `cr_free` already exit in these scripts. Inputs:
  - `post-comment.sh`: `--body`, the `--ask` block.
  - `post-ask.sh`: `--body`. Same exit as today; the line now names the caller's file, on both sides of the guide gate.
  - `move-card.sh`, `start-card.sh`: `--comment`. A check in `post-comment.sh` alone would refuse `start-card.sh` only after the stake and the move, then undo both.
  - `settle-question.sh`: `--ruling`, `--record`. `resolve-ticket.sh`: `--resolution`.
  The card's title and body widen to say this. `Skill` labels: `work`, `discovery`, `plan`; `lanework` goes.
- **Not**:
  - Not exit 2 in the two scripts whose unreadable-file refusal is exit 2: content faults are exit 1 everywhere.
  - Not the `--option` texts: already a clean refusal, and leaving them keeps this card free of `utf8_arg` and [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8).
  - Not a copy step for piped input, unlike [the filing scripts card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723): a pipe is already lost here, which is [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd).
  - Not `--attach` contents or names, the stamp values ([its card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0)), `lease.sh` and `claim-ticket.sh` records, what the board already holds, `lib.sh`, a reader's locale, a transcode.
- **Split and order**: one worker, one branch, after the post-ask fix (`fix-utf8`) is on `main`; the helpers by the names they landed with. None of the other four fixes in flight is needed. Textual overlap only: the restamp keys and stderr-lines fixes, and the filing scripts card in `sec_discovery`, `sec_plan` and the docs pages. Files: the six scripts (the call, the header's exit-1 list), `docs/scripts/work.md`, `discovery.md`, `plan.md`, the `utf8_free` row of `lanework.md` if it lists callers, `tests/smoke.sh`. Tests first, in their own commit, red.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff touches `lib.sh`, `lease.sh`, `lint-ask.sh` or a reader's locale.
- **Verify**: new smoke cases on throwaway boards, each under `en_US.UTF-8` and `LC_ALL=C`:
  - Each input above with a Latin-1 byte, and one cut-off two-byte sequence per script: exit 1, the guard's note naming the caller's path, no `awk:` or `tr:` line, no brace message, no file on the board added or changed.
  - `start-card.sh`: card still in Approved, no `claimed`, no comment. `move-card.sh`: card not moved. `settle-question.sh`, `resolve-ticket.sh`: card byte-identical.
  - A valid accented and CJK file in every input still lands, validator clean. Existing cases pass unchanged.
  - The closing record gives the changelog sentence and names the narrowing: the inputs listed under Traced as landing were written with exit 0 and are refused now.
- **Open calls**: none
- **Back if**:
  - `utf8_free` is not on `main`, or landed in another shape.
  - The fix needs `lib.sh`, `lease.sh`, `lint-ask.sh` or `utf8_arg`.
  - A bad byte from a file input of these six scripts still reaches the board.
  - A check changes the code or message of an existing single-fault refusal other than the `post-ask.sh --body` line.
