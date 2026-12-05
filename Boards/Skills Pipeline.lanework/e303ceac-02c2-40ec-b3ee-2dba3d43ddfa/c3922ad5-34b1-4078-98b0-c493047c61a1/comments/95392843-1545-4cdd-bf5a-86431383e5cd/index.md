---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:42:38Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T12:42:38Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: REQUEST-CHANGES.** One blocking: a proposal check that answers ready while dropping an open call leaves a body edit nobody owns. There are also 6 notes.

- **Stance**: adversarial. Trigger: the counsel record asks for it.
- **Round**: 1
- **Card**: [c7c19e05](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9) with [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) folded in
- **Branch**: `roles` at `bd2ad6e1`, merge-base `6eca1498`

**Blocking**

1. `skills/work/templates/counsel-record.md:27 @ bd2ad6e` "**Open calls**: <added, dropped, or none>", together with `skills/work/references/counsel.md:55 @ bd2ad6e` "ready, or change point by point; open calls added or dropped". The failure scenario: the shaper hands back a body with open call X, its options and its ask text. Counsel answers `CHECK: ready` with "Open calls: dropped X (the record settles it)". On ready no round goes to the shaper (§ Check, Rounds), so nobody turns X's open-call line into a decided line. `shaper.md` § 4 does that edit only inside the shaper's own pass, and `writing.md` § When to ask has no step for it. The session follows the binding CHECK record and posts no ask for X, then moves the card. The body still shows X as open. After approval the sweep's "Approved, unruled" row ("with an open call and no ruling → post or re-post the ask") asks the owner the very question counsel settled, or the build stalls on it. An added open call on ready has the same shape: the body is missing its open-call line. `writing.md` step 1 lets the session add that line, but no file says so for this path. This is the record's `Back if` "the new walk-through paths find another step with no owner". Fix: in `counsel.md` § Check, make any added or dropped open call a change point, which goes to the shaper to edit the body, so that ready means the body stands as written. Then fix the template line to match. Alternatively, name the session as the one that edits the body before it posts the asks.

**Notes**

1. `skills/work/references/shaper.md:4 @ bd2ad6e` "stake, stamp, check, asks and move stay its own": "check" reads as "the session checks its own proposal". A session below the top tier that shapes a card itself could then skip counsel. That contradicts `counsel.md` § Check, whose only self-shaped no-check case is a top-tier session. § 5 of the same file ("The session then has the proposal checked") gives the right reading. Suggest "having it checked" in place of "check".
2. `skills/work/references/shaper.md:46 @ bd2ad6e` "since the write is under the session's lease": this rationale is wrong. `post-comment.sh` checks the lease by `CLAUDE_CODE_SESSION_ID` ("never --session: that is a free stamp label"), and `writes.md` § Lease says the same. The flag only labels the stamp. Drop the "since" clause, or give the real reason (`writing.md` § START: another label reads as a second builder).
3. `skills/work/templates/farmed-prompt.md:13 @ bd2ad6e` "your plan when you start, as a record ... decisions as you make them, verification evidence at the end": a farmed shaper's prompt carries this line beside `shaper.md` § 5 "One record on the thread". Both texts sit in one prompt and disagree on the record count, which is the shape that ruling 5 in `85e191ac` removed elsewhere. A change round also adds a second hand-back record, and § 5 does not say "per hand-back".
4. `skills/work/templates/counsel-prompt.md:18 @ bd2ad6e` "told above you are spawned for the check alone": the template has no slot for that sentence, and the check line comes after the stay-in step. A session that appends the sentence at the end makes "above" false, and a prompt read in order still reaches § Stakes first. This is the fixer's accepted limitation. A `Check: <no | for the check alone>` line under `Stage:` would close it without adding a stage value.
5. A shaped card stranded between hand-back and check has no sweep row. Path: the session ends after the shaper hands back and before the check. The next sweep finds a Shaping card that meets the bar, so it is not "below the board's proposal bar" (`sweep.md` "Shaping to advance"), and no other row routes it to `counsel.md` § Check, even though § Check's When line covers a later session. The class existed before this branch (a body finished, the move not made), but the check widens the window. Suggest that the row read "below the bar, or shaped and not yet checked".
6. Rounds and lifetimes on resumed paths are unstated. A card bounced back to Shaping does not say whether the two-round cap restarts with the new hand-back, though that is the natural reading. A shape-stage counsel that recused has no check, so under `team.md` ("its card closes, or its proposal check at shaping") it lives until the card closes, across the gate. Both have a cheap fix in the files that own them.

**Checked**

- **Correctness vs done-when**:
  - Done-when of c7c19e05: the shaper row uses the roster's columns, and no undefined row is left. `shaper.md` has all five sections and is cited from `SKILL.md`, `team.md`, `sweep.md`, `counsel.md` and `farmed-prompt.md`. No line has a shaper posting an ask: I read every `grep -rn -i shaper skills` hit, and the old closing paragraph of `farmed-prompt.md` is gone. The guide read is recorded in `a746c4a6`. The full smoke is the lead's.
  - Done-when of c3922ad5: `counsel.md` covers when, returns, rounds, no-check and the shape-stage stop (§ Check, § Cost). `counsel-record.md` has § Check, and `counsel-prompt.md` points at it. The roster has no undefined row.
  - Counsel's Verify (`955d6dfe`, `85e191ac`, `c54a5a40`): `proposal reviewer` in skills and docs gives no hits. `lead/fixer cycle` in `writing.md` gives none, and neither does `overrides` in `farmed-prompt.md`. Card ids or the board id under `skills/`: 0. `lanework://` lines under `skills/`: 44 at head and 44 at the merge-base, with 0 added.
