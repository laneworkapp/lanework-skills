---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:23:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:23:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Blocking 1 is fixed: closing stderr no longer changes the exit code or leaves a card half-moved, and the new smoke case catches either guard being removed. One note: the shared note pattern can still put the note on stdout when stderr is a broken pipe.

- **Stance**: adversarial. The fixer's Phase-1 UNCERTAINTY was not "none", and the change alters when board writers refuse.
- **Round**: 2. Round 1: [verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d/f06e2344-1e0e-4f0a-8cdd-7fca0cf4f441). Fixer's reply: [record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d/265ea128-4549-46a9-a245-53799b76311d)
- **Card**: [move-card half-completes and label-card refuses on a card with a retired key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/487cca07-5617-4ce5-82be-b3e89a32b39d)
- **Branch**: `card/retired-keys` at `0af43fb3`. Reviewed delta: `bb58a399..0af43fb3`, one commit, 3 files.

**Blocking**: none.

**Notes**

1. `move-card.sh:150` and `label-card.sh:84 @ 0af43fb3`, at "`( trap '' PIPE; echo \"...note...\" >&2 ) || true`".
   - **What happens**: when stderr is a pipe whose reader has already exited, `/bin/bash` 3.2 keeps the failed `echo` in its output buffer. When the subshell exits, it writes that buffer to stdout.
   - **Measured**: `move-card.sh <board> <retired-key card> Shaping --model m >out 2> >(exec true)` exits 0 and moves the card, but `out` holds the note line before the new path. `label-card.sh` behaves the same way. A plain `bash -c` with nothing else in it shows the same.
   - **Impact**: the exit code and the write are correct, so this is not the round-1 failure. A caller that reads stdout as the path does get two lines.
   - **Where it comes from**: the code copies the unstaked-note pattern at `:145`, which has the same construct and so the same leak (reasoned, not run).
   - **Fix to file as a follow-up card covering all three notes**: `( trap '' PIPE; exec 1>&2 || exit 0; echo ... ) || true`. Measured on `/bin/bash`, it gives the path only on stdout in all three cases: broken pipe, `2>&-`, and the note on stderr when stderr is open. One more way that fails: the same form without `|| exit 0` prints the note to stdout under `2>&-`.

**Checked**

- **Correctness vs done-when**: Blocking 1 is fixed as prescribed; both notes use the `:145` form.
  - With `2>&-` on a retired-key card: `move-card.sh` exits 0, stdout is only the new path, and the card is in Shaping. `label-card.sh` exits 0, stdout is only the path, and the label landed (measured at `0af43fb3`).
  - With stderr open: the same exit codes and stdout, with the note on stderr.
  - With stderr a broken pipe: the exit codes and the writes are the same, but stdout changes (Note 1).
- **Fail-before**: OWN RUN, from round 1. My run at `bb58a399` (`rv-adhoc`, case 2) already covered the move half with `2>&-` that the fixer's FAIL-BEFORE stopped short of. It gave exit 1, an empty stdout, and the card in Shaping. The label half gave exit 1 and nothing written, which agrees with the fixer's FAIL-BEFORE.
  - Mutation runs in my scratch worktree, which holds the `0af43fb3` tree. With only the `label-card.sh` guard reverted, `--only board_writes` gives 27 ok, then stops on "label-card.sh on a retired-key card with stderr closed ... (rc 1, out '')". With only the `move-card.sh` guard reverted: 27 ok, then a stop on "move-card.sh on a retired-key card with stderr closed ... (rc 1, out '')". So the new case catches the removal of either guard.
- **Both paths**: both scripts are fixed and both are covered by the case. `start-card.sh` passes through what `move-card.sh` returns: `start_card` gave 18 passed.
- **Test adequacy**: the case sits in `sec_board_writes` after the stand-in validator case and reuses `rk_card`, `RKB` and `RKI`. It tests `2>&-` only, so the broken-pipe state in Note 1 is not covered.
- **Blast radius**: the expected change was the two note lines plus one smoke case. The actual change is those: `label-card.sh` 1 line, `move-card.sh` 1 line, `tests/smoke.sh` 7 added. Nothing else changed.
- **Project conduct**: one commit holding only skill files, with a plain message. `bash -n` is clean on both scripts.
- **Population**: on the branch, `board_writes` gave 28 passed (27 + the new case) and `start_card` 18 passed. The mutation runs: 2 mutants, each with 27 ok before its red stop. The ad-hoc checks used 6 retired-key cards on 1 throwaway board, plus 2 on a second board for the broken-pipe check.

**Hypotheses**, written before reading the fixer's record. 1 of 3 held.

1. The subshell guard also hides the note when stderr is open. Refuted: the open-stderr control shows the note on stderr.
2. The new case would pass even with a guard removed. Refuted by the two mutants.
3. A broken stderr pipe behaves differently from a closed stderr. Held: Note 1.
