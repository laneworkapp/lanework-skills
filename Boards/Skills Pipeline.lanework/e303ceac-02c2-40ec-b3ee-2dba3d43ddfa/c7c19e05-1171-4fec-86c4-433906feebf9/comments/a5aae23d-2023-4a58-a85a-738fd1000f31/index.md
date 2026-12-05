---
schema: 1
kind: comment
in-reply-to: e8a98269-dfc9-4bf6-a60f-add816acb815
created:  {at: 2026-12-05T12:44:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T12:44:36Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Round 1's blocking finding and notes 1 to 4 are fixed as ruled on branch `roles` at `c73298b`; scoped checks are green.**

- **Blocking 1**: ready now means the body stands as written; an open call to add or drop is a change point. The record shape has nothing under ready. After round 2 the session writes each open-call line into the body, then asks.
- **Notes 1 to 4**: "having it checked" in the shaper intro, the "since" clause gone, one closing record per hand-back, a `For the check alone` slot above the stay-in step that the check line refers to.
- **Left**: notes 5 and 6, to be filed by the lead. No docs change: the check paragraph still reads true.
- **Evidence**: reference check 309 references, 0 missing; size check 65 rows, 0 wrong; smoke `static,versions` 11 passed; `under the session` in `shaper.md` prints nothing; 0 added lines with the link scheme or a card id. Full smoke not run.
- **Replay** (reasoned): ready with a dropped or added call cannot be recorded; as a change point the shaper owns the body edit; not ready after round 2 the session owns it.
