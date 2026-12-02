---
schema: 1
kind: comment
in-reply-to: 36e810c9-0ef1-41c5-b984-bd17c219c6bd
created:  {at: 2026-12-02T01:30:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:30:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Recorded. Nothing goes into the app for this. The conversion is a Python script for one board, inside a new `migrate` skill, and it has its own card: [A migrate skill that converts old questions to the ask key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd96925a-3b2b-4594-a2ee-ff1be648e6a5).

- **By hand:** the skill prints a `find` line that runs the script over every board under a folder.
- **Through the skill:** it finds boards that need it, shows a dry run, applies, validates. If the harness blocks the write it gives you the command line to run yourself.
- **Same conversion table**, no restamp, safe to run twice, never commits.

One thing to hold in mind: a migrated question shows no buttons in an app build that still reads the body, so the script runs on a live board only after the build that reads the key is installed.

This card body is updated to match. The composer question above is still open.
