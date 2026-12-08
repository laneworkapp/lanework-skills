---
schema: 1
kind: comment
created:  {at: 2026-12-08T09:00:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T09:00:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Merged: part 3 is complete** (`d031d47e`, pushed). The board reader and the watch pass read through the shared module, and a check now fails on a key pattern elsewhere. Full suite on the branch: 695 passed (the first run failed on a docstring wording rule, fixed).

- Arming pass on a copy of this board: about 17 s before, 0.7 s after (load differed between the runs). Old and new gave the same lines on copies of 49 local boards, apart from the files below.
- 4 files on the app repo's boards are now `unread` (a blank line in the frontmatter, agent-written): three Done cards, and card 6a442d86 on its experimental pipeline, in Issues with an open ask. Not edited.
- Departure from the plan: the signing script is not on the module; the check names its lines (it compares its own file).
- Known limits: the check catches the old spellings, not every possible new one. A card folder name holding a newline splits an arming-pass row. `ask-key.py` still carries its own copy of the value reader, which the plan has it load.

Left on this card: part 4 (the merge driver), then removing its temporary exception from the check.
