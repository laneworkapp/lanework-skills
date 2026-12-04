---
schema: 1
kind: comment
in-reply-to: 0d3aa95c-c409-4877-b4c0-2425b4268065
created:  {at: 2026-12-04T12:08:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T12:08:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Only one of the two is a script: the app has a script healer it ships into every board, and a built-in heal inside the app itself.**

- **The script healer**: `.schema/bin/lanework-heal.py` in each board folder, written there by the app. A person or an agent runs it by hand. It refuses a file that starts with a byte-order mark and reports that the file does not parse.
- **The built-in heal**: Swift code inside the app (`Storage/BoardHeal.swift`), run by the app with no script involved. It reads through the mark and heals the file.
- **Why it matters here**: the skill's healer is a hand port of the script healer, and today it reads through the mark like the built-in one. The card proposes moving it to refuse, to match the script it is a port of.
- **The disagreement is the app's own**: its two healers treat the same file differently, and that part belongs on the app's board, not this card.
