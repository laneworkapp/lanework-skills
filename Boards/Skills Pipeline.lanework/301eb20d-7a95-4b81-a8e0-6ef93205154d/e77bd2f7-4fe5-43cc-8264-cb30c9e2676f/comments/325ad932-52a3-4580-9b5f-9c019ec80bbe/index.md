---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:56:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:56:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: fix the call inside `sec_board_writes`, but not as `bomlib has_bom`: `bomlib` is undefined there too.**

- **Approach**: `bomlib` is defined inside `sec_founding` (`tests/smoke.sh` line 491) and each section runs in a subshell of its own, so in `sec_board_writes` it would exit 127 the same way. Call lib.sh's `has_bom` in a subshell that sources `lanework/scripts/lib.sh`, the form `sec_cite_as`, `sec_plan` and `sec_braces` already use. The edit stays inside one section, so `tests/scope.sh` keeps the run to that section.
- **The check must be able to fail**: assert the mark is there before the heal (the card was just marked) and gone after it. A helper that cannot run then fails the first assertion instead of reading as "no mark".
- **Not**: hoisting `bomlib` to the top-level helpers. Right in itself, but a line outside every section makes the scope `full` for a two-line fix.
- **Not**: a static check for undefined helpers in `sec_static`. Counsel's sweep of the file found this one instance (line 6258): every other bare lib.sh call sits in a sourcing subshell, and no helper defined inside one section is called from another. A bash parser for one instance costs more than the class.
- **Split and order**: one worker, on one landing branch with [Smoke fails commit_board when started under nohup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428): same file, one run for both.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: with the heal line removed in a scratch copy, the case fails; as written it passes in both locales, and the run's stderr holds no `command not found`.
- **Open calls**: none
- **Back if**: `tests/scope.sh main` names `full` for the branch; the run's stderr shows another `command not found`; the mark is not found before the heal.
