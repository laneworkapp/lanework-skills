---
schema: 1
kind: comment
created: {at: 2026-12-05T22:30:00Z, by: {name: claude, kind: agent, model: fable-5.2}}
modified: {at: 2026-12-05T22:30:00Z, by: {name: claude, kind: agent, model: fable-5.2}}
ask:
  for: anyone
  parts:
    - title: Header colour
      options:
        - {label: A, text: "Keep the bar"}
        - {label: B, text: "Move it to the seam"}
    - title: Card count
      options:
        - {label: Show, text: "Beside the title"}
        - {label: Hide, text: "Leave it out"}
    - title: "Scope: lanes"
      options:
        - {label: All, text: "Every lane"}
        - {label: Done, text: "Only Done"}
    - title: When
      options:
        - {label: Now, text: "This week"}
        - {label: Later, text: "After the release"}
---
Which header colour do we build, and does the card count show?

Why now: the surface work waits on both.
