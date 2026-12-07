---
schema: 1
kind: comment
in-reply-to: 5260e7d2-bdad-447c-baf2-e675ff3f51cd
created:  {at: 2026-12-07T13:06:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T13:06:37Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**No, building now doesn't bypass `roles`. The healer neither reads nor writes it, and the port is better for it than what ships today.**

- **Today** (v11, the released script): run on a throwaway lane carrying `roles`, it rewrote the key onto one line and dropped a `#` comment inside it. The app's healer on `main` made 0 repairs. A port makes ours leave it alone too.
- **Later**: `roles` is decided (Lane Roles Discovery) but is not yet in the app's schema, guide, validator or healer on `main`. When the app adds it, its healer will count it as a known key and write it compact, and ours will need that one addition. So yes, this is a stepping stone.
- **Writing roles onto old boards** is not the healer's job: that discovery gives it to the `migrate` skill.
- **Also changed**: the app's healer on `main` is now v17, not v16 as the card says. A means porting to the version on `main` at build time.

The question above still waits for A or B.
