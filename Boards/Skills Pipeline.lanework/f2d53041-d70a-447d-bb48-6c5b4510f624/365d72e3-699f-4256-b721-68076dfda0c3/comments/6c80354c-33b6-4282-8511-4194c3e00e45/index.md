---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:33:52Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:33:52Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `title` and `order` read through the key function the restamp card adds; `kind()` has no caller and is deleted, not fixed**

- **Approach**:
  - **`title()`, `plain_title()` and `order()` name their line by the key function** [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) puts in `heal-descriptors.py`. No second rule, no second function.
  - **A repeated key reads from its last entry**, as that card rules for the merge. Run on main `88fea03f`: `title: A` above `title: B` reads `A`.
  - **`kind()` is removed.** Nothing calls it, and a lane is defined by depth.
  - **The body states what a missed title does**, measured on a throwaway board: with `"title":` or `title :` the lane is dropped without a line, so it gets no descriptor and can cost the board its lane set. Run: `"title": Ideas` reads as none, `order : 3` as no order.
  - **Values stay as read today.** Only the key's name changes.
- **Not**:
  - Not a wider `order` value reader (a quoted or signed number). Another defect; `order` only sorts the listing.
  - Not a line naming a lane with no title. An untitled lane is legal and stays silent.
- **Split and order**: one worker, tests first and red. It builds after the restamp card lands, on main, never beside it: same file, same smoke section. It depends on none of the five fixes in build beyond `tests/smoke.sh`.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: standard. A lane newly read can now be written by `--apply`; the dry run and digest already gate that.
- **Verify**:
  - Red first: a pipeline board whose lanes carry `"title":`, `'title':` and `title :` gets the same change list as its plain twin, and `--apply` then validates.
  - Red first: a lane with `title` written twice is read by the last.
  - Red first: two lanes ordered by `order :` list in that order.
  - Green before and after: every existing heal-descriptors case, same bytes and same digest on plain boards.
  - `docs/scripts/heal.md` Reads row says how a key is read.
- **Open calls**: none
- **Back if**:
  - the restamp card is not built, or its key function lands in another shape
  - a caller of `kind()` turns up
  - a digest changes on a board with plain keys only
