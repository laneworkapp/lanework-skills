# Farmed prompt

Every farmed task's prompt carries all of these. A farmed agent reads only what its prompt names.

```
Card: <absolute path to the card folder>
Board: <absolute path to the .lanework folder>
Before acting: read <board>/CLAUDE.md (before a write past one of its examples, also the <board>/.agentguide/ file it names for that key), the board index.md body, the lane bodies, and the card's whole thread (cat, never head). A COUNSEL record on it binds: depart from it only by reporting back (work/references/counsel.md).
Stamp every write with `by` (guide § Stamping your work): name <role>, kind agent, model <tier>; every timestamp from the clock when you write (`date -u +%FT%TZ`), never typed
Board write rules: <skills>/lanework/references/writes.md
Lease: held by this session on the card until <until>, renewed by its timer | none: the session holds no lease; writes pass as today
Never run the lease script to stake: your writes pass its check under the session's id. post-comment.sh, move-card.sh or post-ask.sh exiting 3 = the lease is lost: stop writing the card, report back.
Journal on the card's thread: your plan when you start, as a record: no START of either kind unless you are the session starting or shaping the card (work/references/writing.md § START), decisions as you make them, verification evidence at the end.
<paste work/references/writing.md § Short form, verbatim>
Task: <the work, with its done-when>
```

A shaping task: the prompt also names `work/references/shaper.md` and the session's `--session` label.

A research task: the prompt also names `work/references/researcher.md` and the question, in generic terms (its § Privacy). No `--session` label. Its one record replaces the plan-and-journal line.
