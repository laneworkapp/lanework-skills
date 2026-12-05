---
schema: 1
kind: card
title: "The merge-case validator probe prints one message for every way it fails"
order: 195584
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T00:55:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T18:17:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes the validator probe in `tests/merge-case.sh` say which way it failed, so its message points at the right fix.

## What is wrong

The probe (run once, in `merge` mode) checks that the board's validator copy rejects a numeric ask `for`: it wants a non-zero exit and `ask-for-invalid` in the output. Every other outcome prints one line:

`probe: the board validator accepted a numeric ask for (exit <N>, no ask-for-invalid): its copy has no ask rules`

Only the exit code varies. The rest is wrong in two cases:

- The validator crashes (exit 1, a traceback): nothing was accepted, and the copy may well have the ask rules.
- The validator prints `ask-for-invalid` and exits 0: the line still says `no ask-for-invalid`.

It is right only for exit 0 with no rule line.

Repro: copy the repo to a `mktemp -d` folder. In the copy, rename `Boards/Skills Pipeline.lanework/.schema/bin/lanework-validate.py` to `real.py` and put a stub under the old name that runs `real.py` with the same arguments, except when an argument contains `/probe/`, where it raises, exits 0 silently, or prints `ask-for-invalid` and exits 0. The delegation is needed because the base board is validated before the probe. Then run the copy's `tests/merge-case.sh <scratch dir> merge`: all three stubs end on the line above.

## Proposal

One failure line per outcome, each with the exit code. The output is still printed first, as now.

| exit | `ask-for-invalid` printed | line |
|---|---|---|
| non-zero | yes | passes, as now |
| 0 | no | today's line, unchanged: the copy has no ask rules |
| non-zero | no | `probe: the board validator failed without ask-for-invalid (exit <N>): it crashed or failed on something else; read its output above` |
| 0 | yes | `probe: the board validator printed ask-for-invalid but exited 0: a numeric ask for fails nothing` |

The pass condition does not change.

## Files

- `tests/merge-case.sh`: the probe's failure branch. Nothing under `skills/` or `docs/` changes.

## Verification

- No new smoke case: this is a diagnostic inside a test, and smoke has no way to run it failing without the stub copy above.
- By hand, in the copy with the three stubs: before the change all three print the same sentence; after, each prints its own line from the table. Quote the three runs in the closing comment.
- With the real validator, `tests/smoke.sh --only merge` (`sec_merge`) passes, then the whole smoke.

## Done when

- A crashing stub, a silent exit-0 stub and a prints-but-exits-0 stub each end on a different line, matching the table.
- `tests/smoke.sh` passes.

## Risks

- The three lines are only exercised by hand, so a later edit can break one unnoticed.
- [The kindless-label merge failure](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f127e6ee-fb97-41fb-95b5-48ec80c0c9e7) and [the lost-ask merge line](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba859874-a6ce-41fc-bd13-1f6b6a2dbe3d) edit `tests/merge-case.sh` too, in other places: land one at a time and rebase the next.

## Recommendation

Build: a few lines in one test file, sonnet tier, and it stands alone from the two other merge cards.

## Source

A note from the review of [The committed board validator has no ask rules, so the merge test cannot fail on ask shape](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/85fb8c1c-9897-4843-84fa-bf0c9c2e13a1).
