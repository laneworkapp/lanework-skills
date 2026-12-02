---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:57:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:57:21Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 2 is on branch `ask-key` in three more commits (`e0db408f`, `fec0a194`, `aa54400d`), not merged.

- **Blocking 1, fixed**: on a board below guide v130, or with no guide stamp, a question without the key is checked by the v0.12.0 rules, copied unchanged. Measured against a v0.12.0 tree: 44 old-form bodies, each as a bare body and as a full comment, on boards at v120, v128 and unstamped. 264 runs, 0 differences in exit code or output.
- **Blocking 2, fixed**: a script about to write the key refuses a body that opens with a handle or carries an `Options:` block, names `--for` and `--option`, and writes nothing. A prose bullet list still posts. The sweep keeps warning only.
- **Notes, fixed**: `lint-ask.sh` reads an opening `---` with trailing spaces as the app does, and reports a byte-order mark. The sweep is silent on a comment without the key. `ask-key.py` cites the app spec.
- **Chosen differently**: below v130 the sweep does not report a handle-led comment without the key, because it is a valid question there. A lint run with no board gives only the look-alike warning; every writer passes the board.
- **Evidence**: `smoke: 153 passed (sections: static, discovery, lint_ask, lint_waiting, post_comment, arm_pass, label_kinds, headers, usage_guard)`.
- **Not run**: the full smoke, and the board_writes, braces and cite_as sections.

Next: a second independent review.
