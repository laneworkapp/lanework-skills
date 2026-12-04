---
schema: 1
kind: card
title: "An answer stamped with a capitalised kind is not seen as the owner's"
order: 13312
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}, {text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:08Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:41:54Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-04T01:11:54Z
---
## What is wrong

The app's human test lowercases and trims `kind`, so an answer stamped `kind: "Human"` clears `waiting` there. The plugin's patterns match lowercase `human` only, so the watch never responds to that answer and the lint reports the clear as unexplained. The app writes lowercase itself, so this needs a hand-written or third-party stamp to happen.

## Repro

An ask, then an answer with `in-reply-to` the ask and `kind: "Human"`, with `waiting` removed. `arm-pass.sh` prints `unmarked ...` and no `comment` line. `lint-waiting-clears.sh` prints `NO-QUOTE <card> <ask>`, exit 1. With lowercase `human` both behave.

## Files

- `skills/watch/scripts/arm-pass.sh:74`
- `skills/work/scripts/lint-waiting-clears.sh:63`
- App side: `Lanework/Storage/IntegrityRules.swift` (`isHuman`)

## Done when

Both scripts read `kind` as the app does: case and surrounding blanks ignored. Smoke covers `Human` and ` human `.

Found by the 0.14.0 audit against lanework-app (guide v130, validator v6, heal v10), 2026-12-03.
