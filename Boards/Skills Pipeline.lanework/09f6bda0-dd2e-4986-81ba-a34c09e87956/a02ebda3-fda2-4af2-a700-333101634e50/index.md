---
schema: 1
kind: card
title: "Five scripts write carry-on stderr lines that a broken error stream can disturb"
order: 17408
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-05T17:10:48Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:48:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:18:26Z
---
Five scripts will drop a carry-on stderr line they cannot write, so a broken or closed error stream no longer changes their exit, stdout or cleanup.

## What is wrong

These scripts write carry-on lines with a bare `echo`, `printf` or block to stderr. `side_note` (`lanework/scripts/lib.sh`) is the helper that makes such a line safe, and none of them uses it.

Measured on `/bin/bash` 3.2 under `set -euo pipefail`, for a bare `echo` or `printf` in the main body:

| stderr | bare | with `\|\| true` added |
|---|---|---|
| closed (`2>&-`) | exit 1, nothing on stdout | exit 0, stdout clean |
| reader-less pipe, SIGPIPE default | the script dies, exit 141 | still exit 141 |
| reader-less pipe, SIGPIPE ignored | exit 1, the text lands on stdout | exit 0, the text still lands on stdout and in the next `$(...)` capture |

- Only the ignored-SIGPIPE pipe leaks: the failed write stays in bash's buffer and is prepended to later captures.
- With stderr closed, a `{ ...; } >&2` block or a write in a function called under `if` does not end the script.
- Inside an EXIT trap, a failed bare write ends the trap there, in all three states, with exit 1. With a reader-less pipe, under either SIGPIPE setting, the text also lands on stdout.

What that does:

- `file-card.sh`, no-validator line: exit 141 or 1 after the card is already in the lane, in all three states, so a retry would file it twice.
- `post-comment.sh`, `--release` with no lease held: exit 141 or 1 after the comment landed, which invites a duplicate. Its no-`lease.sh` line and lint output refuse the post. All three measured in all three states.
- `post-ask.sh` captures `post-comment.sh`'s stdout as the comment id, so text leaked under the ignored-SIGPIPE pipe lands in that capture (read from the code).
- `commit-board.sh`, skipped path or failed fetch: nothing committed. With a reader-less pipe the lock is left behind too (measured). With stderr closed the lock should be removed (read, and reproduced only in a stand-in of the same shape).
- `commit-board.sh`, rejected push: with a reader-less pipe the commit stays on the branch unpushed, not un-committed, and the lock is left (measured). With stderr closed, the same is expected: the run ends before the un-commit, and the trap stops at its `interrupted` line (read, not run).
- `commit-board.sh`, lines written by the EXIT trap after a good push: exit 1, and the lock and save file are left, because the trap stops before its cleanup. Measured in the script with a reader-less pipe and SIGPIPE default; the stand-in shows the lock left in the other two states.

The comment on `side_note` also overstates the trap: with and without `trap '' PIPE`, stdout and exit were the same with stderr closed and with a reader-less pipe under both SIGPIPE settings, in the main body and in an EXIT trap.

## Proposal

The rule is by behavior: a stderr line the script writes and then carries on from goes through `side_note`. The text of every line stays as it is.

`work/scripts/post-comment.sh`, three:

- `[ -z "$LO" ] || printf '%s\n' "$LO" >&2` (non-fatal lint output)
- `note: no lanework/scripts/lease.sh beside work`
- `--release: this session holds no lease on`

`work/scripts/file-card.sh`, one:

- `note: no .schema/bin/lanework-validate.py on the board`

`plan/scripts/resolve-ticket.sh`, two:

- `note: no lanework/scripts/lease.sh beside plan`
- `resolved, but lease.sh release failed`: `RC=1` and the script goes on to unblock tickets, so by the rule it is carry-on. A failed write here would end the run before the unblock (read from the code, not run).

`discovery/scripts/file-question.sh`, two:

- `lint-ask warning:` (two lines, passed as one argument)
- `warning: no lint-ask.sh at`

`work/scripts/commit-board.sh`, by the function they sit in:

| where | line, by a fragment |
|---|---|
| `release` (EXIT trap) | `HEAD reset to ... during the run` |
| `release` | `HEAD moved to ... during the run` |
| `release` | `interrupted: ... committed and pushed` |
| `release` | `interrupted: ... committed, not confirmed pushed` |
| `reclaim` | `reclaimed the lock of pid` |
| `take_lock` | `waiting on the lock held by pid` |
| `sync` | `fetch from origin failed; committing locally` |
| `sync_index` | `warning: could not sync the real index` |
| `restore_index` | `the saved entries (...) are gone` |
| `restore` | `warning: could not restore the index` |
| `restore` | the `the saved entries are kept in` block, captured into one argument |
| retry loop | `note: ... neither on disk nor in HEAD; skipped` |
| retry loop | `push of ... rejected (try N of 5); retrying` |
| retry loop | `push rejected (try N of 5); un-committing` |
| retry loop | both `\|\| echo "  git: git push output unavailable"` fallbacks after `sed` |
| after the loop | `WARNING: the stash count changed` |

- The two `sed` fallbacks matter: with a broken stderr `sed` fails, so the bare fallback runs and kills the script just after the routed retry line.
- The EXIT-trap lines are included. `side_note` behaves there as it does in the main body.
- The `sed ... >&2 ... || true` after a failed fetch is an external command and stays.