- **Guide read** (v130):
  - Stamping: every write is stamped by role, and the body write restamps `modified` and keeps unknown keys through `writes.md`.
  - Ask and `waiting`: only the session asks, with `post-ask.sh`, which sets `waiting`.
  - Comments: the CHECK record is a record with no question and no mention of the human (template header).
  - Body edits: kept through `writes.md`, including validation. No contradiction found.
- **Walk-through, main path**, every step with its owner:
  - The sweep's Shaping row (`sweep.md`) leads to the consult (`counsel.md` § When and § Consult, stage shape).
  - The stake and the shaping START: `writes.md` § Lease, `writing.md` § START.
  - The farmed shaper: `sweep.md` § Farm and `farmed-prompt.md` with `shaper.md`.
  - The shaper's work: `shaper.md` § 1–4, then the hand-back in § 5.
  - The check by the same counsel, and the CHECK record: `counsel.md` § Check, the `counsel-prompt.md` check line, `counsel-record.md` § Check.
  - The change round and the second check: § Check, Rounds.
  - The asks: `counsel.md` step 3 "at shaping, after § Check", and `writing.md` § When to ask.
  - The move and release: `board-kinds.md`, `writes.md`.
  - Who stops when: `counsel.md` § Cost for counsel, the "lives until" cell in `team.md` for the shaper.
  - The only gap is Blocking 1.
- **Walk-through, counsel recused**: the RECUSE line is quoted in START (§ Consult), the shaper hands back, § Check gives no check, and the shaper ends at hand-back (`team.md`). The session asks and moves. Every step is owned. The recused counsel's lifetime is Note 6.
- **Walk-through, bounced card in a later session**: the shape-stage record is on the thread, so there is no consult (§ When). The shaper hands back, the old counsel is gone, so a new counsel is spawned for the check alone (§ Check When, prompt line). It skips Stakes, cannot recuse and posts only CHECK. Rounds, asks and the move follow as on the main path. If the original counsel recused, no record is on the thread, so the session consults again, and that agrees with § When. Every step is owned. The round count is Note 6.
- **Short form widening**: "A farmed worker (a fixer, a shaper) hands the question to its session". For a fixer this is the same as before (session, or the lead in a build). Other farmed workers, such as a watch action-request worker, now route through the session as well. That agrees with `team.md` § Channels and `watch/references/responding.md`. A session posting its own ask is unaffected, because the session does not receive the paste.
- **Docs**: every claim in `docs/skills/work.md` § Shaping and § Counsel matches the skill text: the same counsel or a new one, two checks, no check after a recusal, the top-tier self-check, the shaper's four "no"s. The Reference rows name `shaper.md`, and the page says a shaped proposal is checked before the gate.
- **Project conduct**: skill and board writes are in separate commits. Nothing under `skills/` names this board or its cards. Agent text is telegraphic. Each rule has one home: the read list in `shaper.md` § 1 overlaps the farmed prompt, but the session that shapes alone needs it. `CHANGELOG.md` is untouched, as the record says.
- **Both paths**: farmed shaper or the session shaping itself, recused or stayed in, top tier or below: each is handled. The self-shaping wording is Note 1.
- **Fail-before**: not applicable (prose only), per the record. Replaced by the guide read and the walk-throughs.
- **Test adequacy**: no script or smoke change. `tests/check-refs.sh`: 309 references, 0 missing. `tests/check-sizes.sh`: 65 rows, 0 wrong. Smoke `static,versions`: 11 passed. I ran all three in the branch worktree at `bd2ad6e`. Full smoke not run (the lead's).
- **Blast radius**: 11 files. These are the union of the two Files lists, plus `docs/skills/work.md` (`955d6dfe`) and `writing.md` (ruling 5, `85e191ac`). Main has moved only by board commits since the merge-base, so `team.md`, `counsel.md` and `farmed-prompt.md` are unchanged there.
- **Population**: the 0 added link lines are counted against 44 at head and 44 at the merge-base. The word counts are from `wc -w` on the 9 changed skill files and match README § Sizes.

**Hypotheses**, written after the diff and before weighing the fixer's walk-throughs (`a746c4a6`, `cd6f060d`, `1bbbb474`). 3 of 6 held, 1 held in part, 2 refuted.

1. An open call that the check adds or drops on ready has no owner for the body edit. Held: Blocking 1.
2. A session below the top tier that shapes alone skips the check. Partly held: the wording in Note 1; § 5 gives the right reading.
3. A replacement check counsel recuses because the prompt order reaches Stakes first. Refuted as a failure, since the clause is explicit. The leftover risk is Note 4.
4. A farmed shaper's prompt carries two texts that disagree. Held, as Note 3.
5. A shaped card can be stranded across sessions. Held, as Note 5, a class that existed before this branch.
6. Widening the Short form changes what a fixer, or a session posting its own ask, is told. Refuted.
