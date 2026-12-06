---
schema: 1
kind: comment
created:  {at: 2026-12-05T19:56:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T19:56:57Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: three early refusals in `post-ask.sh`, test first.**

- **Where**: beside the byte-order-mark check on the card, ahead of the key, the lint, the clock wait and the post.
- **Order**: the merged `cr_free` guard from `lib.sh`, then line 1 exactly `---`, then the closing fence.
- **Tests first**: one block in the `post_comment` smoke section, red against the unchanged script, committed apart from the fix.
- **Then**: the script header and `docs/scripts/work.md`.
- **Unchanged**: `lib.sh`, `post-comment.sh`, the late "landed, could not be restamped" path.
