---
schema: 1
kind: comment
created:  {at: 2026-12-02T23:18:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T23:18:49Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
DONE. The skills are stamped for guide v130, merged to `main` as `384660fd`.

Each difference between guides v128 and v130:

| # | change | outcome |
|---|---|---|
| 1 | v129: links to boards outside the project resolve through the app's `boards.json` | fixed: new entry in `lanework/references/finding.md`, pointing at the guide for the path |
| 2 | only the `ask` key makes a comment a question | no change needed, followed since 0.13.0 |
| 3 | who is asked lives in `ask.for` | no change needed |
| 4 | `anyone` is the reserved handle and the default | no change needed |
| 5 | `waiting` lists the people in the ask's `for` | no change needed |
| 6 | the question template is a whole comment file | no change needed |
| 7 | the key's exact form, and `in-reply-to` on a clicked answer | fixed: `work/references/writing.md` now says the answer carries `in-reply-to` |
| 8 | handles go only in an ask's `for` | no change needed |

- **Healer**: unchanged at v9, matching this board's healer.
- **Fixtures**: nothing replaced. `tests/fixtures/app-writes/README.md` has the v130 note.
- **Review**: independent, APPROVE with two fixes, both made: the board commit count in the fixture note (30, not 28) and a clearer pointer to the guide section.
- **Smoke**: full run on the final head `bea0c56c`, 518 passed, 0 failed. `check-refs.sh` 282 references, 0 missing. `check-sizes.sh` 61 rows, 0 wrong.
- **Stamp note**: after the merge, the release gate section run from the main checkout prints no "ahead of the stamp" note.
- **Changed from the builder's first draft**: the full path of `boards.json` was taken out of the skill. The guide states it.

Changelog: "Skills now follow guide v130."

Ships in 0.14.0 when the owner cuts it.
