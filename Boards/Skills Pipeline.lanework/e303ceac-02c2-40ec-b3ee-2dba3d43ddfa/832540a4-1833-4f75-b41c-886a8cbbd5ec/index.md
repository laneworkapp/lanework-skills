---
schema: 1
kind: card
title: "The merge case no-driver control stopped once in a parallel smoke run and passed alone"
order: 171008
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T10:02:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:18:02Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The no-driver control in `tests/merge-case.sh` says why it stopped, and a merge that fails for any reason other than a content conflict stops at the merge, not at the control.

## What is wrong

No shared state explains the stop, and a cause was not found by reading. What the read found:

- **No shared directory or global setting.** A smoke run's scratch dir is a fresh `mktemp` dir by default, and the case works in `$T/merge-<mode>` (the mode is in the name, and `rm -rf` takes only that, so even a shared scratch dir collides only if two groups both run the merge section). Clones are made with `git clone` of local paths; the driver is configured per clone with `git config` (`merge.lanework.driver`, local), never `--global`, so no other group's `install` can reach this clone. The only git config outside the clone is the machine's global one, which holds no `merge`, `rerere` or driver key here. The case reads no clock (stamps are fixed strings) and has no `sleep` or timing wait.
- **The weak step is the assertion before the control.** After `git merge` the case only tests that the command failed: `if G "$M" merge -q --no-edit FETCH_HEAD >/dev/null 2>&1; then fail ...`. Any non-zero exit passes it, including a merge that never started (an `index.lock`, a refused checkout) or that stopped without writing markers. The control then greps for `<<<<<<<` and reports "no conflict marker without the driver", which reads as a missing marker when the merge may not have run. The rebase branch of the same line has the same shape, and the output of both is thrown away.
- So the likeliest explanation is a git failure under load that the case cannot see; this is not shown. What would show it: the merge's own output and exit status, `git status` and the unmerged paths at the stop. None of that was kept from the one stop.

Repro for the visibility fault, on a throwaway copy: put a stub `git` first on `PATH` that exits 1 with a message when its arguments contain `merge` and delegates otherwise, and run `tests/merge-case.sh <scratch dir> nodriver`. Today it stops at the control: `merge-case (nodriver): control: no conflict marker without the driver`, with no hint that the merge never ran.

## Proposal

- Run the merge (and the rebase) with `LC_ALL=C`, capture stdout and stderr and the exit status. Treat it as stopped on a conflict only when it exits non-zero **and** its output carries `CONFLICT`; any other failure stops the case at once with the output printed (`merge did not stop on a conflict: <output>`).
- The nodriver control keeps its check, and on a miss prints the captured merge output, `git status --porcelain` and `git diff --name-only --diff-filter=U` before failing, so the next stop explains itself.
- The control still asserts on the board as a whole (`grep -rIl` over the board); naming one conflicted file is not needed, since the T1 title edit on both sides always conflicts and any marker satisfies it.

## Files

- `tests/merge-case.sh`: the merge and rebase step in the "the merge, in a clone with the driver installed" section (output captured, `CONFLICT` asserted, a helper for the failure dump) and the `nodriver` control right after it. No other file.

## Verification

`tests/merge-case.sh` run directly (never the full smoke) in `merge`, `rebase` and `nodriver` modes on a scratch dir:

- Fail-before, pass-after: with the stub `git` above, the old case stops at the control with no merge output; the new one stops at the merge and prints the stub's message.
- Unchanged behaviour: all three modes pass with the real `git`; `tests/smoke.sh --only merge` is not required for this card.
- Load: the `nodriver` mode twenty times in a row while another job keeps the machine busy (for example, the `merge` and `rebase` modes looping beside it), all green. This does not prove the cause; it is the evidence the card can collect.

## Done when

- A merge that fails without a conflict stops the case at the merge and prints its output.
- A control miss prints the merge output, the status and the unmerged paths.
- The three modes pass, and the twenty loaded `nodriver` runs are green. If one stops, its output is posted on this card as a record and names the cause or the next probe.

## Risks

- A cause that cannot be found: the card then ends with the better failure output only, which is the honest result.
- `CONFLICT` is git's English text; `LC_ALL=C` on the call pins it. A future git that renames the word fails every mode at once, loudly.

## Recommendation

Build, narrow: no race or shared state was found to fix, so the work is the failure output and the stricter "stopped on a conflict" check, which turns the next stop into a named cause. Re-open only if a loaded run stops with the new output.

## Source

Seen in the full smoke run that gated [A question on a board the app has not opened gets no buttons](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63) and [Writers ignore the guide's version gates for the ask key and for waiting lists](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397).
