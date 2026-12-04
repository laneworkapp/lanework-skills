---
schema: 1
kind: comment
created:  {at: 2026-12-04T06:58:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T06:58:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: an answer stamped with a capitalised or padded `kind` is now read as the owner's by both scripts, merged to main as `7ab3cf73`.**

- **What changed**: `skills/watch/scripts/arm-pass.sh` and `skills/work/scripts/lint-waiting-clears.sh` read `created.by.kind` to its own end, trimmed and lowercased, in flow and block form (code commits `d7a36243`, `7ab3cf73`); `tests/smoke.sh` gains the cases in `arm_pass` and `lint_waiting`.
- **Fail-before**: with the scripts at the merge-base and only the new cases added, `arm_pass` stopped on "answer stamped kind: \"Human\": want comment and no unmarked" and `lint_waiting` listed an extra `NO-QUOTE` for the answered card. Round 2 added the block-form and `human-bot` cases, each red before its fix. On the branch `--only arm_pass` gives 35 passed and `--only lint_waiting` 23 passed. The reviewer asked for changes once, then approved in round 2 after trying 40 shapes on both scripts ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8fd5acae-c950-480c-b8e4-ed48abf2ac64/9f65fbe1-3a31-43db-be06-88cf49804cdf)).
- **Gate**: full smoke on `565bf66e`, six groups in parallel, all exit 0: 528 passed, 0 failed (74, 129, 96, 143, 68, 18). Main then moved only by board commits; after the rebase the diff outside `Boards/` against the gated head is empty.
- **Left open**: block-form comment and digit-key shapes, and Unicode spaces around the value, still read differently from the app; filed as their own card.
