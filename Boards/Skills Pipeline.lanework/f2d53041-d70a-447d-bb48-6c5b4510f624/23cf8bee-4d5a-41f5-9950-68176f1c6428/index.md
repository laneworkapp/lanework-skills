---
schema: 1
kind: card
title: "Smoke fails commit_board when started under nohup"
order: 38912
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T08:39:13Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:31Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**The smoke commit_board section fails whenever the run starts with SIGHUP ignored, as `nohup` does.** The HUP-forwarding case in `tests/smoke.sh` resets only INT for the wrapped run (`$SIG{INT} = "DEFAULT"`), so a HUP the run inherited as ignored stays ignored in the push, its hook and its `sleep`; the forwarded HUP ends nothing, the 30 s alarm fires, and the section fails with "HUP to the push wrapper did not end the run".

## What is wrong

Found when two full runs of a landing branch, started under `nohup`, failed at the same case while the same code passed from a shell with HUP at its default. `origin/main` fails the same way under `nohup` and passes with HUP reset, so no script is at fault: `commit-board.sh` is right for every real launch, and only the harness depends on how it was started.

- **Why the forward lands on nothing**: `commit-board.sh`'s push wrapper (perl) installs handlers for INT, TERM and HUP and forwards each to the child's process group, but an ignored signal is inherited across `exec`, so the child (bash, the hook, its `sleep`) still ignores the forwarded HUP.
- **Checked**: a subshell with `trap '' HUP` that `exec`s perl keeps HUP ignored (the child survives a HUP to itself); the same with `$SIG{HUP} = "DEFAULT"` before `exec @ARGV` dies of it (status 129).
- **Which Done-when option works**: only the case's own wrapper. A non-interactive bash cannot reset or trap a signal it inherited as ignored, so "smoke resets HUP once at start-up" would need the whole run re-executed through perl.

## Proposal

Two edits in `sec_commit_board`, in the signal loop (`for sig in TERM HUP INT`):

1. The perl wrapper that launches the push resets HUP beside INT: `$SIG{INT} = "DEFAULT"; $SIG{HUP} = "DEFAULT"; exec @ARGV`.
2. The nohup proof is that loop itself: the backgrounded launching subshell ignores HUP (`trap '' HUP`) before it `exec`s the wrapper, so every run, from any shell, starts the case from the `nohup` state and fails without the reset. Update the comment above the loop ("Launched with INT at its default") to say HUP is launched ignored and reset.

**Not**: any change to `skills/work/scripts/commit-board.sh`. Under a real `nohup` an ignored HUP is what the caller asked for. **Not**: smoke's own `trap 'exit 129' HUP` in the runner (inert under `nohup` by the same bash rule, and a run started that way is meant to outlive its terminal).

## Files

- `tests/smoke.sh`: `sec_commit_board`, the signal-forwarding loop (wrapper line and the comment above it). No other file.

## Verification

- **Fail-before**: with the HUP reset removed (only the `trap '' HUP` kept), `tests/smoke.sh --only commit_board` fails at "commit-board: HUP to the push wrapper did not end the run", from an ordinary shell.
- **Pass-after**: with the reset, the same line passes from an ordinary shell and when started under `nohup`.
- TERM and INT iterations pass unchanged.

## Done when

- The case resets HUP as well as INT for the wrapped run.
- The case launches with HUP ignored, so a run from any shell exercises the `nohup` state, and fails without the reset.
- `commit-board.sh` and the runner's traps are untouched.

## Risks

- If the case still fails under `nohup` with the reset in place, something between the wrapper and the hook's `sleep` ignores HUP again: back to the lead, do not widen the fix.
- `trap '' HUP` in the launching subshell must come before `exec` and must not leak to the rest of the section (it is inside the backgrounded subshell only).

## Open calls

None. Settled by the counsel record.

## Landing

One worker (sonnet), one landing branch with [A smoke check in board_writes never runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e77bd2f7-4fe5-43cc-8264-cb30c9e2676f): same file, one run for both. Standard review. Expected scoped run: `static`, `board_writes`, `commit_board` (confirm with `tests/scope.sh main`; back to the lead if it names `full`).

## Recommendation

Build, with the reset in the case's own wrapper and the ignored-HUP launch as the proof, batched with the board_writes card.
