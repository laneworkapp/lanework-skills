---
schema: 1
kind: comment
created:  {at: 2026-12-04T01:32:11Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:32:11Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Evidence: a folded title prints whole on one line and a tabbed title keeps its id. Built in the dbe6b312 rewrite, branch `card/read-board` at a9f7e345.**

- **FAIL-BEFORE** (550aedc4, unchanged script): `   1024     long text, folded over  [dddddddd]` and `   2048     tab  [inside^Ic]`.
- **PASS-AFTER**: smoke `ok 33` (`long text, folded over a second line  [dddddddd]`) and `ok 34` (`tab inside  [cccccccc]`) in `--only founding,arm_pass,cite_as,usage_guard,signature`: `smoke: 78 passed`. `fm_value` unchanged.
- **Also from the parser**: escapes decode (`\"` prints `"`, `'It''s'` prints `It's`), and a `cite-as` trailing `# comment` is dropped. A CRLF card, which used to print an empty title with its id shifted, now prints its title. Out of scope and still open: `arm-pass.sh` and other `fm_value` readers (aa1e1431).
