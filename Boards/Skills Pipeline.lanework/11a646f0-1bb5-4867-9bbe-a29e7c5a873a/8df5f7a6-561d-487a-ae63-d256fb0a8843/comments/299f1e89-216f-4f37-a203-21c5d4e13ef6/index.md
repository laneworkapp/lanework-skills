---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:03:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-11-29T15:03:12Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Filed from a report relayed by the Lanework Watch session on the owner's behalf, 2026-11-29.

Checked before filing: both cases reproduce against `skills/work/scripts/lint-ask.sh` on `main` at `fafe3770` using scratch files outside any board. The app's rule was read from `AskShape.swift` (`maxLabelLength = 24`, first character an ASCII letter, separator `: `, at least two option lines).

Not checked: whether the app requires a line reading exactly `Options:` before the list. The suggested fix assumes the list starts there.

Filed in Issues because the lint lets through a broken ask. Nothing is built.
