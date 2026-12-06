---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:56:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:56:35Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: reset HUP in the case's own wrapper, and launch the case with HUP ignored so every run tests it.**

- **Approach**: the perl wrapper at `tests/smoke.sh` line 6977 already resets INT for the wrapped run. It resets HUP beside it. The first Done-when option is the only one that works: a non-interactive bash cannot reset or trap a signal it inherited as ignored, so "smoke resets HUP once at start-up" would need the whole run re-executed through perl.
- **The nohup proof is a smoke case, not a run line**: the launching subshell of the signal loop ignores HUP before it execs the wrapper. The case then starts from the `nohup` state from any shell, and fails without the reset wherever it runs.
- **Not**: any change to `work/scripts/commit-board.sh`. Under a real `nohup` an ignored HUP is what the caller asked for.
- **Not**: touching smoke's own `trap 'exit 129' HUP` (line 8854). Inert under `nohup` by the same bash rule, and a run started that way is meant to outlive its terminal.
- **Split and order**: one worker, on one landing branch with [A smoke check in board_writes never runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f): same file, one run for both. Both edits stay inside their sections, so the run is `static`, `board_writes` and `commit_board`.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: with the HUP reset removed, `tests/smoke.sh --only commit_board` fails at "HUP to the push wrapper did not end the run" from an ordinary shell; with it, the same line passes both from a shell and under `nohup`.
- **Open calls**: none
- **Back if**: the case still fails under `nohup` with the reset in place (something between the wrapper and the hook's sleep ignores HUP again); `tests/scope.sh main` names `full`.
