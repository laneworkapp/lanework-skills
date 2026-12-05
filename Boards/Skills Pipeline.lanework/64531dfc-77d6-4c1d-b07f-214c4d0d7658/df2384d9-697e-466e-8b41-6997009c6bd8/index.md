---
schema: 1
kind: card
title: "The stderr notes in move-card and label-card land on stdout when stderr is a broken pipe"
order: 15360
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T14:58:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
waiting: {for: anyone, since: 2026-12-05T12:36:17Z, comment: a7b4ed73-53d3-49e6-93c1-54830acfaba1}
modified: {at: 2026-12-05T12:36:18Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The stderr notes in `move-card.sh` and `label-card.sh` stop changing what the scripts print on stdout, what they exit with and what they write, whatever state stderr is in.

## What is wrong

Three notes are written as `( trap '' PIPE; echo "..." >&2 ) || true`: the unstaked note and the retired-key note in `move-card.sh`, and the retired-key note in `label-card.sh`. That survives a closed stderr (`2>&-`). It does not survive a pipe whose reader has gone: `/bin/bash` 3.2 keeps the failed `echo` in its buffer and flushes it to stdout when the subshell exits. A caller that reads stdout as the card path gets two lines.

The same two scripts hold four more notes written as a bare `echo "..." >&2`, with no guard: no `lanework/scripts/lease.sh` beside `work`, and no `.schema/bin/lanework-validate.py` on the board, one of each per script. Under `set -euo pipefail` a failed write ends the script (measured):

| note | when it is written | closed stderr | broken pipe |
|---|---|---|---|
| no validator, `move-card.sh` | after the move | card moved, exit 1, no path | card moved, exit 141, no path |
| no validator, `label-card.sh` | before the write | exit 1, nothing written | exit 141, nothing written |
| no `lease.sh`, both | before the write | exit 1, nothing written | not run |

Repro, run in bash from the repo root:

```sh
S=$PWD/skills; T=$(mktemp -d); B=$T/t.lanework
$S/lanework/scripts/found-board.sh $B --index $S/lanework/templates/pipeline-index.md --lanes $S/lanework/templates/pipeline-lanes.md --var project=Acme --var verified=x --model m >/dev/null
echo Body. > $T/b.md
new() { $S/work/scripts/file-card.sh $B Ideas "$1" --body $T/b.md --model m 2>/dev/null; }
mkfifo $T/f; exec 8<>$T/f 9>$T/f 8>&-      # fd 9: a pipe with no reader
# bare note: no validator on the board
C=$(new One); $S/work/scripts/move-card.sh $B ${C##*/} Shaping --model m 2>&-; echo "exit $?"     # moved, exit 1
C=$(new Two); $S/work/scripts/move-card.sh $B ${C##*/} Shaping --model m 2>&9; echo "exit $?"     # moved, exit 141
# guarded note: with a validator, an unstaked move into Active
cp -R "Boards/Skills Pipeline.lanework/.schema" $B/.schema
C=$(new Three); CLAUDE_CODE_SESSION_ID=x $S/work/scripts/move-card.sh $B ${C##*/} Active --model m 2>&9; echo "exit $?"   # note and path both on stdout, exit 0
```

No other script under `skills/` uses the guarded form.

## Proposal

- Add one function to `skills/lanework/scripts/lib.sh`, which both scripts already source:

```sh
# side_note <text>: one stderr line that never changes the exit or stdout. Both parts are needed: trap '' PIPE keeps a
# broken pipe from killing the shell; exec ... || exit 0 keeps the text off stdout when stderr is closed or unwritable.
side_note() { ( trap '' PIPE; exec 1>&2 || exit 0; echo "$1" ) || true; }
```

- Call it for all seven notes in the two scripts: the three guarded ones and the four bare ones. Note texts do not change. Refusal messages and the validator's own output on stderr stay as they are. This scope is the open call below.

Measured on `/bin/bash`, the function form leaves stdout holding only the caller's own output under a broken pipe and under `2>&-`, and with an open stderr the note still arrives there.

Routes rejected: `printf` in place of `echo` leaks the same way. Dropping `|| exit 0` prints the note to stdout under `2>&-`. Testing `[ -t 2 ]` or probing stderr first leaves a pipe free to close between probe and write. Dropping the notes loses them for every working caller.

## Files

- `skills/lanework/scripts/lib.sh`: `side_note` and its comment.
- `skills/work/scripts/move-card.sh`: the unstaked note, the retired-key note, the no-`lease.sh` note and the no-validator note call `side_note`. The comment above the unstaked note shrinks to a pointer to the function.
- `skills/work/scripts/label-card.sh`: the retired-key note, the no-`lease.sh` note and the no-validator note call `side_note`.
- `tests/smoke.sh`: the cases below, in `sec_board_writes` and `sec_start_card`.
- `docs/scripts/work.md`: the `move-card.sh` and `label-card.sh` notes say once that a note which cannot be written is dropped and changes neither the output nor the exit.

No Markdown under `skills/` changes, so the README sizes rows do not move.

## Verification

Each new case sends stderr to a pipe with no reader, made as in the repro (`mkfifo`, both ends, then the read end closed). A `>(exec true)` reader can still be alive when the note is written, so it can pass by accident. Each case asserts: stdout is exactly the card path, exit 0, the write landed.

- `sec_board_writes`, beside the closed-stderr retired-key case: the retired-key note, both scripts.
- `sec_start_card`, beside case 12: the unstaked note.
- `sec_board_writes`: the no-validator note, both scripts, on a board with no `.schema`, under the dead pipe and under `2>&-`.
- `sec_board_writes`: the no-`lease.sh` note, both scripts, run from a scratch copy of `skills/` without `lease.sh`, under the dead pipe and under `2>&-`.
- With stderr open, each of the four formerly bare notes appears on stderr. No case greps them today.
- Fail-before: every new dead-pipe and closed-stderr case is run once against the unfixed scripts and seen red (two lines on stdout, or a non-zero exit). Pass-after: `tests/smoke.sh --only board_writes,start_card`, then the full run.

## Done when

- With stderr on a pipe with no reader or closed, each of the seven note paths leaves stdout as the card path alone, exits 0 and writes the card.
- With stderr open, each note's text is on stderr, unchanged.
- Neither script has a `note:` line written with a bare `echo ... >&2` or the old subshell form.
- Every existing smoke case passes with no change to its expected stdout or exit, the closed-stderr cases in `sec_board_writes` and `sec_start_card` included.

## Risks

- The two guard parts look removable. The function's comment names what each one stops, and the closed-stderr and dead-pipe cases fail without them.
- Behavior change: a run with an unwritable stderr that is refused today by a bare note (`label-card.sh` with no validator, either script with no `lease.sh`) will go through. That is the same run with a working stderr.
- `post-comment.sh`, `file-card.sh`, `commit-board.sh` and `plan`'s `resolve-ticket.sh` also write bare notes. They are outside this card under either answer to the open call.
- [label-card drops a comment inside a block labels list](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7e683652-0daa-4ca2-9f89-c48021fd694f) also edits `label-card.sh` and `lib.sh`, in other places. Build them one after the other. No fold.

## Recommendation

Build: a small fix, measured in both directions, with one function for the construct instead of three or seven copies.

## Open calls

- Scope. **A (recommended)**: route all seven notes in the two scripts through the function. **B**: fix only the three guarded notes here, and file the four bare ones as their own card in Issues.

## Source

A note from the review of [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d).
