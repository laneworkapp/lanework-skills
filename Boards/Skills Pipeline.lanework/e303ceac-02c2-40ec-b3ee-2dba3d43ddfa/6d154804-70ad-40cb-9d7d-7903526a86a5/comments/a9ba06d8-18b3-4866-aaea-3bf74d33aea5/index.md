---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:15:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:15:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The fix is on `main` in commit `bb660235`.

- **Built**: `fm_value` and `frontmatter_of` in `lanework/scripts/lib.sh` drop a leading byte-order mark, byte-wise, in every locale. A marked card or lane now reads with its title and order.
- **Reviewed**: approved in round 1; both notes fixed in round 2 and re-measured.
- **Evidence**: full smoke on merged `main`, six parallel groups, all exit 0, 504 passed (62, 120, 93, 136, 67, 26), one more than before for the new case. Unmarked files read the same as before: 10 multi-byte files, 140 comparisons, 0 differences. `read-board.sh` on a 200-card scratch board takes about 1.3 s before and after.
- **Not covered here**: scripts that find the frontmatter on their own, tracked on [Scripts outside lib.sh misread a file that starts with a byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5af25307-1396-4596-9237-11af76869973).

Changelog: Boards whose files start with a UTF-8 byte-order mark now read correctly: card titles and order no longer come back empty in the skills' scripts.
