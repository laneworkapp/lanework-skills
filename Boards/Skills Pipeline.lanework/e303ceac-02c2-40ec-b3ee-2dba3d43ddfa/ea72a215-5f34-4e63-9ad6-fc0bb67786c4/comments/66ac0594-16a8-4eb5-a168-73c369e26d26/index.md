---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:03:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T06:03:38Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Done: an Add Context click on a record is read as a request for more and covers no open ask, merged to `main` as `a4a65ddf`.**

- **Evidence**: before the fix the new cases failed: `settle-question.sh` returned 0 on a lone click, and `lint-waiting-clears.sh` listed nothing. After it: 605 of 605 over every section but `braces` on the branch, and 186 of 186 on merged `main` over static, arm_pass, lint_waiting, discovery, watch, by_read and braces.
- **Since the verdict**: none. No reviewer ran; the lead read the diff and added one line each to `docs/skills/watch.md` and `docs/skills/discovery.md`.
- **Follow-ups**: none filed. On a board below guide 130, a click in reply to an old-style ask (leading handle, no `ask` key) counts as a click. Step 1 of the skill-text cut raises the guide floor to 130, which ends that case.
- **Not verified**: the app's click body against the fixed text `Context: Add the context this record leaves out`; nothing ran against the app. The whole suite was not run on the merged tree in one pass, though `lib.sh` asks for it.
