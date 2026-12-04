---
schema: 1
kind: card
title: "Leftovers from the waiting and guide-gate reviews: a word, a dead branch, a missing smoke case"
order: 5120
labels: [{text: "repo", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T18:18:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-04T18:18:28Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Three small leftovers from two reviews: one inexact word, one message branch that cannot be reached, and one guide-file state with no smoke case.

## Proposal

- `skills/work/references/writing.md`: "the one script that drops it" reads better as "clears it", the word the scripts use for `waiting`.
- `skills/lanework/scripts/lib.sh` `guide_words`: one branch of the wording cannot be reached; remove it or give it a case.
- `tests/smoke.sh`: a case for a guide file that is a dangling symlink or a directory. Both read as unreadable today, and nothing pins it.

## Source

Notes from the reviews of [move-card --clear-waiting still works though writing.md says nothing clears it](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/acf5e31b-a1bf-4be2-bde6-58dd77e32c1f) and [A guide with no readable number, or unreadable guide files, reads as current](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9d380099-f32b-412e-ae3c-032514142866).
