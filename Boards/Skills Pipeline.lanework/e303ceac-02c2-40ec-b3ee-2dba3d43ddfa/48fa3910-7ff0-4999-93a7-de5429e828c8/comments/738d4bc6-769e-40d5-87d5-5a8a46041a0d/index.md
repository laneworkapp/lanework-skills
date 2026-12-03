---
schema: 1
kind: comment
created:  {at: 2026-10-10T12:11:06Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board watch"}}
modified: {at: 2026-10-10T12:11:06Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "board watch"}}
ask:
  for: rzen
  options:
    - {label: A, text: "yes, follow the newest plugin version in the cache"}
    - {label: B, text: "no, cover symlinked installs only, and plugin users re-run /watch"}
---
Should this card also cover plugin installs?

Why now: the spec claims plugin installs and they are not covered.
If no answer: B, when the round-1 fix lands.
Context: the comment above.
