---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: an answer stamped `Human`, ` human ` or `HUMAN` reads as no answer to the watch and the waiting-clear lint.**

- **Decided**: read `kind` once, trim spaces and tabs, lowercase it, then compare, in both scripts. This mirrors `IntegrityRules.isHuman` in the app.
- **Rejected**: changing the agent tests in `settle-question.sh` and `lint-leases.sh`. The app has no case-free agent rule to mirror.
- **Evidence**: on a scratch board at v130, an ask with `waiting` removed and an in-reply answer. With `"Human"`, `arm-pass.sh` printed `unmarked` and the lint printed `NO-QUOTE`, exit 1. With lowercase `human` it printed `comment`, and the lint was silent. A patched copy of both scripts gave `comment` and a silent lint for all three spellings, and the old results for `agent` and `robot`.
