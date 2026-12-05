---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:47:05Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-05T12:47:05Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Body rewritten as a proposal following the counsel record; no open call, recommendation Build.**

- **Measured**: `by_kind` on 26 shapes with the validator copy, and the end-to-end effect through `arm-pass.sh` and `lint-waiting-clears.sh`; the proposed rule was prototyped in scratch only.
- **Added**: quoted `"kind"` reads as no kind today though the validator passes it, and `subkind:` is read as `kind`. Both are fixed by finding `kind` as a whole key, a quoted one included.
- **Sort note**: a comment with no stamp sorts after every stamped one (run, not reasoned).
- **Noted**: until the next card, `kind:agent` and `"kind": agent` split `isag` from the lint.
