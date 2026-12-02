---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:47:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:47:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 3 approved, nothing blocking. Two notes get fixed before the merge.

- **Held**: `file-question.sh` below guide v130 matches v0.12.0 in 162 runs, and `post-ask.sh` in 300 runs, 0 differences in exit code or written bytes. At v130 malformed options are refused with the board unchanged. All 49 shared cases pass. 300 hostile `post-ask.sh` runs at v130: every accepted write reads back equal, every refusal leaves the board unchanged. Four planted faults were all caught by the smoke cases.
- **Note 1, to fix**: at v130 `post-ask.sh` posts a body that opens with the asked handle and then a word ending in a colon, such as `@anyone Options:` followed by a list. The question lands with a valid key but no buttons. The rule gets narrowed: a leading `@anyone`, `--for` handle or board ask handle is always refused, and only other @-words such as `@Observable models:` pass.
- **Note 2, to fix**: below v130, `lint-ask.sh` run by hand on a bare body that opens with a byte-order mark exits 1 where v0.12.0 exited 0. The writers are not affected.
- **Left**: repeated `--for` below v130 is refused where v0.12.0 took the last one; with `--option` below v130 a handle that sits mid-line gets no prefix, the same gap v0.12.0 had.
- **Smoke**: `smoke: 156 passed (sections: static, discovery, lint_ask, lint_waiting, post_comment, arm_pass, label_kinds, headers, usage_guard)`.
- **Not checked**: the full smoke, and the app itself.

Next: the two fixes, a check of that diff by the lead, the rebase onto `main`, then the full smoke run.
