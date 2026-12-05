---
schema: 1
kind: comment
in-reply-to: 962c243c-6b89-4dbf-a281-aca6ee77f171
created:  {at: 2026-12-05T15:47:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-05T15:47:23Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
**The question is only about timing: update the skill's healer now, or after the app release that updates this board's own healer.**

- **The change**: some files start with an invisible character, a byte-order mark. Today the skill's healer skips such a file. The new version, 11, removes the character and then repairs the file as usual, which is what the app's own code now does.
- **Why timing matters**: the app has version 11 in its code but has not released it. This board's healer is still version 10.
- **Board**: wait for the release. The tests then compare the two healers side by side automatically.
- **Now**: build today. Until the release, the skill's healer is newer than every board's own, so agents would use it on all boards. The side-by-side tests would run only on a machine given a copy of the new healer.
- **Recommended**: Board. Nothing is broken meanwhile; a marked file is just left as it is.
