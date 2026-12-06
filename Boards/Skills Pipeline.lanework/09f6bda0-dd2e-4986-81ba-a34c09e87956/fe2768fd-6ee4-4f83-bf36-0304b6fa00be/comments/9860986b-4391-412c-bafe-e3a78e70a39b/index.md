---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:41:47Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:41:47Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now, in its own worktree from main; nothing in flight holds it**

- **Approach**: the body and [the shape record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be/b51a0680-ab8b-433e-b4ba-de66451a9640) as changed by its check stand. Read at `8197922a`: none of the five fix branches, the migrate batch or the prose batch touches `lanework-merge.py`, `merge/references/rules.md` or `docs/scripts/merge.md`.
- **Not**: on a branch with another card. Every branch in flight edits `tests/smoke.sh`, but this card's cases sit in `sec_merge`, which no other one names.
- **Split and order**: one worker. The cases go in first and are shown red on main, then the reader. At landing it rebases `tests/smoke.sh` over whatever merged before it.
  - [The Python restamp card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) edits the same script, `rules.md`, `merge.md` and `sec_merge`. It starts after this one has landed.
  - [The merge-loss card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) amends the `rules.md` line added here, so it follows too.
- **Tier**: sonnet
- **Review**: adversarial. The driver runs on every pull with no agent present. The reviewer writes shapes of its own against the reader and does not stop at the body's list.
- **Verify**: the body's cases, red before and green after. Beside them, the shaper's measure repeated on the finished script: every top-level key of every Markdown file in the repo read by main's `parse_value` and by the new one, 0 differ. The count and the command go in the closing record.
- **Open calls**: none
- **Back if**: any `Back if` of the shape record fires; the key-by-key comparison shows a difference; the fix needs a file outside the four named; the restamp card is opened for building before this one lands.
