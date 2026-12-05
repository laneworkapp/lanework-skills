---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:40:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:40:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
RESULT: step 1 audited on `work`, read-only (an opus subagent read every reference, template and script, plus `lib.sh` and `lease.sh`). Nothing edited.

- **Removable now**: about 910 of 10,060 words (9%), about 960 after three script messages are improved. `writing.md` about 600 of 2,338, `templates/ask.md` about 135 of 338, `lead.md` 55, `SKILL.md` 70. Counts are estimates by line range.
- **Condition**: every ask item rests on one rule that stays: a question is posted only with `post-ask.sh`.
- **Messages to fix first**: `start-card.sh` on a shaping body; `post-comment.sh` when `lease.sh release` fails; the exit 3 lease-lost message (say stop and report).
- **Linted only, 14 rules**: each needs a script change to become enforced. Largest: the hand clearing of `waiting` (248 words in `writing.md`) → a `clear-waiting.sh`; a START posted outside `start-card.sh` → `post-comment.sh` refuses; a move into a working lane with no lease → `move-card.sh` refuses.
- **Duplicates, 19 rules stated in two to nine places**: e.g. no handle in the body (9 places), the ask 1s after its record (5), a subagent never stakes (6), open calls ruled on the card (6). Not sized yet.
- **Constraints on any cut**: scripts cite `writing.md § START`, `§ The ask` and `work/templates/ask.md`, so those headings stay; README sizes change in the same commit.
- **Undetermined**: whether a subagent shares the parent's `CLAUDE_CODE_SESSION_ID`, which decides if "a subagent never stakes" is enforced.

Reading: step 1 alone is smaller than the card assumed. Duplicates (the repo's one-topic-one-file rule) look like the larger cut on `work` and should be sized next.
