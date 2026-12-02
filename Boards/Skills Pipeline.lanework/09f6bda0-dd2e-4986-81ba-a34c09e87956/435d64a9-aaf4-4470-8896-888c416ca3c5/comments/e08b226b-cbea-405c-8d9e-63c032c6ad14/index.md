---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:14:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:14:51Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 2 rejected: one blocking finding, in `file-question.sh` below guide v130. Both round 1 findings are fixed and held.

- **Held**: the old-form lint is v0.12.0's, 0 differences in a line-by-line diff; 630 lint runs over 126 files on five boards differ from v0.12.0 only on a byte-order-mark body, as intended. All 49 shared cases pass through `lint-ask.sh` and `ask-key.py`. 300 hostile `post-ask.sh` runs at v130: every accepted write reads back equal, every refusal leaves the board unchanged. Three planted faults were all caught by the smoke cases.
- **Blocking**: below v130, `file-question.sh` refuses a card whose `## Options` section would not make a valid key (one option, a label with no colon, a digit-first label, a duplicate), where v0.12.0 filed it. 36 of 66 runs differ. The key check must run only at v130 and above.
- **Not blocking, to fix**: below v130 `post-ask.sh` now posts 11 bodies v0.12.0 refused, by putting the handle in front, accepts CRLF, and doubles a handle that sits mid-line; three doc lines do not match the scripts (`SKILL.md`, `writing.md`, `sweep.md`).
- **Not blocking, left**: at v130 a few unusual spellings of an options block still post (the app draws only from the key, so the worst case is options listed twice), and two prose openings such as `@Observable models:` are refused with a usable message.
- **Smoke**: `smoke: 153 passed (sections: static, discovery, lint_ask, lint_waiting, post_comment, arm_pass, label_kinds, headers, usage_guard)`.
- **Not checked**: the full smoke; the board_writes, braces and cite_as sections (stopped after 63 minutes at ok 10, no failure, not a pass); the app itself.

Next: the builder fixes the blocking finding and the `post-ask.sh` differences, then a third review of those parts only.
