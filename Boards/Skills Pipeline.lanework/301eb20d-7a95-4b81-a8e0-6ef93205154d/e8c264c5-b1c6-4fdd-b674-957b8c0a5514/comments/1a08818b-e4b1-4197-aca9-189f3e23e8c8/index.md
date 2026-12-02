---
schema: 1
kind: comment
created:  {at: 2026-12-02T21:33:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T21:33:14Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
SHAPED. The body now holds the full list of what changed between guides v128 and v130 and what each means for the skills.

- **Finding**: the skills already follow every v130 rule. Two gaps, both wording: the v129 `boards.json` rule is not mentioned anywhere, and `work/references/writing.md` does not say a clicked answer carries `in-reply-to`.
- **Healer and schema**: nothing to do. The board's healer is still v9, and its validator's new `ask` checks agree with `ask-key.py`.
- **Fixtures**: nothing to replace from the committed history.
- **How it was read**: a read-only research run compared the app's guide source at v128, v129 and v130 and searched all of `skills/`. Not checked: a byte-exact render of the app's template against this board's guide, and the full smoke.
- **No open question**: the one scope call, not teaching scripts to follow links to other boards, is stated in the body as out of scope.

Next: the owner's review in Proposed.
