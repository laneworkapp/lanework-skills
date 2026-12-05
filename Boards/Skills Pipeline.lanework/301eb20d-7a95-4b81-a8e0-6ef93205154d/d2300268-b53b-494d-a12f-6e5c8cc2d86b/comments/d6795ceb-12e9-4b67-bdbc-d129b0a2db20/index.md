---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:01:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:01:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `post-ask.sh` refuses a card it cannot restamp before the ask is posted, through the shared CR guard; it gains no CRLF write**

- **Approach**:
  - **Refuse first.** The CR check sits where the byte-order-mark check on the card sits, ahead of the key, the lint, the clock wait and `post-comment.sh`. Exit 1, nothing written, the guard's own message. This beats a restamp that keeps CRLF: `label-card.sh`, `move-card.sh` and the lease already refuse a CRLF card, and the shell-reader fix adds two more refusals, so one rule holds across the scripts (a file with a CR in it is not rewritten).
  - **The guard as merged.** Call the `lib.sh` guard that [the shell-reader fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2) adds, by the name and message it merges with. A CR anywhere in the file refuses, body included. Accepted narrowing: a card with LF frontmatter and a CR only in its body restamps today and is refused after. The docs row says so.
  - **The same defect without a CR.** The restamp also fails after the ask lands when the card's first line is not `---`. The shaper measures it on a throwaway board. Reproduced → it is fixed here, with the check and wording `move-card.sh` uses for "no frontmatter", at the same place. Not reproduced → the body says what was measured.
  - **`post-comment.sh --release`** writes the card after the comment lands and checks only the mark. The shaper measures it on a CRLF card. Comment lands and the card write fails → the same guard at its mark check, on this card. Otherwise one line in the body with the result.
  - **The late path stays.** "Ask landed, card could not be restamped" remains for a card that changes between the check and the write. Its exit code and message are unchanged.
- **Not**:
  - Not a line-end-keeping restamp. That is new CRLF writing in one script while every sibling refuses; it belongs to a card about all the writers, if ever.
  - Not a second CR check written inside `post-ask.sh`, and not a frontmatter-only variant: two rules and two messages for one condition.
  - Not posting the ask and then repairing or deleting the comment on failure. A deletion is harder to undo than a refusal.
  - Not a change to `lib.sh` on this card.
- **Split and order**: one worker, one branch. Built only after the shell-reader fix is merged to `main`, never in parallel with it. Test first in its own commit, red, then the script, then its header and `docs/scripts/work.md` (the exit-1 "nothing written" row gains the cause; the "ask landed" row stays). Files: `skills/work/scripts/post-ask.sh`, `skills/work/scripts/post-comment.sh` only if the `--release` measurement calls for it, `docs/scripts/work.md`, `tests/smoke.sh`.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: standard. No trigger in the diff as decided; the lead raises it if one fires.
- **Verify**:
  - A CRLF card, at the key gate and below it (the old form): exit 1, no comment folder created, the card byte-identical, the guard's message on stderr. Red before the fix (today: a comment folder appears).
  - A card with LF frontmatter and a CR in the body: the same refusal.
  - An LF card: the ask posts and `waiting` is set, byte-identical to today's output apart from stamps.
  - Each measured sibling case that was ruled in, the same three assertions.
  - `tests/smoke.sh --only post_comment,lint_ask`, then the whole of `tests/smoke.sh` before merge.
- **Open calls**: none
- **Back if**:
  - the merged guard is not a whole-file check, has no single message, or cannot be called on one file before the first write
  - the shell-reader fix closes without the guard
  - a third cause of "ask landed, card not marked" is found that can be known before the post
  - the refusal would need a new exit code or a change to the exit-3 lease path
