---
schema: 1
kind: card
title: "migrate turns some working questions into malformed ones"
order: 3072
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:41Z
---
## What is wrong

Two cases where `migrate-asks.py` converts a question the old app drew with buttons into an `ask` key the validators reject, so it loses every button:

1. An option whose text is only spaces (or one U+00A0). The script checks `t == ""` only; the new rule needs a non-space character. Result fails `ask-text-invalid`.
2. Label length. `label_len` counts code points minus combining marks. The old app counted grapheme clusters and the new rule counts scalars. A label of `A` plus twelve decomposed `e-acute` (13 clusters, 25 scalars) converts and then fails `ask-label-invalid`. A label of `Fam ` plus four family-emoji sequences (8 clusters, drawn by the old app) is dropped with no skip line: the run reports 2 options for a 3-option question. A label starting with a decomposed accented letter was no option in the old app and becomes one.

## Repro

Body `@anyone Pick?` / `- A:    ` / `- B: second`: prints `convert ...: ask with 2 options`, then both validators fail it. The label cases reproduce the same way with the labels above.

## Files

- `skills/migrate/scripts/migrate-asks.py:278` (text check), `:116` (`label_len`)
- `skills/migrate/references/rules.md`
- App side: the old parser at `git show dfacbf7fc:Lanework/LiveStore/AskShape.swift`; the new rule `Lanework/Storage/AskKey.swift`

## Done when

Every comment the script converts passes `ask-key.py check`; anything it cannot convert cleanly prints a `skip` line and is left as written. No option is dropped silently. Fixtures for the blank text and the three label cases are in `tests/fixtures/migrate/`.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
