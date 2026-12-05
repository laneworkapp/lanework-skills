---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:34:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T12:34:14Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built on branch `roles` at `f6159e1`; scoped checks are green, the walk-through found two uncovered hand-offs, and one `Back if` line fires.**

- **Evidence**: reference check 308 references, 0 missing; size check 65 rows, 0 wrong; smoke `static,versions` 11 passed. Full smoke not run (the lead's).
- **Greps**: `proposal reviewer` prints nothing (one hit at the merge-base). No line has a shaper posting an ask, and the old closing paragraph is gone. `docs/skills/work.md` names `shaper.md` and says a shaped proposal is checked before the gate.
- **Grep that cannot pass as written**: `lanework://` or the two card ids under `skills/` prints 44 lines, 44 at the merge-base too, all link formats and examples. Added lines matching: 0. Card ids under `skills/`: 0.
- **Guide read** (v130), reading only: stamps, record versus ask, `ask` with `waiting` left to the session, body edits keeping unknown keys such as `claimed`. No contradiction found.
- **Walk-through** (reasoned): sweep row, counsel consult, stake and shaping START, farmed shaper, hand-back, check, change round, second check, asks, move and release. Each of those has an owning file.
- **Uncovered 1** (the record's own `Back if` example): counsel recused → no check, yet the shaper lives until its proposal is checked. Neither body says when it is shut down. Left as specified.
- **Uncovered 2**: a card back in Shaping with a shape-stage counsel record gets no new consult, and the earlier counsel is shut down or in another session. No text says who checks. Left as specified.
- **Decided, a home that disagreed**: `counsel.md` § Consult step 3 posted asks at once, the check holds them. Step 3 now says "at shaping, after § Check".
- **Decided**: the pasted Short form tells any worker an ask is posted. The shaping line in `farmed-prompt.md` says `shaper.md` § Open calls overrides it.
- **Accepted limitation**: § Check is about 140 words against the specified 110; `shaper.md` is 413.
