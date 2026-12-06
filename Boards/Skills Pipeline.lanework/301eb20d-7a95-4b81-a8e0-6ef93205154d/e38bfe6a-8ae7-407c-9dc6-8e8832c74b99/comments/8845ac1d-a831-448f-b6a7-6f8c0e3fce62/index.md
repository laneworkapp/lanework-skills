---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:29:49Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:29:49Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written; Build after ed1f335f is on main; one claim of the counsel record does not reproduce**

- **Scope**: ten places in eight scripts, all red on main `6966f0a5` by a run on throwaway boards (flow and block, `"created":` and `created :`). The body lists each with its measured effect. No reader outside the counsel list, and no writer of the spelling (heal `emit_stamp`, `comment_file`, `found-board.sh`, `post-comment.sh` all write the plain key).
- **Wrong in the record**: `lint-waiting-clears.sh` does not count the agent comment a human reply, and `arm-pass.sh` prints no `comment` for it. The time is lost with the author and a row with no time is dropped, so the effect is the ask vanishing (`NO-QUOTE` gone). The author misread that acts: `comment_facts`, `is_recap_click`, `arm-pass.sh` `unmarked` and `unstaked`.
- **Found beyond the record**: `by_read` reads no session and no name when the first key is `created :` (kind is still found), so the key line handed to it is rewritten `created:` plus the rest; prototyped on all four spellings. A key line found by `fm_key` also finds `in-reply-to` in any spelling, so its value is cut after the first colon. Both are in the body.
- **Not built, and a second card**: `by :`, `session :` and `kind :` (blank before the colon inside the stamp) are read as no session or as the owner, by `by_read` and `by_kind` in `lib.sh`. That is the inner-key class, a separate Issue from lint-stamps' one.
- **Order**: after ed1f335f; adjacent to 8574ddb0 (`thread`, `post_record`, `newest()` by prefix) and 5dc35449 (other lines): land in any order, second rebases. Retitled: the widened scope made "Four readers" wrong.
- **Not run**: `lease.sh stake` (it starts a timer); `thread` and the same-second `grep` were run alone, as the functions.
