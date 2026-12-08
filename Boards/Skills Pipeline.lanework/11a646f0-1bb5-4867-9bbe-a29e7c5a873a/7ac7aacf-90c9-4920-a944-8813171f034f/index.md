---
schema: 1
kind: card
title: "Board merge report: wrong file named, and a restamp remedy that cannot be followed"
order: 1024
created:  {at: 2026-12-08T14:47:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T14:47:52Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The board merge report can mislead in three ways. Nothing is lost or written wrongly in any of them. Found in the final review of part 4 of the shared reader, on 2a540626.

1. **Wrong file named.** When a card's own `index.md` is refused while only one of its comments conflicts, the report names the comment. Cause: in `cmd_resolve`, a refusal with `path == 'index.md'` is matched to the first unmerged path ending in `/index.md`. Name the card's own `index.md`.
2. **Restamp remedy that cannot be followed.** A card outside the written form on both branches, in a lane one side deleted: the report says to fix it on the branch that holds it. Mending either branch alone is refused again, naming the other. Say to fix it on both, or do not gate a side equal to the base when deciding placement.
3. **Heading date.** For a lane or board merged with no readable old version, "Merged from the earlier edit (...)" carries theirs' stamp even when theirs is the later edit.

## Done when

Each has a case in `sec_merge` that is red before and green after, and the printed remedy for 2, run as printed, gets through.
