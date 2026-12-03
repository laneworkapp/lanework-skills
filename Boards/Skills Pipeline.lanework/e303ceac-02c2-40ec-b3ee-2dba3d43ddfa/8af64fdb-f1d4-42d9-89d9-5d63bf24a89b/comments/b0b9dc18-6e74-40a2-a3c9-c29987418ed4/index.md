---
schema: 1
kind: comment
created:  {at: 2026-10-06T23:24:40Z, by: {name: claude, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-10-06T23:24:40Z, by: {name: claude, kind: agent, model: claude-opus-5-5}}
ask:
  for: rzen
  options:
    - {label: A, text: "stop on loss, so merge-board.sh places the text."}
    - {label: B, text: "never stop, and keep the losing text under .git only."}
---
Should the merge driver stop the git merge when it would otherwise lose text?

Why now: it decides the rework in progress.
If no answer: A, at merge.
Context: the comment above.
