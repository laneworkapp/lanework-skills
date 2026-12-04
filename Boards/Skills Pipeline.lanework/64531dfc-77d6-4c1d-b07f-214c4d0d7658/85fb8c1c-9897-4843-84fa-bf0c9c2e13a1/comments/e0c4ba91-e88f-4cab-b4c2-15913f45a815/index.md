---
schema: 1
kind: comment
in-reply-to: 64c78536-8717-4d9b-8cb2-ab665f60105a
created:  {at: 2026-12-04T12:01:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:01:10Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Not quite: the issue here is narrower, and it is about this one board in this repo.**

- **What the recap describes**: a board no app has opened lately, whose guide is older than the skills. That case is real, and the skills already handle it with version gates. It is not this card.
- **What this card is about**: the app has already updated this board. The newer validator, healer and guide sit on disk, but the copy committed to the repo is the older one. So a test run on this machine uses the new validator, and a clean checkout, which is what the automated test run on GitHub uses, gets the old one that knows nothing about question buttons.
- **The fix**: commit the files the app already wrote, and add one check that fails when the validator is too old.
- **The only choice**: whether the two guide files go into the public repo with the rest. They were held out after the history rewrite. Today they hold no home path, only the app container folder under `~/Library`.
- **A**: commit the tools, leave the guides out. The tests are fixed either way, and the committed guide stays at the old version.
- **B**: commit the guides too, so the repo shows the same guide version the skills are written for.
