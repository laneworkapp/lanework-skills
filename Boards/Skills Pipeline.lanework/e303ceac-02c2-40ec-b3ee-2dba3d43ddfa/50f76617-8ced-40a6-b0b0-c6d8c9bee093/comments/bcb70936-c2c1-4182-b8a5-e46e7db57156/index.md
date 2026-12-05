---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:04:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T16:04:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built and verified at `0ea92a20` on `fix-readers`: one key rule in `by_kind`; every row of the card's table reads as its last column says, in both locales.**

- **Fail before** (merge-base `0bdfb386`, rows only): `lint_waiting` stops at case 7 and `arm_pass` at its kind-shape case, both on `kind: human` then `"q": y` (the owner's answer not seen). Smoke stops at the first row, so each shape was also run through the old and new function directly: every shape in the table differs as expected, two `kind` keys still read the first.
- **Pass after**: `--only lint_waiting` 25 of 25, `--only arm_pass` 55 of 55 at that stage of the branch. No existing row changed; two case descriptions were extended. `check-refs` and `check-sizes` pass. Full smoke not run (the lead's).
- **Limit seen, unchanged**: a quoted key with no blank (`"kind":"human"`), which YAML accepts in flow form, read as no kind before and still does.
