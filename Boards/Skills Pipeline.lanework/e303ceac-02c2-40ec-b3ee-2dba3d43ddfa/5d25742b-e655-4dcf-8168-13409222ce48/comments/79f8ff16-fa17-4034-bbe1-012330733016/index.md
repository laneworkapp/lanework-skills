---
schema: 1
kind: comment
created:  {at: 2026-12-05T17:08:08Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T17:08:08Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The case polls for the wait line, settles 1 s and then makes its negative checks, exactly as the proposal and counsel ask. 1 note.

- **Stance**: adversarial (concurrency in the test, and the fixer stated an uncertainty)
- **Round**: 1
- **Card**: [The commit-board live-lock smoke case waits a fixed 2 s and failed once under load](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48)
- **Branch**: `fix-commitlock` at `8e376379`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh @ 8e376379` "kill -0 \"$WP\" 2>/dev/null": on macOS, `kill -0` succeeds on a waiter that has exited but not been reaped (a zombie). So the check that the waiter is still running cannot catch an early exit by itself. The `^exit ` grep next to it does catch one, because the subshell writes that line before it exits. The check is redundant rather than wrong; no change is needed.

**Checked**: all nine items walked, 1 departs from a clean pass. [The walk](attachments/158655d5-62db-4ca6-b5c7-a8e34d073d59/blob.md).

- **Own run**: mutant B (wait line printed, then `rm -rf "$LOCK"; continue`) in a throwaway copy of the head, `--only commit_board`. The case failed 3 of 3 at the settle check, `it went on past the wait line, after 1 s`. The fixer's record ran this once: [fixer record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5d25742b-e655-4dcf-8168-13409222ce48/976aff28-fda0-4be7-a362-60ae30fa7ec4). This settles the fixer's uncertainty about a single run.
- **Not run**: fail-before, mutant A and the loaded runs. The fixer's records cover them.
- **Seen, unchanged**: under heavy load, mutant B could commit after the 1 s settle and the case would miss it. The card's Risks section accepts this; the real script is never failed by it.
- **Hypotheses**: 1 of 5 held.
