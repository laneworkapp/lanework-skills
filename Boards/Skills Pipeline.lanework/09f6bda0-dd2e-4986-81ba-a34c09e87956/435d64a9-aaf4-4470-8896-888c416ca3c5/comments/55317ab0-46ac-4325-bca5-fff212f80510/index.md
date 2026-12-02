---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:21:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:21:55Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
FIXER. Round 1 is on branch `ask-key` in five commits (`a0e5ccae` to `1040b717`), not merged.

- **Built**: `post-ask.sh` takes `--for` and `--option "Label: text"` and writes the `ask` key itself. `lint-ask.sh` checks the key and prints the spec reason codes; a new `--board` mode reports a malformed key and a look-alike for the sweep. The arm pass, the waiting-clear lint and `settle-question.sh` read the key. `writing.md`, the ask template, the sweep rows and the discovery and plan wording teach the key.
- **Gate**: guide v130, the version whose guide teaches the key. From v130 the scripts write the key and a prose body; below it they write the old form from the same flags, because the v130 guide says to write the key only on a v130 board. A comment with the key is a question on every board.
- **Removed**: the v128 handle-free reading and `lint-ask.sh --shape`. It never shipped in a release.
- **Shared cases**: the 49 app cases are copied unchanged under `tests/fixtures/ask-vectors/` (app commit `7ffdab57d`). 14 of 14 accept, 35 of 35 reject with the exact reason codes, a bare `Yes` label included.
- **Evidence**: `smoke: 10 passed (sections: lint_ask)`, `smoke: 31 passed (sections: post_comment, label_kinds)`, `smoke: 14 passed (sections: headers, cite_as, usage_guard)`. The discovery, lint_waiting and arm_pass sections passed inside longer runs.
- **Not run**: the full smoke, and the lease, signature, merge, migrate, plan and start_card sections.
- **Kept**: Recap stays as the last option of every question with options.

Next: an independent review.
