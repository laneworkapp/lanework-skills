---
schema: 1
kind: card
title: "The filing and founding scripts mishandle input that is not UTF-8"
order: 253952
labels:
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:23:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T19:09:12Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`file-ticket.sh`, `file-question.sh`, `file-record.sh` and `found-board.sh` refuse an argument or input file that is not valid UTF-8 before they stage anything.

## What is wrong

Measured on throwaway boards with `main` at `88fea03f`, under `en_US.UTF-8` and `LC_ALL=C`. Input holds a Latin-1 byte.

| Input | Outcome today |
|---|---|
| Title: `file-ticket.sh`, `file-record.sh --title` | Exit 1, nothing written. UTF-8: an `awk:` line and `triple brace in the frontmatter`. `C`: a traceback |
| Title and `--round`: `file-question.sh` | Traceback, nothing written |
| `--why` (ticket, question), `--depends` (question) | **Lands, exit 0** |
| `--body` (ticket, record), `--ask` (question) | **Lands, exit 0** |
| `--body` (question) | UTF-8: exit 2, a bare `awk:` line. `C`: **lands, exit 0** |
| `found-board.sh`: title, `--var` value, `--index` file | Traceback, no folder. A bad title under UTF-8 adds `tr: Illegal byte sequence` |
| `found-board.sh`: `--lanes` file | UTF-8: exit 2, **a board folder holding only `index.md` is left**. `C`: **founded, exit 0**, with the bad lane |
| Both founding wrappers: title | The `found-board.sh` failure, passed through |

The ticket's `--depends` is already refused by its link pattern. The `--attach` names of `post-comment.sh` are not a fault: exit 2, `no such file`.

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723/41f3cc95-c4a8-4c72-be11-9e0dfa069792): check at the door, with the helpers of [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) and nothing new in `lib.sh`.

**1. Arguments: `utf8_arg`, exit 2, nothing written.**

| Script | Arguments, with the name in the message | Where |
|---|---|---|
| `file-ticket.sh` | `the title`, `--why` | After the `--body` readable check |
| `file-question.sh` | `the title`, `--round`, `--why`, `a --depends` | After the `--ask` readable check |
| `file-record.sh` | `--title` | After the `--body` readable check |
| `found-board.sh` | `the title`, or `the title from the folder name` when no `--title` was given | Before the blank-title check, whose `tr` is the first reader |
| `found-board.sh` | `a --var value` | In or beside the reserved-name loop |

- A wrapper always passes `--title`, so through one the line says `the title`, which stays true.

**2. Input files: exit 1, nothing written, the file guard's note.**

- A plain file outside `/dev/` is checked in place with `utf8_free`.
- Any other input (a pipe, `<(...)`, `/dev/stdin`) is **copied once** to a temp folder that the exit trap removes. The copy is checked with `has_non_utf8` and is what every later reader reads. The refusal is `utf8_note` with the path the caller gave.
- Why the copy: a check reads the input, and a second read of a pipe is empty. Piped `--body` (ticket, record), `--ask` and `--lanes` work today, and so does a heredoc on `/dev/stdin`. A check alone would file them empty, exit 0. A heredoc on `/dev/stdin` counts as a plain file to `-f`, hence the `/dev/` rule (measured).