`lanework/scripts/lib.sh`: reword the comment on `side_note`. `exec 1>&2 || exit 0` keeps the text off stdout, `|| true` keeps the exit, and the trap only makes both SIGPIPE settings take one path. The trap stays.

**Not in this card**: lines after which the script ends, such as a refusal followed by a nonzero `exit`; `|| true` on a bare `echo`; dropping the trap; Python stderr prints; any change of wording; other scripts.

Two routed lines are followed by `return 1` and are in: `the saved entries (...) are gone` and the `the saved entries are kept in` block. Their callers carry on.

## Files

| path | change |
|---|---|
| `skills/work/scripts/post-comment.sh` | three lines through `side_note` |
| `skills/work/scripts/file-card.sh` | one |
| `skills/work/scripts/commit-board.sh` | the table above |
| `skills/plan/scripts/resolve-ticket.sh` | two |
| `skills/discovery/scripts/file-question.sh` | two |
| `skills/lanework/scripts/lib.sh` | comment only |
| `tests/smoke.sh` | cases beside the `side_note` ones in `sec_board_writes` |

No page under `docs/scripts/` states what these five do with an unwritable stderr, so none changes. The `side_note` row in `docs/scripts/lanework.md` already holds.

## Verification

- Each line with a case below: stderr closed, and a reader-less FIFO with SIGPIPE default and ignored. Documented exit, stdout the same as with stderr open, the write landed.
- Closed stderr is a plain `2>&-` on the script. Do not launch it through `perl`: observed here, that hands bash an open, unwritable stderr, which leaks like the ignored-SIGPIPE pipe. Set the SIGPIPE setting explicitly for the pipe cases.
- With stderr open, each line a case reaches is byte-identical on stderr, the saved-entries block included.
- Red at the merge-base first in each state where the line does harm there, green after. A block write under closed stderr is already harmless.
- `commit-board.sh` runs against a throwaway repo with a bare origin, and also asserts no lock and no save file left.

Routed lines a case reaches (the way to reach each):

| line | case |
|---|---|
| `post-comment.sh` lint output | `--ask` with options and no Recap |
| `post-comment.sh` no-`lease.sh` | a copy of `skills/` without it, with a session id |
| `post-comment.sh` nothing released | `--release` with no session id |
| `file-card.sh` no-validator | a board with no `.schema` |
| `resolve-ticket.sh` no-`lease.sh` | claim a ticket, then resolve from a copy of `skills/` without it |
| `resolve-ticket.sh` release failed | a stand-in `lease.sh` whose `check` passes and `release` fails; the blocked ticket must still move |
| `file-question.sh` lint warning | a copy of `skills/` with a stand-in `lint-ask.sh` that prints a warning |
| `file-question.sh` no `lint-ask.sh` | a copy of `skills/` without it |
| `HEAD reset to`, `HEAD moved to` | a `post-receive` hook that resets, or amends, in the work tree |
| `reclaimed the lock` | a dead pid in the lock |
| `fetch from origin failed` | an unreachable origin |
| `saved entries (...) are gone` | a `pre-receive` hook that rejects once and deletes the save file |
| `could not restore`, `saved entries are kept in` | the same hook garbling the save file |
| `neither on disk nor in HEAD` | one real path and one missing |
| `push of ... rejected` | an earlier unpushed commit and a hook that rejects once |
| `push rejected ...; un-committing` | a hook that rejects once |
| `stash count changed` | a `post-receive` hook that stashes in the work tree |
| both `sed` fallbacks | broken stderr only, through the two rejected-push cases |

- The `resolve-ticket.sh` and `file-question.sh` cases are proposed and were not run.
- **No case, reading alone**: both `interrupted` lines, `could not sync the real index`, `waiting on the lock`, and the open-stderr text of the two `sed` fallbacks.

- `tests/scope.sh main` names the sections to run.

## Done when

- The five scripts have no bare carry-on write to stderr from bash.
- Every case in the table passes, and no existing case changes its expected output or exit. The lines marked reading alone are checked by reading the diff.
- The comment on `side_note` claims nothing the measurement contradicts.

## Risks

- The test setup runs real git. Every step needs `set -e`, `cd "$d" || exit 1` and a check that the variable holding the directory is set, or a failed setup writes to the repo it was started in.
- With a reader-less pipe, fatal lines in `commit-board.sh` past `take_lock` likely strand the lock too (inferred from the mechanism, not run). The next run reclaims it. Worth its own card, not this one.
- Other scripts hold the same kind of line, `lease.sh`, `claim-ticket.sh`, `arm-pass.sh` and `frontier.sh` among them.
- `fix-session-name` and `fix-postask-crlf` change `tests/smoke.sh`, and the first changes `lib.sh` too: cut the branch from main after both land. Neither adds a line to the five scripts.
- The `record-warnings` branch edits `post-comment.sh` beside these lines. Its own warning pipeline already ends in `|| true` and needs no change. Whichever lands second rebases.
- [Write the fold marker in agent records once the app folds comments](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40345f41-4d43-4407-8e31-cab473385a7d) also edits `post-comment.sh`, and [Restamps miss spaced or quoted order and modified keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) edits `resolve-ticket.sh`, both in other places. No fold.

## Open calls

None.

## Recommendation

Build: the fault strands locks and invites duplicate writes, and the fix is one helper that already holds in every state measured.

## Source

Notes from the build and review of [The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8).
