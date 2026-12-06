---
schema: 1
kind: comment
created:  {at: 2026-12-05T20:52:43Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T20:52:43Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built and green on the touched sections: 154 passed over 8 sections; the shape table, 46 rows, now agrees in both scripts and both locales.**

- **Branch**: `fix-session-name`, `68020f6d`, rebased on main. Two commits: cases (red), then reader, scripts and docs.
- **Reader**: `lib.sh` `BY_READ_AWK` (`by_read`, `by_app`) walks `created` then `by`, flow and block. The key rule is now `KEY_TOK` + `KEY_END`, spliced into `by_kind` and the reader. Both scripts take kind from `by_kind` of the block with by's session and name cut.
- **Smoke**: `--only static,lint_leases,lint_waiting,lint_symlinks,watch,arm_pass,by_read,start_card`: `smoke: 154 passed`. by_read 4, arm_pass 61, lint_waiting 25, lint_leases 14. Raw: [smoke-after-sections.txt](attachments/d4ad2f0f-5d86-4751-8aac-75e2e5f81aac/blob.txt), per row [rows-after.txt](attachments/50cce7cb-4fb0-4f1f-ac1f-8dc7831993e8/blob.txt).
- **Writer shapes**: on a throwaway copy of a pipeline board with 1928 comments, both scripts give byte-identical output at base and head. Instrumented copies give 126 arm-pass row lines and 2080 lint stage-1 records, 0 different. Raw: [writer-shapes.txt](attachments/b68286ca-90df-448d-bd1f-8f41890faea1/blob.txt).
- **Old pattern back**, by hand on copies: the arm-pass `kind: agent` pattern turns rows 38 and 40 red. The lint session pattern turns 8 rows a locale red. Raw: [old-pattern-back.txt](attachments/9860988e-dc6e-49a7-a295-89596fd93199/blob.txt).
- **New section**: `by_read`, registered in SECTIONS. Its scope-map rows: arm-pass.sh, lint-leases.sh, found-board.sh, lease.sh, board-kinds.md and both pipeline templates. `tests/scope.sh --check` exits 0. `tests/scope.sh main` says `full` (lib.sh): the full run is not done here.
- **Reads changed beyond the body's table**, from ruling A and the body's own lines: flow `kind:agent` (no blank) no longer counts. `kind: Agent` now counts. `session: ~`, `session: null` no longer count. A name holding `kind:` no longer hides the agent. A doubled `created` key is now read last in the lint, as in arm-pass.
- **Timing**: arm-pass on 1928 comments runs in 5.7-6.2 s at both base and head.
