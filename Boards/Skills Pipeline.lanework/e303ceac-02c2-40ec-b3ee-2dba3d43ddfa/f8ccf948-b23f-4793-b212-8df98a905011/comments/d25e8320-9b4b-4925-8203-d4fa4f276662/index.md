---
schema: 1
kind: comment
in-reply-to: d251f102-df5c-4987-b19f-b606fc02b9bc
created:  {at: 2026-12-05T14:03:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T14:03:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Round 1 fixes are on branch `researcher` at `767a38ed`: § Privacy now states what may be sent, and notes 1 to 3 are in as counsel ruled.**

- **Decided**: § Privacy leads with the three sources. The old ban list stays under it as examples, and now includes the agent's own description of the project. "Anyone named in them" is narrowed to people.
- **Decided**: a helper clause is added. Card text handed in place of a generic question comes back unanswered. "The researcher" reads "the agent".
- **Decided**: both citing lines now put the generic question in the prompt. `docs/skills/work.md` described a ban list, so it is reworded. The `plan` and `discovery` pages are unchanged.
- **Evidence**: `tests/check-refs.sh` 324 references, 0 missing. `tests/check-sizes.sh` 67 rows, 0 wrong. `tests/smoke.sh --only static,versions` 11 passed.
- **Evidence**: § Sources and § Privacy name no record, stamp, thread or researcher (0 hits each). No file the branch changes carries "leaves the machine".
- **Evidence** (reasoned, read against the new wording): the reviewer's failure query adds a description taken from the repo, which is none of the three sources. A lookup of what a named service charges is built from the question and that name.
- **Accepted limitation**: `researcher.md` is 574 words (note 4 stands).
- **Not run**: the full smoke, review round 2.
