---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:22:13Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:22:13Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: refuse a card that is not valid UTF-8 before anything is written, and make the restamp's own failure the documented exit 1; no locale change in the readers**

Traced on throwaway boards with the scripts of `fix-postask-crlf` at `eb35d9ca`, under `en_US.UTF-8`. No smoke section run.

- **Traced**: the outcome turns on `CLAUDE_CODE_SESSION_ID`, not on where the byte sits in the frontmatter.
  - Session set: `post-comment.sh` runs `lease.sh check`, whose awk dies on the card's frontmatter. `post-comment.sh` refuses, `post-ask.sh` exits 1, nothing written. Counsel's five cards on [the CRLF card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b).
  - Session unset: no lease check, the ask posts, then the restamp awk in `post-ask.sh` dies. It has no failure branch, so `set -e` exits with awk's 2: posted, unmarked. The review's case, reproduced.
  - A bad byte in the body only, in a sibling comment, or in the lane's `index.md`: posts and marks, exit 0.
- **Approach**: one guard in `lib.sh` beside `bom_free` and `cr_free` (same three shapes: test, note, guard), called in `post-ask.sh` where those two are called. It refuses a card whose `index.md` is not valid UTF-8, whole file, body included: exit 1, nothing written, a message naming the file and the fix. Reasons: the guide's hard rule and the validator (`not-utf8`) already refuse such a file, so a `waiting` written to it marks a card the app does not load; it is the pattern the BOM and CR refusals set; one check ends both outcomes whatever the session.
  Second, the restamp awk's failure joins the existing "ask landed, but the card could not be restamped; set waiting by hand" branch, exit 1. That defect needs no bad byte: any awk failure there exits 2 against the header.
- **Not**:
  - `LC_ALL=C` in every reader. It crosses `lib.sh` and `lease.sh`, which every writer shares, is untested against their other callers, and its success case is an ask on a card the app refuses.
  - A frontmatter-only check. The body-only case works today, but the validator fails the file either way, and one rule for the whole file is what `cr_free` already does. This turns a working case into a refusal: it is named in the changelog entry.
  - A guard in `post-comment.sh`. A comment is a new file beside the card, no write to it (the rule `bom_free` states).
  - Fixing `lease.sh check` here. Its crash on such a card touches every leased writer. Out of scope; the proposal names it as a follow-up card for Issues.
- **Split and order**: one worker. It lands on top of `fix-postask-crlf` after that branch merges: same lines of `post-ask.sh`, same header sentence, same `docs/scripts/` pages.
- **Tier**: sonnet
- **Review**: standard. Adversarial if the diff changes any reader's locale or touches `lease.sh`.
- **Verify**: new smoke cases, each run with the session set and unset, under a UTF-8 locale: a Latin-1 byte in a quoted title, `0xFF` in a second key, a cut-off two-byte sequence, a bad byte in the body only. Each: exit 1, no comment, the card byte-identical, the refusal message and no `awk:` line on stderr. A valid multi-byte title (accented, CJK) still posts and is marked. The guard's verdict agrees with the validator's on every shape. One case forces the restamp to fail after the post and gets exit 1 with the set-by-hand message. Header exit lines, `docs/scripts/work.md` and `docs/scripts/lanework.md` updated in the same change.
- **Open calls**: none
- **Back if**: the guard and the validator disagree on any shape; a file other than the card's `index.md` turns out to crash the path before the post or between post and restamp; the restamp cannot be made to fail in a test without a bad byte; the fix needs a change to `lease.sh` or to a reader's locale.
