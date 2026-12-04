---
schema: 1
kind: card
title: "The heal dry run misstates where the actor sentence goes above markup"
order: 15360
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:09Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:58Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:58Z
---
## What is wrong

When a lane body opens with markup (a list, heading, quote, fence or table) `insert_after_first_sentence` puts the sentence above it as its own paragraph, as the reference says. The dry run line always reads `after its first sentence`. The owner approves the dry run, so the text is wrong at the one step where they decide.

## Repro

Lane body `- builds happen here` / `- one at a time`. The dry run says the sentence goes after the first sentence; the apply writes it above the list with a blank line.

## Files

- `skills/heal/scripts/heal-descriptors.py:469` (the message), `:262-265` (the insert)

## Done when

The dry-run line says where the sentence will land in both cases. Smoke asserts the line for a body that opens with a list.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
