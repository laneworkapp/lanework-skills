---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:29:26Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:29:26Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build it as one small change in `skills/heal/scripts/heal-descriptors.py`: a plain title that reads `~`, `null`, `Null` or `NULL` after the comment cut is null; quoted values stay text.**

- **Approach**: in `Document.title`, the check goes on the plain branch only, after the trailing ` #` comment is cut, so `title: null # x` is null as YAML reads it. The lane then drops out at the existing `if not d.title()` filter in `find_changes`, exactly as a `# only` title does since `1a286035`; no new output line. The four spellings are written out in place, matching the tuple in `heal-board.py`'s `heal_title`. The body's file path is wrong and the shaper corrects it: the script lives under `skills/heal/scripts/`, not `skills/lanework/scripts/`.
- **Not**:
  - Not a reuse or copy of `heal-board.py`'s `scalar`: it also turns `true`, `yes`-style words and numbers into non-strings, which would drop or crash on a lane titled `2026` or `True`. Only null is in scope.
  - Not case-insensitive: `nULL` and `Nullable` stay text, as in YAML and in `heal_title`.
  - Not applied to a quoted value: `title: "null"` is the text `null` in both scripts today and stays so.
  - No info line for a null title. `heal-board.py` already prints the skip that says to write the text by hand; a second line would be the two-instructions problem the source card closed.
  - `heal-board.py`, `read-board.sh` and `lib.sh` are not touched. `heal-board.py` is the port that the `heal_pair` cases compare line by line; a board with a null title fails the validator, which is why the source card left `read-board.sh` alone, and the same reason holds here.
- **Split and order**: one worker, one commit. Nothing must land first: the leading-`#` change this builds on is on main.
- **Tier**: sonnet
- **Review**: standard. The diff changes what a dry run reads, not what is written: a null-titled lane was never in the matched set, so no body write is added or removed. A `team.md` trigger that fires on its own still raises it.
- **Verify**: one block in `sec_lane_actors`, next to the `# only` case, on a throwaway pipeline board:
  - an extra lane for each of `~`, `null`, `Null`, `NULL`, and one `null # x`: the dry run's "outside the set" line names none of them, and `lane Proposed: fill-body` still prints. On the script before the change the line names them, so the case fails there (FAIL-BEFORE measured, not argued).
  - the other side, in the same block: lanes titled `"null"` (quoted) and `Nullable` are still named outside the set. This is the assertion that fails if the check is put before the quote branches or made case-insensitive.
  - `--only heal_board` and `--only heal_descriptors` pass unchanged, `heal-board.py` is byte-identical, and the digest for a board without such titles is unchanged.
  - The board in the case does not validate, so the case does not call `validate`.
- **Open calls**: none
- **Back if**:
  - a null title turns out to reach any caller of `Document.title` other than the filter in `find_changes`
  - the fix seems to need a change to `heal-board.py`, `read-board.sh` or `lib.sh`, or to any Markdown under `skills/` or `docs/` (none describes how a null title reads today, so none is expected)
  - a `heal_pair` case changes its output
  - the board's own healer is found to read a fifth spelling as null
