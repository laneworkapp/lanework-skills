---
schema: 1
kind: card
title: "Scenario runs fail when the agent cd's into the checkout: bash 3.2 here-documents land in the denied working directory"
order: -307.19999999999993
labels:
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
  - {text: "Medium", rank: 2, kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}}
created:  {at: 2026-12-06T15:25:10Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T18:32:27Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
Scenario runs that `cd` into the checkout fail every bash here-document and measure nothing; after this card the runner lets the temp file land somewhere writable and marks any run that still shows the error as void, not failed.

## What is wrong

macOS `/bin/bash` 3.2 writes a here-document or here-string to a temp file in the first writable of `/var/tmp`, `/tmp`, then the working directory. It never reads `TMPDIR`. The runner's sandbox (`SETTINGS` in `tests/scenarios/run.sh`) allows writes only to the user temp dir and denies `$ROOT` and `$MAIN`, so a run whose working directory is inside `$ROOT` fails with "cannot create temp file for here document: Operation not permitted". `read-board.sh` prints errors, `claim-ticket.sh` writes nothing, and the run says nothing about the skill text.

- Trigger: the agent `cd`s into the checkout. Script calls after such a `cd`: 27 of 27 failed. From anywhere else: 0 of 154. Scenarios 09 and 10 (the agent `cd`s into `skills/`) carry 11 of the 12 affected runs in 93 kept transcripts; 11 of the 25 kept run directories of 09 and 10 show it.
- Not the cause: the sandbox temp dir in general, the `TMPDIR` the runner sets (exported to `setup()` only, never to the agent; agents that exported another `TMPDIR` and retried failed the same), the checkout's location, the CLI version.
- Reproduced on throwaway files under `sandbox-exec`: working directory denied, `/var/tmp` and `/tmp` denied, `TMPDIR` writable or unset, two here-documents and a here-string all fail; `python3` `tempfile` honors `TMPDIR` and is fine. Working directory allowed, or `/private/var/tmp` allowed: passes.
- Scenario 08: one hit in about 50 kept runs, and that run had already written "going with its recommendation" before `start-card.sh` failed. The 08 figures on [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) are not explained by this fault.
- Found by the counsel on [b39431b9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b39431b9-f06b-4bf7-9d43-3738f2094e9c), which needs this landed before its measurement is due.

## Proposal

Three decisions, settled by the counsel record:

1. `tests/scenarios/run.sh`: the sandbox `allowWrite` gains `/private/var/tmp` beside the user temp dir. It is bash's first choice, so the scripts under test run as they do outside a sandbox and no agent behavior changes. The comment above `SETTINGS` says why (bash 3.2, here-documents, not `TMPDIR`).
2. `tests/scenarios/lib.sh` and `run.sh`: a third transcript check. A Bash tool result holding `cannot create temp file for here document` makes the run void: its line reads `not ok ... # void: sandbox fault, rerun`, the dir is kept, and the closing total counts void runs apart from failed ones. `transcript_selftest` gains a case each way (a result with the message, a result without). This makes "a run showing the error is not counted" on b39431b9 mechanical instead of a transcript read.
3. `tests/scenarios/README.md`: the sandbox bullet names `/private/var/tmp` and the void verdict; the "both checks" wording in the `--self-test` bullet becomes three (the `run.sh` header comment for `--self-test` likewise).

The shipped-scripts side (a user whose own sandbox is on and whose agent `cd`s into the read-only plugin folder) is the separate Issue [Shipped scripts use here-documents that fail when an agent works inside a read-only plugin folder](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9e39ffa3-c536-4d45-8183-0dae500ff484), in the Issues lane. Not a blocker here.

## Files

- `tests/scenarios/run.sh`: `allowWrite` gains `/private/var/tmp`; comment above `SETTINGS`; the void verdict in the per-run result chain and the closing total; header comment on `--self-test`.
- `tests/scenarios/lib.sh`: the third transcript check, and the new `transcript_selftest` cases.
- `tests/scenarios/README.md`: the sandbox bullet and the `--self-test` bullet.
- No file under `skills/` or `docs/`, so no `CHANGELOG.md` entry.

## Not

- Pointing the agent's `TMPDIR` anywhere: bash 3.2 does not read it for here-documents.
- Dropping `$ROOT` from `denyWrite`, or allowing all of `/tmp`: the first removes the guard on the repo and its boards, the second opens other sessions' scratch dirs.
- Telling the agent in the prompt to call scripts by absolute path or not to `cd`: it changes the behavior under test.
- Rewriting the skills' scripts without here-documents on this card: that is the separate Issue above.
- Recounting the kept runs as evidence: the 12 affected runs stay uncounted, and the 8-run figures on 6cb61133 and b39431b9 are run fresh after this lands.

## Verification

- Probe, before and after: one `claude -p` on haiku with the runner's own `--settings` value and working directory, told to run exactly `cd <ROOT>/skills && lanework/scripts/read-board.sh <fixture board>` (a `--no-agent --keep` fixture). Before: the error. After: the board prints. A cent or two each; the raw output of both goes in the closing record.
- `tests/scenarios/run.sh --self-test`: the new cases pass, the nine old ones still do.
- `10-plan-hitl` 3 times: no run void. Pass or fail of the scenario itself is not this card's.
- `bash -n` on `run.sh` and `lib.sh`; the sections `tests/scope.sh main` names.

## Done when

The probe prints the board after the change and failed before it; `--self-test` passes with the new cases; three runs of `10-plan-hitl` show no void line; the README names `/private/var/tmp` and the void verdict.

## Split and order

One worker, one change, tier sonnet, review standard. Depends on nothing; main holds the files as described. Lands before the measurements of 6cb61133 and b39431b9; it shares no file with either except that both read `run.sh` output.

## Risks

- Back to Shaping if: the probe still fails with `/private/var/tmp` allowed (the CLI's sandbox denies it over `allowWrite`); a void run appears after the fix; the fix needs `$ROOT` writable or a change to a scenario's prompt.
- The void check keys on one message string; a different bash or OS wording would not match. Acceptable: the runner targets macOS `/bin/bash` 3.2.

## Open calls

None.

## Recommendation

Build.
