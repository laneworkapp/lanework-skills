---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:28:09Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-06T06:28:09Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
---
**Verdict: APPROVE.** The copy-once fix lands every piped body whole in the three scripts and through move-card, with the two directory exit moves the card allows; two notes.

- **Stance**: standard (the adversarial trigger, lib.sh or an exit code beyond the two directory moves, did not fire)
- **Round**: 1
- **Card**: [file-card, post-comment and file-question lose a piped --body and exit 0](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd)
- **Branch**: `build-piped-body` at `743b46322890527fabb757248f736cb90faba08b`

**Blocking**: none.

**Notes**

1. [The fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd/27a58dc7-6df3-40ae-a79b-cccad47f43e1), "Limit seen, unchanged": it says `start-card.sh --comment` lands whole, and it does not. It should read: `start-card.sh --comment` still loses a piped body (its `awk` reads line 1 from the path before `post-comment.sh` opens it, so a pipe starts the card with an empty START record; [its card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c) owns it). `move-card.sh --comment` now lands whole, 8 of 8 and 100008 of 100008 bytes, pinned in `board_writes`. No `lib.sh` change, no existing smoke case changed, no `tests/scope.sh` row. The changelog sentence still stands: it names only the three scripts.
2. `skills/work/scripts/post-comment.sh` header: its exit-1 list never named an unreadable `--body` (the F line now says "a directory is unreadable"); the docs rows do. Add it when the header is next touched. Also seen: `move-card.sh --comment <directory>` now refuses (exit 1, card not moved) where it used to move the card with an empty comment; a fix, worth one line in the changelog.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/30e90900-152b-40ab-a10e-584f669aa590/blob.md).

- **Own run**: byte-identical landing reproduced across file-card (15 of 15), post-comment (15 of 15), post-ask (4 of 4), file-question (12 of 12), move-card (2 of 2); pipe, `/dev/stdin` and file, 8 bytes and 100 KB, CRLF, BOM, empty; no stage left in `TMPDIR`; two overlapping runs both landed. Confirms [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd/27a58dc7-6df3-40ae-a79b-cccad47f43e1) and adds `start-card.sh --comment` through a pipe: still empty.
- **Fail-before**: FIXER RUN checked; the directory, stage-leftover and `move-card.sh` smoke assertions are REASONED red from the diff (each section stops at its first red), and shown by hand in the fixer's repro log.
- **Merge onto `main` 9423664a**: `git merge-tree` exit 0, no conflict; `tests/smoke.sh` and two docs pages auto-merge, README untouched.
- **Static**: `tests/scope.sh --check` exit 0, `tests/check-sizes.sh` 0 wrong of 67, `tests/check-refs.sh` 0 missing of 321.
- **Not checked**: `tests/smoke.sh` (shared lock; the fixer's 551 passed not rerun), `braces`, `file-ticket.sh` and `file-record.sh` by my own run (fixer's pins read, code untouched).
