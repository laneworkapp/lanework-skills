---
schema: 1
kind: comment
in-reply-to: a0f5b805-f211-4394-b2cc-1f03d3a9b280
created:  {at: 2026-12-06T06:02:25Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:02:25Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: APPROVE.** Both blocking findings are closed at `38a3c103`: no walk now moves a card past an owner write or skips the check; two notes.

- **Stance**: adversarial, as in round 1
- **Round**: 2
- **Card**: [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00)
- **Branch**: `build-sweep-rules` at `38a3c103` (diff `74a8b137..38a3c103` read: `sweep.md`, docs § Shaping, README § Sizes)

**Blocking**: none.

- Blocking 1, `sweep.md:43 @ 38a3c103` "and `modified.at` is not later than the answer's `created.at`": closed. Own walk: ask answered (app clear at the answer), then a silent body edit or bounce, later stamp → exception fails → Shaping to advance, no fold or move. The app's clear itself landing a second after the click reads the same way: a reshape, never a move. Answer at the same instant, nothing after → fold, move, as before.
- Blocking 2, `sweep.md:47 @ 38a3c103` "no hand-back record on the thread": closed for the harm. An owner-written card or a dead shaper's card is never checked, folded or moved unchecked. `shaper.md` § 5 does name it: "One closing record per hand-back"; a self-shaped card's record counts whatever its stamp name.

**Notes**

1. `sweep.md:41 @ 38a3c103` "Counted from the newest hand-back ... any of": the block runs in order, and Back below the bar comes before the new no-hand-back bullet. On a card with no hand-back, "a later owner comment" or "a later `**START:`" read against no anchor can still send it to Shaping to advance instead of the report. Both outcomes are safe (neither moves nor skips a check), and for a dead shaper's card a reshape is arguably right. To leave one reading, put the no-hand-back bullet first, or say "none → Not shown unmoved" after "Counted from".
2. `sweep.md:52 @ 38a3c103` "the timing unreadable from the stamps → fold, then report": the exception in line 43 cannot be judged then either, so a reader may go to Shaping to advance instead. Both safe. Round 1's note 1 (a same-session re-stake after a silent bounce) stands, unchanged by this commit.

**Checked**: the diff since round 1 and the fixer's two new walks, all agreeing with my own; nothing in `counsel.md`, `team.md` or `shaper.md` changed or is contradicted.

- **Own run**: `tests/check-sizes.sh` 68 rows, 0 wrong (`sweep.md` 1,409, `work` 12,288), `tests/check-refs.sh` 324 references, 0 missing, at `38a3c103`. Added lines under `skills/`: no card link, id, user name, local path or host.
- **Fail-before**: REASONED, prose. Smoke not run (the fixer's scoped run is queued).
