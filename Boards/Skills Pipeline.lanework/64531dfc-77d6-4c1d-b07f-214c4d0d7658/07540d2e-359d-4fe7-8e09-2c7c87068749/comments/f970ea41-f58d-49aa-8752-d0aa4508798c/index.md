---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:44:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:44:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `file-record.sh --supersedes` takes `file-ticket.sh`'s relations gate; its smoke cases move to a stamped board**

- **Approach**: `file-record.sh` calls `relations_enabled` when at least one `--supersedes` is given, after the target checks (a bad target is still named first, as in `file-ticket.sh`) and before the stage. Refused: exit 1, nothing written, one line in `file-ticket.sh`'s words (the guide predates relations or has no readable stamp; open the board in the app, then file again). One reading of the gate for both relation writers. Without `--supersedes` nothing changes.
- **Not**: `guide_gate` (a board with no guide file would pass here and be refused by `file-ticket.sh`). No fallback write, such as a body link, on an older board. The shared smoke fixture `D` is not given a guide stamp: it has none today, and a stamp there changes how every discovery case files (question form below v130, citations from v117).
- **Split and order**: one worker, one branch. Waits on none of the five fixes in flight. Same file, so not built beside [filing input that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8bec7514-c1e2-4915-a5cc-30f26488d723), [the piped body card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e320110e-c12e-45eb-a878-7113eb0ca4dd) or [comments over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1); [the stamp arguments card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) edits the same docs section.
- **Tier**: sonnet.
- **Review**: standard.
- **Verify**: the existing `--supersedes` cases (`tests/smoke.sh`, the discovery section) run on a board of their own stamped v111 or later and pass unchanged. New, as `file-ticket.sh`'s gate case: guide 110 and no guide file refuse with `--supersedes` (exit 1, board byte-identical, no `relations/`) and file without it; 111 files with one relation. The cite case at v117 stays green. Header exit-1 list, `docs/scripts/discovery.md` and `discovery/references/records.md` say the refusal.
- **Open calls**: none
- **Back if**: any other caller or smoke case files `--supersedes` on a board with no stamp and cannot move; the refusal needs a change to `relations_enabled` or `relation_file`.
