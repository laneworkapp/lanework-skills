---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:59:33Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T05:59:33Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: REQUEST-CHANGES.** Two blocking: the stranded block moves a card to Proposed past an owner write in one stamp case, and reaches two next steps on a card with no hand-back record; three notes.

- **Stance**: adversarial, raised by [the build counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00/b2e14cdb-02ae-4c32-94e8-72004d71b142)
- **Round**: 1
- **Card**: [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00)
- **Branch**: `build-sweep-rules` at `74a8b137` (this card: `66fbb346`)

**Blocking**

1. `skills/work/references/sweep.md:43 @ 74a8b137` "unless an answered ask's open-call line is still unfolded (the owner's answer, not a bounce)": ask posted in Shaping, session dies; the owner answers (the app clears `waiting`, no-`by` stamp), then edits the body or bounces the card, no comment (a later no-`by` stamp) → the exception swallows it → fold → nothing owed → moved to Proposed with no reshape or check. This is the fixer's second listed limit; counsel's CHECK ruled a hidden bounce is not an accepted limit, and it is tellable from stamps already there: `modified.at` later than the answering comment's `created.at` is a later owner write. So the shape-stage Back if ("cannot be told ... without a new key") does not fire. Fix: hold the exception only while `modified` is the answer's own stamp; later → Back below the bar. If the app's clear cannot be trusted to land at the answer's time (no fixture holds one), the unfolded-answer case folds and reports, no move.
2. `skills/work/references/sweep.md:41 @ 74a8b137` "Counted from the newest hand-back or `CHECK` record": a card at the bar with no such record (owner-written in Shaping; shaped by a session itself, whose closing record carries its own stamp name and no fixed line 1; a shaper that died before its record) has no anchor. Read one way it is reshaped; read the other, Else → open call with no ask → ask, or nothing owed → moved to Proposed with no check. On `main` it was left alone. Two next steps: the build record's Back if "a walk reaches two next steps, or none". Fix: no hand-back record → report (Not shown unmoved), and say what counts as one (the closing record of `shaper.md` § 5, any stamp name).

**Notes**

1. `sweep.md:48 @ 74a8b137` "or later from that session: its renewals and fold": the fixer's first limit. The same session re-staking a bounced card to reshape and dying before its shaping START (a separate call, `writing.md` § START) is moved past the bounce; two runs sharing a free `--session` label read as one. Inside counsel's ruling, so not blocking; worth counsel's eye (the shape-stage Back if on telling a bounce arguably fires). A shaping START posted in the same pass as the stake would close it.
2. The "no round left" line departs from the body's words rightly: the body itself says to cite `counsel.md` § Check, Rounds, the build record says so too, and the body's literal words would contradict the ruled drop rule.
3. Docs § Shaping "is shaped again instead of moved on" is untrue in blocking 1's case; it follows the fix.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/73a7c6cb-0570-4f90-b586-c0bebebce953/blob.md), shared with the reviews on [the proposal-check card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01) and [the researcher card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8abc0e3c-01a6-41b9-9d9c-6c74258303ef).

- **Own run**: `tests/check-sizes.sh` and `tests/check-refs.sh` at each of the three commits: reproduced [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01/7f2859ec-96f8-4ca6-bd8d-4cf87f8e702a).
- **Fail-before**: REASONED, prose. Smoke not run (the lead's).
- **Hypotheses**: 3 of 3 on this card held (the third as a note).
