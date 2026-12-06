---
schema: 1
kind: card
title: "start-card loses a piped --comment"
order: 32768
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:41:42Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:09:35Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T09:39:35Z
---
`start-card.sh` reads `--comment` once, so a piped START lands whole.

## What is wrong

The script's `awk` reads line 1 from the path, then `post-comment.sh` opens the same path again. Run on a throwaway board with a stand-in `lease.sh`, a 36-byte and a 141 KB START. Every run exited 0 and moved the card to `Active`:

| `--comment` | 36 bytes | 141 KB |
|---|---|---|
| A pipe (process substitution) | Empty comment | 9,951 bytes of the tail |
| `/dev/stdin` from a pipe | Empty | Empty |
| `/dev/stdin` from a file | Empty | Empty |

A directory as `--comment` exits 1, but as "no START record", not as unreadable.

## Proposal

As [counsel ruled](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af14186f-e0bd-4597-b6d0-a86a05f33e6c/423e3c5b-7cdb-42db-a07c-97f640263ff3).

- Right after the readable check, copy `--comment` to a `mktemp` file. The first-line test and `post-comment.sh` read the copy.
- A copy that fails is the script's own unreadable-`--comment` refusal: exit 1, nothing written, the caller's path named. A directory gets this.
- Removal on every exit: an `EXIT` trap set with the copy covers the early refusals. `cleanup` replaces that trap, so it removes the copy too, **after** its `wait` for the child: on a signal `post-comment.sh` may not have opened the copy yet.
- Not changed: no refusal of pipes, what the undo undoes, `post-comment.sh`, `lease.sh`.

## Files

- `skills/work/scripts/start-card.sh`: the copy, `cleanup`, the header.
- `docs/scripts/work.md`: `start-card.sh`'s `--comment F` row says a pipe or `/dev/stdin` is read once and whole.
- `tests/smoke.sh`: the cases below, in `sec_start_card`.

## Verification

| Case | Before | After |
|---|---|---|
| A pipe and `/dev/stdin` from a file, under and over 64 KB | Bytes lost, exit 0 | Byte-identical START, card in the working lane, lease this session's |
| A directory | "no START record" | The unreadable refusal, nothing written |
| A piped body that is no START | Exit 1 | Exit 1, no stake, no move (pin) |

- No copy is left in `TMPDIR` after a success, each refusal, a failed stake and a signal.
- The existing signal and undo cases stay green.
- `bash -n` and the sections `tests/scope.sh main` names.

## Done when

- Every case passes and the header and docs row say it.

## Risks

- Order: after [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) (`build-piped-body`, in build), to share its pipe cases in `tests/smoke.sh` and its sentence in `docs/scripts/work.md`. The code does not depend on it.
- Branches: none of the five fixes is needed. [The carry-on stderr card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`fix-side-note`) does not list `start-card.sh` among its files.
- A `SIGKILL` leaves the copy, as it leaves the script's other temp file.
- Back to counsel if the copy cannot be removed on every exit without changing the undo, or a `post-comment.sh` message would name the copy's path.

## Open calls

None.

## Recommendation

Build: a start reports success with an empty or headless START (sonnet, standard review; adversarial if the diff changes what the exit trap undoes, or an exit code).

## Source

[Counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd/444a07b4-4e2b-4b97-90bc-46153b484351) on [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd).
