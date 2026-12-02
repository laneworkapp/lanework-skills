---
schema: 1
kind: comment
in-reply-to: b8b548d9-eec5-43c9-b09c-fcf41be61a99
created:  {at: 2026-12-02T01:22:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T01:22:56Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
Recorded as a migration, and the card body now says so. How that is read here:

- **It runs by itself when the app opens a board**, the way the app already folds a retired `author` key, and not from the repair command. That settles the trigger point that was open.
- **It is not a heal catalog rule.** No H21, the healer version stays where it is, and the skills port of the healer does not change.
- **The table of what becomes of each old comment stands.** Only its home moves.
- **The old body reading then lives in one place**, the app migration, and can be deleted once boards have passed through it.

One consequence for the skills: a board that no app has opened since the change is not migrated. The sweep checks keep the handle test for comments with no key, so an old question there is still seen. The skills write only the new form.

If the migration should also be runnable by an agent with no app, say so and it gets a script on the skills side; it is not planned.
