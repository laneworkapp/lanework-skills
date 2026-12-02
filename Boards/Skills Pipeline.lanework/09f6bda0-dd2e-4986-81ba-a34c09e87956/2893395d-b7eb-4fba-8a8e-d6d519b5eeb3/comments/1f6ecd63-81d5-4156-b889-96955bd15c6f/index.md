---
schema: 1
kind: comment
created:  {at: 2026-12-02T10:44:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T10:44:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 1 approved, with one weak spot in the smoke case.

- **Measured**: two throwaway boards with the same 48 cases, one with 44 marked files. With no marks, `main` and the branch print the same 28 lines. With marks, the branch prints what the unmarked board prints, 0 differences; `main` loses lines. The arm pass and `lint-waiting-clears.sh` now agree on a marked ask with no `waiting`.
- **Smoke**: `smoke: 46 passed (sections: static, arm_pass, headers, usage_guard)`.
- **Mutants**: dropping the fix in the comment parser is caught. Dropping it in the `waiting` check is caught only under the C locale, because in a UTF-8 shell awk ignores the mark when it compares the first line.
- **Not blocking**: the arm pass now needs `perl`, as `lanework/scripts/lib.sh` already does; without it comment rows come out empty with exit 0.

Next: the fixer pins the `waiting` check under the C locale, then the full smoke run on merged `main`.
