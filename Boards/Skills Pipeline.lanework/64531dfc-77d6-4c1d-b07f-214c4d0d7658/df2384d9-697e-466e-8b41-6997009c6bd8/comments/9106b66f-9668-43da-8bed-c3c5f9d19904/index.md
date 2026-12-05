---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:29:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:29:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: take the card's redirect-inside-the-subshell form, written once as a function in `lanework/scripts/lib.sh` that both scripts call**

- **Approach**: the body's construct, `( trap '' PIPE; exec 1>&2 || exit 0; echo ... ) || true`, as one note function in `lanework/scripts/lib.sh`; the three guarded notes call it. Re-measured on `/bin/bash` 3.2 in a bare `bash -c`: the current form puts the note on stdout under a broken pipe; the proposed form leaves stdout as the path alone under a broken pipe, `2>&-` and open stderr, inline and as a function under `set -euo pipefail`. One function beats three inline copies because the construct has two parts that look removable and are not (`trap '' PIPE`, `|| exit 0`): one place, one comment saying why.
- **Not**: swapping `echo` for `printf` (same leak, measured). Dropping `|| exit 0` (the note lands on stdout under `2>&-`, measured). Testing `[ -t 2 ]` or probing stderr first (a pipe closes between probe and write). Dropping the notes.
- **Split and order**: one worker, one commit for the skill change and its smoke cases. The Proposal and Files sections of the body gain `skills/lanework/scripts/lib.sh` before the card leaves Shaping.
- **Tier**: sonnet
- **Review**: standard. No trigger: no persisted data, no board format change, stdout contract unchanged for every working caller.
- **Verify**: new smoke cases run all three note paths with stderr as a pipe whose reader has gone; stdout equals the path, exit 0, the write landed. Each new case is shown red against the scripts before the fix: the pipe case can pass by accident if the reader is still alive when the note is written, so a case never seen failing proves nothing. The closed-stderr cases in `board_writes` and the start-card case 12 stay green. Open stderr still carries the note text (an existing case already greps it, or one is added).
- **Open calls**: scope. The same two scripts hold four more notes written bare, with no guard at all (no `lease.sh` beside work, no validator on the board; the validator one comes after the write). A: this card routes all seven notes through the function. B: this card stays at the three guarded notes, and the four bare ones get their own card in Issues. Recommended: A, since the function makes the extra four a one-line change each and the after-write one is the same fault class.
- **Back if**: a new pipe case cannot be made to fail against the unfixed scripts; the fix changes stdout or the exit of any existing smoke case; the function needs anything of `lib.sh` beyond being sourced; a third script turns out to carry a guarded note.
