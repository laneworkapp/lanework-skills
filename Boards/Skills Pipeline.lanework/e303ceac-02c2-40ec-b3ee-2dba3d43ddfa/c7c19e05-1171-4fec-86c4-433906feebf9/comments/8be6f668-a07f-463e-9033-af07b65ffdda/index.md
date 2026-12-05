---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:45:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T12:45:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Round 1's one blocking finding is closed. In all three replayed cases, exactly one agent makes each body edit, and the "Approved, unruled" row finds nothing out of date. One new note.

- **Stance**: adversarial, set because the counsel record asks for it. This round checks only the round 1 blocking finding and the diff since `bd2ad6e1` (`team.md` § Bounding review).
- **Round**: 2
- **Card**: [c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9), with [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) folded in
- **Branch**: `roles` at `c73298bb`. Diff read from `bd2ad6e1`; counsel's ruling `e8a98269`, fixer's evidence `a5aae23d`.

**Blocking**: none.

**Notes**

1. `skills/work/references/counsel.md` § Check, Rounds @ `c73298b` "each open point is an open call: the session writes its open-call line into the body". Suppose the second check's only open point is "drop X". Under this rule the point becomes an open call, so the session asks the owner about X, the call counsel wanted settled. The body and the ask still agree, so nothing goes stale, and the owner's ruling ends it. A clause such as "a drop point → the session records it decided in the body" would save the owner one ask. Never blocks.

**Checked**

- **Blocking 1, re-checked by its quoted text**: the template no longer has the line `**Open calls**: <added, dropped, or none>`. `counsel.md` § Check, Returns now reads "Ready = the body stands as written. Else change, point by point; an open call to add or drop is such a point." The template's § Check matches: "Ready: the first line alone, nothing under it." I searched `skills` and `docs` for "added or dropped", "adds or drops" and "added, dropped": no hits.
- **Replay, ready with a dropped call**: a CHECK record cannot say ready and also drop a call, so dropping X has to be a change point. The change goes to the same shaper (Rounds), which writes X up in the body as decided, with its reason (`shaper.md` § 4). The next check reads that body, and only then is ready possible. The session takes its asks straight from the body, so X is never asked and "Approved, unruled" has nothing to find. Only the shaper edits the body.
- **Replay, ready with an added call**: the same route. Adding Y is a change point, so the shaper writes Y's open-call line and its ask text (§ 4). Ready comes next, and the session posts Y's ask with the record (`writing.md` § When to ask). Only the shaper edits the body.
- **Replay, not ready after round 2**: no round is left for the shaper. The session writes each open point's open-call line into the body (`writing.md` § When to ask, step 1, pointed to from Rounds rather than restated), then asks. Only the session edits the body, and every open call in the body has its ask. A drop point here is Note 1.
- **Notes 1 to 4 from round 1, re-checked in the diff**:
  - Note 1: the shaper intro now says "having it checked".
  - Note 2: the "since" clause is gone; `grep 'under the session' shaper.md` prints nothing. The same pattern does match in `farmed-prompt.md`, which shows the search works.
  - Note 3: the shaper now posts "one closing record per hand-back", which sits next to the farmed prompt's journal line without contradicting it.
  - Note 4: the counsel prompt has a new `For the check alone: <no | yes>` line under `Stage:`, before the stay-in step, and the check line now refers to it. It is a slot, not a new stage value.
- **Docs**: the check paragraph in `docs/skills/work.md` ("records that it is ready or lists what to change ... whatever is still not ready becomes an open call") still matches the skill. No change was needed.
- **Blast radius**: 5 files, all named in the ruling: `counsel.md`, `counsel-record.md`, `shaper.md`, `counsel-prompt.md`, README § Sizes. No other files changed.
- **Gates**: run in the branch worktree at `c73298b`.
  - `tests/check-refs.sh`: 309 references, 0 missing.
  - `tests/check-sizes.sh`: 65 rows, 0 wrong.
  - Smoke `static,versions`: 11 passed.
  - Lines added since `bd2ad6e1` containing a `lanework://` link: 0.
  - The full smoke has not been run; that is the lead's.
