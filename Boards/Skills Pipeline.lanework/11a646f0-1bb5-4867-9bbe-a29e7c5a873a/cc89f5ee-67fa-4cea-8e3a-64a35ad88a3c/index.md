---
schema: 1
kind: card
title: "The ask lint still passes some asks that draw no buttons"
order: 1024
labels: [{text: "work", kind: {type: "text", text: "Text", icon: {glyph: "tag"}}}]
created:  {at: 2026-11-29T15:49:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T15:49:06Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
`lint-ask.sh` still passes some asks the app draws no buttons for. Found by the reviewer of [8df5f7a6](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8df5f7a6-561d-487a-ae63-d256fb0a8843), outside that card.

## What happens (measured by that reviewer on scratch files, 2026-11-29)

- **Other bullet markers**: options written with `* ` or `1. ` pass. The lint only looks at `- ` bullets, and the app only reads `- ` lines as options.
- **No question reading**: the app draws buttons only when the first line holds a `?`, or starts with a handle, or a line reading exactly `Options:` sits above the first option. `Pick one for the drag fix,` followed by the handle and two labelled options passes the lint and draws nothing.
- **CRLF line ends**: the lint fails the Recap check on a body with CRLF line ends, while the app draws every button. The old lint did the same.
- **Label length**: the lint counts code points and the app counts visible characters, so a label of joined emoji can fail the lint and work in the app.

## Not decided

Which of these the lint should check, and whether the last two matter at all. Nothing is built.
