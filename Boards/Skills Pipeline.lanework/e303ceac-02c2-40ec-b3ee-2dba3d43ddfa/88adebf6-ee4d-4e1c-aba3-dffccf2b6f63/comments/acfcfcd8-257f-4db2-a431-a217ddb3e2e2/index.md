---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:01:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:01:30Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: a board with no guide stamp now reads as current for the ask key and the ask handle, merged to main as `f98cc622`.**

- **What changed**: `key_only_asks` and `ask_handle` in `skills/lanework/scripts/lib.sh` read a missing stamp as current, so `post-ask.sh` and `file-question.sh` write the `ask` key on a freshly founded board; `work/references/writing.md` § The ask says so. Smoke fixtures that used an unstamped board as the old-form board now stamp it below the gate, and three key-less fixture asks carry the key.
- **Fail-before**: at the old base the changed gate case stops with `key_only_asks: at 130 true, below it false, with no guide (read as current) true`, and `post-ask.sh --for anyone` on a founded board wrote the old body form with no `ask`. After: `lint_ask` 17 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63/6c32994b-fb77-4bbb-aa7b-00a6388130df), APPROVE, round 1, adversarial; [fixture re-check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/88adebf6-ee4d-4e1c-aba3-dffccf2b6f63/f2878999-0227-4da1-b743-f8d5cc35278b), APPROVE).
- **Gate**: full smoke on `c8f68e71`, six groups in parallel: five exit 0; the group holding `merge` stopped once in the no-driver control of `tests/merge-case.sh` (a plain git merge left no conflict marker), a path this change does not touch. That group rerun alone on the same head: exit 0, 150 passed. In all 541 passed, 0 `not ok`; `check-sizes` 61 rows, 0 wrong. Main then moved by board commits only; the rebased head `f98cc622` has an empty non-board diff against `c8f68e71`.
- **Left open**: the review notes are filed as cards (a guide with no readable number reading as current, dead `none` guards in two smoke loops), and the one-off stop in the merge control is filed in Issues.
