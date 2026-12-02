---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:44:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:44:00Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 1 rejected: two blocking findings, both in how the old form is handled. The key reader and writer held.

- **Held**: all 49 shared cases give the expected reason codes through `ask-key.py`, `lint-ask.sh` and the app's own validator, 0 mismatches. The copied reader is byte-identical to the app's. 500 `post-ask.sh` runs with hostile labels, texts and handles: every accepted write passes both validators and reads back equal to its input, and every refusal leaves the card untouched. The three readers agree on 26 comment shapes across five guide versions. Four planted faults were all caught by the smoke cases.
- **Blocking 1**: below guide v130 the build is not equal to v0.12.0. `lint-ask.sh` lost the old-form checks, so a bad option label, a missing Recap line, `*` bullets, CRLF and a handle off line 1 now pass where v0.12.0 refused. Five reproductions in the verdict.
- **Blocking 2**: on a v130 board, `post-ask.sh` called the v0.12.0 way (options written in the body, no `--option`) warns and lands a question with no buttons. It must refuse.
- **Not blocking, to fix**: `lint-ask.sh` skips the key check when the opening `---` has a trailing space or the file has a byte-order mark; `--board` calls a key-less comment with unusual frontmatter malformed; `ask-key.py` cites this repo's test folder from inside `skills/`.
- **Smoke**: `62 passed (lease)`, `35 passed (plan, start_card)`, `40 passed (merge, migrate, signature)`, `34 passed (arm_pass)`, `6 passed (post_comment)`.
- **Not checked**: the Swift validator and the app drawing the buttons, and the full smoke.

Next: the builder fixes both blocking findings and the three notes, then a second review.
