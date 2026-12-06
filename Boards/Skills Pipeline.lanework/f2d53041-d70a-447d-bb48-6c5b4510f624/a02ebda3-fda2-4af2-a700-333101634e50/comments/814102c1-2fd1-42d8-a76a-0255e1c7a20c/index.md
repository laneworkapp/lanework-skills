---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:21:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:21:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: route every carry-on stderr line in five scripts through `side_note`, keep the trap, and correct its comment.**

- **Approach**: the rule is by behaviour, not by the word `note:`. Any stderr line a script writes and then carries on from goes through `side_note` (`lanework/scripts/lib.sh`). Measured on `/bin/bash` 3.2 under `set -euo pipefail`: a bare `echo ... >&2` exits 141 (reader-less pipe) or 1 (`2>&-`); with SIGPIPE inherited as ignored it exits 1 and puts the note on stdout; `|| true` alone still leaks it to stdout. Scope by that rule:
  - `skills/work/scripts/post-comment.sh`: the no-lease.sh note, the non-fatal lint output, the `--release` nothing-released line (it runs after the comment landed, so a failure there invites a duplicate post).
  - `skills/work/scripts/file-card.sh`: the no-validator note.
  - `skills/plan/scripts/resolve-ticket.sh` (under `plan`, not `work`): the no-lease.sh note.
  - `skills/work/scripts/commit-board.sh`: the skipped-path note, both `warning:` lines, the stash WARNING, and the progress lines (lock reclaimed, waiting on the lock, fetch failed committing locally, push retry). The shaper inventories them by line and names each in the body.
  - `skills/discovery/scripts/file-question.sh`: its two lint warnings, same fault. The body says five scripts and retitles to match.
  - The comment on `side_note`: `exec 1>&2 || exit 0` and `|| true` carry the guarantee; the trap only makes both SIGPIPE dispositions take one path. Measured: with and without the trap, stdout and exit are identical in all eight cases. The trap stays: removing it changes shipped code for no gain.
- **Not**: fatal lines (`echo ... >&2; exit N`): the run fails and writes nothing either way, so they are a separate idea, not this card. `|| true` appended to a bare echo. Dropping the trap. The Python scripts' stderr prints. Changing any note's text.
- **Split and order**: one worker, one branch, cut from `main` after `fix-session-name` and `fix-postask-crlf` land (both edit `lib.sh` or `tests/smoke.sh`). The `record-warnings` branch edits `post-comment.sh` beside these lines; its own warning pipeline already ends in `|| true` with sed writing to stderr and needs no change. Whichever lands second rebases.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: per routed script, extending the existing `side_note` smoke case in `board_writes`: stderr a reader-less FIFO and `2>&-`, each with SIGPIPE default and ignored, give the documented exit, stdout unchanged, the write landed; with stderr open the line is byte-identical on stderr. Red at the merge-base first. `commit-board.sh` runs against a throwaway repo. Docs pages under `docs/scripts/` change only where they state this behaviour.
- **Open calls**: none
- **Back if**: a routed line sits inside `commit-board.sh`'s EXIT or signal trap and `side_note` behaves differently there; a line's carry-on or fatal status is unclear; the diff to `commit-board.sh` grows past swapping the write; a note needs more than one argument or a non-stderr target.

The card also needs the `plan`, `discovery` and `lanework` Skill labels beside `work`. Source: [The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/df2384d9-697e-466e-8b41-6997009c6bd8).
