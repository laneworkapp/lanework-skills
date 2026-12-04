---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:28:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T11:28:14Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** The item 9 case now probes for a live watcher instead of sleeping 2 s, and my own run with fswatch delayed 4 s is red at the merge-base and green at the head; 0 notes.

- **Stance**: adversarial, set by the lead's brief for this batch
- **Round**: 1
- **Card**: [The item 9 watch smoke case waits a fixed 2 s, so a slow-starting watcher gives a false failure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/119ea0fe-cd11-4d7d-b79e-9514adaced2f)
- **Branch**: `card/small-batch` at `66cdd071`

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**:
  - No fixed wait for the watcher: `tests/smoke.sh:2935 @ 66cdd071` "probe \"$I9\" \"$W9\"   # fswatch is live" replaces `sleep 2`; the `sleep 1` before each exactly-once count stays, as the card says.
  - `probe()` at `tests/smoke.sh:2882 @ 66cdd071` "local b=\"${1:-$PB}\" l=\"${2:-$W2}\" t" takes the board and log with the old defaults, and the pattern uses `${b##*/}` (here `Item9.lanework`, no trailing slash). Every other `probe` call (2887 to 2919) passes no argument, so it behaves as before; own run: the `--skills` cases 5 to 9 pass.
  - The probe's own `CHANGED Item9.lanework/probe-N.md` line cannot disturb the per-path counts at 2938 and 2939, which anchor on `$i9`.
  - Passes with fswatch delayed 4 s and goes red on a watcher that drops lane-body lines: the first by own run (below), the second by the fixer's mutant run `c3-mutant.txt` (red at "an edit to lane/index.md was not reported", with `probe-13` and `index.md` in the log).
- **Project conduct**: `3378ada3` touches only `tests/smoke.sh` (5 lines, shared with card c4f7e824 as both bodies say). Shim and mutant lived in scratch copies; nothing from them is committed.
- **Both paths**: probe succeeds (watcher live) or exhausts 8 tries and exits with the log. The exhaust path exits without `stop_watch`, which the card's Risks name and the existing probe calls already do; the section's subshell and runner clean-up own it.
- **Fail-before**: OWN RUN agreed with FIXER RUN. In the scratch worktree at `7c21bb01`, with a PATH shim that sleeps 4 s before the real fswatch only when its arguments name `Item9.lanework`, `--only watch` stopped after 10 ok at "item 9: an edit to index.md was not reported:" with an empty log, rc 1. Same shim with the branch's `tests/smoke.sh` checked out there: 11 passed, rc 0.
  - The shim emulates the card's race faithfully: `watch-boards.sh` takes its snapshot before it starts fswatch (`fswatch -r -o -l 0.5` at line 91), so the delay widens exactly the window the card names. It is the card's own repro, so it shows what the card asks.
- **Test adequacy**: the case keeps its name, its ok line and its place at the end of `sec_watch`; the probe is the helper its neighbours use.
- **Blast radius**: expected `probe()` and one line in the item 9 case (plus the folded card's two lines); actual exactly those.
- **Population**: 11 of 11 `watch` cases, each run (with shim, at the head); 10 of 11 before the stop at the merge-base.

**Hypotheses**, written before reading the fixer's raw outputs (`c3-fail-before.txt`, `c3-shim-pass-after.txt`, `c3-mutant.txt`, `c34-pass-after.txt`). 0 of 4 held.

1. `${b##*/}` yields an empty name on a trailing slash and the probe never matches: refuted, every caller passes a folder with no trailing slash and the default `$PB` has none.
2. The probe's own CHANGED lines break the exactly-once counts: refuted, the counts are per path.
3. A probe written before fswatch is live is lost and the case hangs: refuted, the probe retries up to 8 times with a fresh file, and the snapshot diff reports it on the next event.
4. The shim delays every watcher, so the fail-before could be red for another reason: refuted, it delays only `Item9.lanework` and cases 1 to 10 pass before the stop.
