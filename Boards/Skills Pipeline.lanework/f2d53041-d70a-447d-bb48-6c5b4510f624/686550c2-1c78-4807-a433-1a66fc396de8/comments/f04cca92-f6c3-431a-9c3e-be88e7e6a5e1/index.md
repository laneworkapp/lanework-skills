---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:22:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:22:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `file-card.sh` refuses a title, a `--label` or a body that is not valid UTF-8 before it stages anything; no guard inside `union_labels`**

Traced on a throwaway board with `main` at `88fea03f`. No smoke section run.

- **Traced**: the title with a label is one case of five, and the traceback is not the worst of them.
  - Bad title, no label, `en_US.UTF-8`: exit 1, nothing written, and the wrong message: `a brace in the stamp` (the awk in `stamp_lines_ok` dies).
  - Bad title, no label, `LC_ALL=C`: a traceback from `compact_fm`.
  - Bad title with `--label` or a lane default: the traceback the card names (`union_labels`).
  - Good title, bad `--label` text: a `UnicodeEncodeError` traceback.
  - Good title, bad body: **the card lands**. With a validator: exit 1 after the `mv`, the failing card left in the lane. Without one: exit 0.
  - A valid accented and CJK title with a label files cleanly.
- **Approach**: check the inputs, not the readers. Before the stage folder is made, `file-card.sh` tests the title and every `--label` value, then the body file. An argument that fails: exit 2, nothing written, a line naming which argument. A body that fails: exit 1, nothing written, the note of the file guard. Reasons: the guide's hard rule and the validator (`not-utf8`) leave no valid card to write from such input; one check at the door ends all five outcomes in both locales; a guard at each reader would be three patches (`stamp_lines_ok`, `compact_fm`, `union_labels`) and still let the body through.
  The test is the strict decode [the non-UTF-8 post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) settled on, so the verdict matches the validator's. The body uses that card's `utf8_free`. The argument test is a new helper in `lib.sh` beside it, for values instead of files. The body and title of the card widen to say all of this.
- **Not**:
  - Not `--card` or any other change to `union_labels`. [The label-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d-672b-4ffa-be47-0bb83e970f70) keeps the filing scripts' path through it unchanged, and with the inputs checked that path never sees a bad byte from an argument.
  - Not a transcode or a replacement character. Either writes a title nobody typed.
  - Not `LC_ALL=C` around the awk. It trades the wrong message for the traceback.
  - Not a body check after the `mv`. The validator already does that, and by then the card is on the board.
  - Not the stamp values here. A bad byte in `--name`, `--model` or `--session` gives the same wrong brace message (traceback under `C`), but its home is `stamp_args_ok`, which fourteen scripts call and every skill's docs page describes. A follow-up card, named in Risks.
  - Not the other filing scripts (`file-ticket.sh`, `file-question.sh`, `file-record.sh`, `found-board.sh`, the `--attach` names of `post-comment.sh`). They pass a title through the same `title_str` and `compact_fm` and were not run. A second follow-up card, named in Risks, which reuses the helper.
- **Split and order**: one worker. Build after `fix-utf8` (the post-ask card above) is on `main`: this card calls its `utf8_free` and puts the new helper beside it. No dependency on the other four fixes in flight; `fix-label-read` edits `lib.sh`, `docs/scripts/` and `tests/smoke.sh` in other hunks. Files: `skills/lanework/scripts/lib.sh`, `skills/work/scripts/file-card.sh` (the calls, the header's exit lines), `docs/scripts/work.md`, `docs/scripts/lanework.md`, `tests/smoke.sh`. Tests first, in their own commit, red.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff touches `union_labels`, `stamp_args_ok` or a reader's locale.
- **Verify**: new smoke cases on a throwaway board, each under `en_US.UTF-8` and `LC_ALL=C`:
  - A Latin-1 byte in the title: alone, with `--label`, and with a lane default. A cut-off two-byte sequence in the title. A bad byte in a `--label`. Each: exit 2, a line naming the argument, no `Traceback`, no `awk:` line, no brace message, no new card folder in the lane.
  - A bad byte in the body, on a board with a validator and on one without: exit 1, the guard's note, no new card folder.
  - A valid accented and CJK title with a label and such a body still files, validator clean (passes before and after).
  - The helper and the validator agree on every shape the post-ask card lists (encoded surrogate, overlong pair, a code point above U+10FFFF).
  - The existing filing cases pass unchanged. `lib.sh` is a full-run row in `tests/scope.sh`.
  - The closing record gives the changelog sentence and names the narrowing: a body with a bad byte was filed before (exit 0 on a board with no validator) and is refused now.
- **Open calls**: none
- **Back if**:
  - `utf8_free` lands on `main` in a shape other than its card's proposal, or does not land.
  - The helper and the validator disagree on any shape.
  - A bad byte still reaches the staged file from an input of `file-card.sh` other than the stamp values.
  - The fix needs a change to `union_labels`, `compact_fm`, `stamp_args_ok` or `heal-board.py`.
