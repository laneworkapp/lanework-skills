---
schema: 1
created: {at: 2026-12-02T01:30:08Z, by: {name: "Rouslan Z", kind: "human"}}
modified: {at: 2026-12-02T01:30:08Z}
kind: comment
in-reply-to: 80b0d336-b492-46f5-8ab3-b63c4fba9f0f
---
why dont we build a migration python script that can migrate a single board 

we can use it in a couple of ways

one, run it against all boards using a `find` command

two, embed it in a new skill call it "migrate" and it can find boards that need migration and apply the migration script (that is resident to the skill) as needed and in the event that classifier stops it, let the user run the script manually by provideing them a command line.

i dont want anything embedded in the app for this migration, this will add to tech debt. during beta testing juice isnt worth the squeeze