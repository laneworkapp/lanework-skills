---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:30:41Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:30:41Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the runner's to fix. `/bin/bash` 3.2 ignores `TMPDIR` for here-documents and falls back to the working directory; a run fails whenever the agent has `cd`'d into the checkout, which the sandbox denies. Allow `/private/var/tmp` in the runner's sandbox, and have the runner mark a run that shows the error as void.**

- **Finding**: 93 kept transcripts read (user temp dir, 2026-12-05 and 12-06). 12 show the error.
  - **Cause**: macOS `/bin/bash` 3.2.57 writes a here-document or here-string to a temp file in the first writable of `/var/tmp`, `/tmp`, then `.`, and never reads `TMPDIR`. The sandbox denies the first two (`TMPDIR` in a run is `/tmp/claude-501`, writable, and unused), so the file lands in the working directory. There, a `sh-thd-<n>` file is created and unlinked on every here-document.
  - **Trigger**: the working directory is inside `$ROOT`, which `run.sh` puts in `denyWrite`. Script calls after a `cd` into the checkout: 27 of 27 failed. Script calls from anywhere else: 0 of 154 failed. An agent that calls scripts by absolute path never hits it, which is why it looks random and why 09 and 10 (the agent `cd`s into `skills/`) carry 11 of the 12.
  - **Not the cause**: the `TMPDIR` the runner sets (`$W/.tmp` is exported to `setup()` only, never to the agent), the checkout's location (hits under the repo and under scratch checkouts alike), the CLI version (2.1.337 throughout). Agents that exported another `TMPDIR` and retried failed the same way.
  - **Reproduced** on throwaway files with `sandbox-exec`: a two-here-document `#!/bin/bash` script, `/tmp`, `/private/var/tmp` and `the per-user temp folder` denied, one allowed dir, one denied dir. Working directory denied → both here-documents fail with the same message, `TMPDIR` set to a writable dir or unset; a here-string fails too; `python3` `tempfile` honors `TMPDIR` and is fine. Working directory allowed → passes, temp file seen in `.`. `/private/var/tmp` allowed → passes from the denied dir.
  - **Scenario 08**: 1 hit in about 50 kept runs (`lanework-scenario.4pA3zy`), and that run had already written "going with its recommendation" before `start-card.sh` failed. The 08 figures on [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) are not explained by this fault.
- **Approach**:
  1. `tests/scenarios/run.sh`: the sandbox `allowWrite` gains `/private/var/tmp` beside the user temp dir. It is bash's first choice, so the scripts under test run as they do outside a sandbox and no agent behavior changes. The comment above `SETTINGS` says why (bash 3.2, here-documents, not `TMPDIR`).
  2. `tests/scenarios/lib.sh` and `run.sh`: a third transcript check. A Bash tool result holding `cannot create temp file for here document` makes the run void: its line reads `not ok ... # void: sandbox fault, rerun`, the dir is kept, and the closing total counts void runs apart from failed ones. `--self-test` gains a case each way. This is what makes "a run showing the error is not counted" on [b39431b9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b39431b9-f06b-4bf7-9d43-3738f2094e9c) mechanical instead of a transcript read.
  3. `tests/scenarios/README.md`: the sandbox bullet names `/private/var/tmp` and the void verdict.
- **Not**: pointing the agent's `TMPDIR` anywhere. Bash 3.2 does not read it for here-documents; the kept runs and the repro both show it.
- **Not**: dropping `$ROOT` from `denyWrite`, or allowing all of `/tmp`. The first removes the guard on the repo and its boards; the second opens other sessions' scratch dirs.
- **Not**: telling the agent in the prompt to call scripts by absolute path or not to `cd`. It changes the behavior under test.
- **Not**: rewriting the skills' scripts without here-documents on this card. They work outside a sandbox, and `lib.sh` alone holds several. The exposure is real for a user whose own sandbox is on and whose agent `cd`s into the plugin folder (read-only there): the same error, on shipped scripts. That is a `lanework` Issue of its own, to be filed, not a blocker here.
- **Not**: recounting the kept runs as evidence. The 12 void runs stay uncounted; the 8-run figures on both cards are run fresh after this lands.
- **Split and order**: one worker, one change. No file under `skills/` or `docs/` is touched, so no `CHANGELOG.md` entry. Lands before the measurements of [6cb61133](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53) and [b39431b9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b39431b9-f06b-4bf7-9d43-3738f2094e9c); it shares no file with either except that both read `run.sh` output.
- **Tier**: sonnet
- **Review**: standard
- **Verify**:
  - A probe, before and after: one `claude -p` on haiku with the runner's own `--settings` value and working directory, told to run exactly `cd <ROOT>/skills && lanework/scripts/read-board.sh <fixture board>` (a `--no-agent --keep` fixture). Before: the error. After: the board prints. A cent or two each; the raw output goes in the closing record.
  - `tests/scenarios/run.sh --self-test`: the two new cases pass, the nine old ones still do.
  - `10-plan-hitl` 3 times: no run void. Pass or fail of the scenario itself is not this card's.
  - `bash -n` on both scripts; the sections `tests/scope.sh main` names.
- **Open calls**: none
- **Back if**: the probe still fails with `/private/var/tmp` allowed (the CLI's sandbox denies it over `allowWrite`); a void run appears after the fix; the fix needs `$ROOT` writable or a change to a scenario's prompt.
