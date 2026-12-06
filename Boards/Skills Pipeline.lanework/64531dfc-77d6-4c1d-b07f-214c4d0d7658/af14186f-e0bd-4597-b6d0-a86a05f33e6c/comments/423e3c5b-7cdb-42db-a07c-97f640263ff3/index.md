---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:49:22Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:49:22Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `start-card.sh` copies `--comment` once, right after its readable check; the first-line test and `post-comment.sh` read the copy**

- **Approach**: read once, as [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) rules for `--body`. The copy is a regular file, so the START test, the undo's first-line match and the posted record all see the same bytes. A copy that fails is the script's own unreadable `--comment` refusal: exit 1, nothing written, the caller's path named. A directory then gets that refusal.
- **Not**:
  - Not a refusal of a `--comment` that is not a regular file: `/dev/stdin` from a file passes that test and still loses bytes.
  - Not reading line 1 from what `post-comment.sh` landed: the START test must come before the stake.
  - Not a change to `post-comment.sh`, `lease.sh` or what the undo undoes.
- **Split and order**: one worker. It needs no other card to work: the copy fixes it on today's main. It lands after the piped body card only to share that card's pipe cases in `tests/smoke.sh` and its sentence in `docs/scripts/work.md`. [The carry-on stderr card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`fix-side-note`) may edit other lines of `start-card.sh`: branch from main after it. The other four fixes in build are not needed. Files: `skills/work/scripts/start-card.sh` (code and header), `docs/scripts/work.md`, `tests/smoke.sh`.
- **Tier**: sonnet to shape (short), sonnet to build
- **Review**: standard. Adversarial if the diff changes what the exit trap undoes, or an exit code other than the directory case.
- **Verify**: red first, on a throwaway board with a fake session: `--comment` through a pipe and through `/dev/stdin` from a file, under and over 64 KB. The landed START is byte-identical to the source, the card is in the working lane, the lease is this session's. A piped body that is no START: exit 1, no stake, no move. A directory: the unreadable refusal. No copy is left in `TMPDIR` after a success, each refusal, a failed stake and a signal. The existing signal and undo cases stay green.
- **Open calls**: none
- **Back if**: the copy cannot be removed on every exit without touching the undo; `post-comment.sh` messages that name the copy's path must name the caller's.