| Script | Files | Where |
|---|---|---|
| `file-ticket.sh` | `--body` | After the dependency checks, before the stage |
| `file-question.sh` | `--body`, `--ask` | Before the ask block is built (the body's first reader) |
| `file-record.sh` | `--body` | After the `--supersedes` and question checks, before the stage |
| `found-board.sh` | `--index`, `--lanes` | Before the label-slot `grep` (the index's first reader) |

**Not changed**: `lib.sh`, `post-comment.sh`, the founding wrappers, the templates, any reader's locale, what the board already holds, `file-record.sh --from`, `--var` keys (a key with a bad byte fills no slot). No transcoding, no replacement character, no new validator run, no general undo for a failed lanes pipeline.

**Order**: build after [the file-card fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8) is on `main`, itself after [the post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`). Take the helpers by the names and messages they landed with. One worker, one branch, sonnet, standard review (adversarial if the diff touches `lib.sh`, `post-comment.sh`, a founding wrapper or a reader's locale). Tests first, in their own commit, red.

## Files

- `skills/plan/scripts/file-ticket.sh`, `skills/discovery/scripts/file-question.sh`, `skills/discovery/scripts/file-record.sh`, `skills/lanework/scripts/found-board.sh`: the calls, the copy step, the trap, the header's exit lines.
- `docs/scripts/plan.md`: `file-ticket.sh` exit rows; the `found-plan-board.sh` exit-2 row gains the title.
- `docs/scripts/discovery.md`: `file-question.sh` and `file-record.sh` exit rows; the `found-discovery-board.sh` exit-2 row gains the title.
- `docs/scripts/lanework.md`: `found-board.sh` exit rows; the helper rows name these callers if they list callers.
- `tests/smoke.sh`: cases in `sec_plan`, `sec_discovery`, `sec_founding`.

## Verification

New cases on throwaway boards, each under `en_US.UTF-8` and `LC_ALL=C`.

| Case | Before | After |
|---|---|---|
| Each argument in the first Proposal table with a Latin-1 byte; one cut-off two-byte sequence per script | As in What is wrong | Exit 2, one line naming the argument |
| Each file in the second table with a bad byte | As in What is wrong | Exit 1, the guard's note |
| A bad byte from a pipe: ticket `--body`, `--ask`, `--lanes` | Lands, or a stray folder | Exit 1, the note |
| A folder name with a bad byte, no `--title` | `tr:` line or traceback | Exit 2, names the folder-name title |
| Each founding wrapper with a bad title | Traceback | Same code and line as `found-board.sh` |
| Valid input by pipe (ticket and record `--body`, `--ask`, `--lanes`) and by heredoc on `/dev/stdin` | Lands whole | Unchanged |
| Valid accented and CJK value in every input above | Files and founds, validator clean | Unchanged |

- Every refusal: no `Traceback`, no `awk:` or `tr:` line, no brace message, no new folder in any lane. After a `found-board.sh` refusal the board folder does not exist.
- The volume will not hold a bad folder name, so that case passes the path only.
- Match and cut stderr under `LC_ALL=C`.
- No copy folder is left in `TMPDIR` after a success or a refusal.
- The existing cases of the three sections pass unchanged. `bash -n` on the four scripts; the sections `tests/scope.sh main` names.

## Done when

- Every row of both Proposal tables is refused with its line, in both locales, and writes nothing.
- Every case above passes.
- Headers and the three docs pages say the same.
- The build's closing record gives the changelog sentence and names the narrowing: `--why`, the question's `--depends`, the bodies, `--ask` and `--lanes` (under `C`) were written before with exit 0 and are refused now.

## Risks

- **Narrowing**: as named in Done when.
- **Beyond the counsel record, the copy step**: it did not cover piped input. Checking only plain files is simpler, but a piped bad byte would still land, which is one of its back-ifs.
- **Side effect**: a piped question `--body` (an empty card, exit 0 today) and a piped `--index` (exit 1 today) now work, because they are read once. [The piped --body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) keeps `file-card.sh` and any other script.
- **Two faults at once**: a bad input can now be reported ahead of a later refusal (a bad `--index` before a non-empty folder). A single fault keeps its message.
- **Lanes pipeline**: `found-board.sh` says a failed lane is undone, and a failing `awk` before the loop is not. The check closes the one measured way in; no card is filed.
- **Left to other cards**: [the comment bodies](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) (`post-comment.sh --body` and its like), and [the stamp values](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0), which edits the same docs pages.
- **Textual overlap**: [the carry-on stderr fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) edits other lines of `file-question.sh`; [the restamp keys fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) adds cases in `sec_discovery` and `sec_plan`; [the commented values card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1) edits the same headers and exit rows; [the skill text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) works on script headers. Branch from whatever has merged.
- **Back to counsel if**: a helper is not on `main` or cannot name these inputs; the fix needs `lib.sh`, `post-comment.sh`, a template or a wrapper; a bad byte from an input of these four scripts, other than the stamp values, still reaches the board; a check changes the code or message of a single-fault refusal.

## Open calls

None.

## Recommendation

Build, after the file-card fix is on `main`: several inputs land files the validator fails with exit 0.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/686550c2-1c78-4807-a433-1a66fc396de8/f04cca92-f6c3-431a-9c3e-be88e7e6a5e1) on the file-card fix.
