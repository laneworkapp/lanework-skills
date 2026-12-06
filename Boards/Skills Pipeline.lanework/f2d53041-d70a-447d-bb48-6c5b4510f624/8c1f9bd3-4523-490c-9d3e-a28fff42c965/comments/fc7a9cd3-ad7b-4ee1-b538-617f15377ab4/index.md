---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:51:35Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:35Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Shaped: Build after the three cards on the same lines, `union_labels` takes the last `labels` key, no open call.**

- **Evidence**: run on throwaway boards, the label lands in the first key with exit 0, and a hidden spelling in the first key alone refuses the call. The last-wins rule was read in the app's `FrontmatterDuplicateKeyTests`.
- **Decided**: counsel's record. `Doc.raw_lines` and `Doc.set` both aim at the first key, so the last span is picked and written from `Doc.spans`, with no `heal-board.py` edit.
- **Limit on one verify row**: an earlier key that is broken YAML fails the board validator as read, so "does not stop the write" holds only for a board with no validator. A valid non-list value in an earlier key passes the validator.
