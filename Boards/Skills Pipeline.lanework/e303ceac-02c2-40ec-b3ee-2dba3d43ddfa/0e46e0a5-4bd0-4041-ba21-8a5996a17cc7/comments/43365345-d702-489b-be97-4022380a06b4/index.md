---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:48:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:48:24Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Plan and decisions** (branch card/for-dedupe, base db055ef2)

- Wording half: already on the base. The refusal reads "an older build reads a waiting list as no one (this board's guide line is 100, lists from 105): ask one handle, or anyone", and a numberless guide prints "guide has no readable version number" (lib.sh guide_words). Matches the body, `older build` and `one handle, or anyone` both present. No wording change.
- Remaining half: dedupe `FORS` right after the shape loop and before the `anyone`-alone check, case ignored, first spelling kept (bash 3.2 loop, no associative array). So `--for anyone --for anyone` becomes one `anyone` and is written, as the body decides.
- Header line gains the repeated-handle sentence. Test: one block in `sec_post_comment` after the numberless-guide case.
