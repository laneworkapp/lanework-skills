---
schema: 1
kind: card
title: "Refuse a body file that is not UTF-8 in six comment and ruling scripts"
order: 254976
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "discovery", kind: {type: "skill", text: "Skill"}}
  - {text: "plan", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:27:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T19:09:14Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-comment.sh`, `post-ask.sh`, `move-card.sh`, `start-card.sh`, `settle-question.sh` and `resolve-ticket.sh` refuse a body file that is not valid UTF-8 before anything is written.

## What is wrong

Counsel's runs on throwaway boards, `main` at `88fea03f`: [the record and its attachment](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0/6ab0faf0-aa7f-4b1d-9bda-dd5bf35f2fa8).

| Input with a bad byte | Today |
|---|---|
| `post-comment.sh --body`, `move-card.sh --comment`, `start-card.sh --comment` (after line 1), `resolve-ticket.sh --resolution` | **Lands, exit 0** |
| `settle-question.sh --ruling`, `--record`; `start-card.sh --comment` (on line 1) | `C`: lands. UTF-8: a bare `tr:` or `awk:` line, nothing written |
| `post-comment.sh --ask` block | Nothing written; under UTF-8 an `awk:` line and the wrong `a brace in the stamp` |
| `post-ask.sh --body` | Refused by the lint, without naming the caller's file |

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0/6ab0faf0-aa7f-4b1d-9bda-dd5bf35f2fa8) and [its check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0/50c0dfb8-706b-4f0f-82ee-4da91a59f60e).

- Call `utf8_free` on each input file, after the script's readable check and ahead of that file's first reader and of any stake, lease check or stage. Exit 1 with the guard's note, also in the two scripts whose unreadable-file exit is 2.
- Inputs: `post-comment.sh --body`, `--ask`; `post-ask.sh --body`; `move-card.sh --comment`; `start-card.sh --comment`; `settle-question.sh --ruling`, `--record`; `resolve-ticket.sh --resolution`.
- **Condition**: check only a regular file whose path is not under `/dev/`. A piped input is already lost in `post-comment.sh` only: `--ruling`, `--resolution` and `post-ask.sh --body` read a pipe once and work today, and a guard that reads first empties them with exit 0 ([the runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0/dca580ea-779e-4a00-af1e-0fdc34908580)).
- **One exception**: where `post-comment.sh` already holds the read-once copy of `--body` from [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd), its check reads the copy with no condition (`has_non_utf8`, the note naming the caller's path), so a bad piped byte is refused there.

Not changed: `--option` texts, `--attach`, stamp values ([its card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0)), `lease.sh` and `claim-ticket.sh` records, `lib.sh`, any reader's locale, no transcoding. No copy step here: the piped-body loss is [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd)'s.

**Order**: build after [the post-ask card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (`fix-utf8`) is on `main`, using the helper names it landed with. When last read, that branch held test cases and no `utf8_free` yet. No other branch in flight is needed. With [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) also approved, that card builds first. This one does not wait for it: built first, `post-comment.sh` takes the condition like the other five, and that card moves the check onto its copy.

One worker, one branch, sonnet, standard review (adversarial if the diff touches `lib.sh`, `lease.sh`, `lint-ask.sh` or a reader's locale). Tests first, in their own commit, red.

## Files

- `skills/work/scripts/`: `post-comment.sh`, `post-ask.sh`, `move-card.sh`, `start-card.sh`; `skills/discovery/scripts/settle-question.sh`; `skills/plan/scripts/resolve-ticket.sh`. In each, the call and the header's exit-1 list.
- `docs/scripts/work.md`, `discovery.md`, `plan.md`: the new exit-1 cause; `lanework.md` if the `utf8_free` row lists callers.
- `tests/smoke.sh`: the cases below.

## Verification

New cases on throwaway boards, each under `en_US.UTF-8` and `LC_ALL=C`.

- Each input with a Latin-1 byte, and one cut-off two-byte sequence per script: exit 1, the guard's note naming the caller's path, no `awk:`, `tr:` or brace message, no board file added or changed. Before: the table above.
- `start-card.sh`: card still in Approved, no `claimed`, no comment. `move-card.sh`: not moved. `settle-question.sh`, `resolve-ticket.sh`: card byte-identical.
- A valid accented and CJK file in every input still lands, validator clean.
- Valid text through `<(...)` on `--ruling`, `--resolution` and `post-ask.sh --body`, and a heredoc on `--ruling /dev/stdin`, still lands whole. Passes before and after.
- Only when the read-once copy is on `main`: a bad byte piped to `post-comment.sh --body`, and through `move-card.sh --comment`, exits 1 with nothing written.
- Existing cases pass unchanged. Run the sections `tests/scope.sh main` names.

## Done when

- Every input above, as a regular file with a bad byte, exits 1 with the guard's note and the board unchanged.
- The piped cases with valid text land as they do on `main`.
- Headers and docs pages say the same.
- The closing record gives the changelog sentence and names the narrowing: inputs that were written with exit 0 are refused now.

## Risks

- **Narrowing**: as in Done when.
- **Limitation**: a bad byte piped to `--ruling`, `--resolution` or `post-ask.sh --body` lands as today; no card is filed for it.
- Crosses [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) in `post-comment.sh`: whichever builds second settles where the check reads (Order).
- Textual overlap only: [the restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (`fix-restamp`), [the stderr lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) (`fix-side-note`), and [the filing scripts card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723) in the smoke sections and docs pages.
- Back to counsel if: `utf8_free` is not on `main` or landed in another shape; the fix needs `lib.sh`, `lease.sh`, `lint-ask.sh` or `utf8_arg`; a bad byte from a regular file still reaches the board; an existing single-fault refusal changes code or message, other than the `post-ask.sh --body` line.

## Open calls

None.

## Recommendation

Build, once `fix-utf8` is on `main`.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723/41f3cc95-c4a8-4c72-be11-9e0dfa069792) on [the filing scripts card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723).
