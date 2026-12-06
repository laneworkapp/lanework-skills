---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:32:59Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:32:59Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: settle all three corners in `counsel.md`, as three one-line rules: the round cap counts per stay in Shaping, a counsel that recuses ends at its reply, and a drop point left after round 2 is decided in the body instead of asked.**

- **Approach**:
  - **Rounds**: the two-check cap counts per stay in Shaping. A card that left Shaping and came back starts at round 1; a later session picking up the same stay continues the count, read from the CHECK records on the thread. Reason: a cap for the card's life gives a bounced card no check at all, so every point on the new proposal goes to the owner. Where the thread cannot show which stay a CHECK belongs to, count from round 1: a spare check costs one top-tier turn, a missing one costs asks. Home: `counsel.md` § Check, Rounds.
  - **Recusal**: a counsel that recuses is done at its RECUSE reply, at any stage, and is shut down then. It holds no record, so § Back has nothing to send to it; if the work later meets stakes, that is a new consult, which § When already allows because the thread holds no record for the stage. Home: `counsel.md` § Cost, with one clause in § Back for the recused case. The counsel "lives until" cell in `team.md` reads true after it and states no rule.
  - **Drop after round 2**: written for the recommended option of the open call below. A point that only drops an open call → the session rewrites that open-call line as decided, with the reason from the CHECK record, and posts no ask for it. Every other open point stays an open call, as now. Reason: counsel's call binds (`counsel.md` § The record binds) and `shaper.md` § 4 already has a call the record settles decided in the body; the owner still reads the decided line at the gate. Home: `counsel.md` § Check, Rounds.
- **Not**:
  - No edit to `writing.md`, `sweep.md` or `shaper.md`: the first two belong to the cards below, and the decided-line format already lives in `writing.md`.
  - No third check, no new `Stage` value, no round number written into the CHECK record, no script or smoke case. Needing one of those is new behavior and goes back to counsel.
  - No change to § When: whether a bounced card's shape-stage record is stale is a different question from the cap. An owner's ruling already beats the record.
  - `lead.md` § Tear down stays: it is true of a counsel that stayed in.
- **Split and order**: one shaper, then one fixer, prose only. Files: `skills/work/references/counsel.md`, `skills/work/references/team.md`, `docs/skills/work.md` (the Counsel paragraph says whatever is not ready after two checks is asked; it has to read true), `README.md` § Sizes last. `templates/counsel-record.md` § Check only if a drop point would otherwise reach the session without its reason. Depends on none of the five fixes now in worktrees.
  - [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00): shaped apart, built together. Its sweep row sends a stranded card to § Check and needs this card's rule for which round that check is; both edit § Check, the docs page and the same § Sizes lines. One landing branch, one fixer, one review, this card's commit first. The shaper recommends Build, and names that card as the one it lands with.
  - [Shorten what the skills make agents write on cards](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11): Active on `main`, with uncommitted edits to `README.md`, `docs/skills/work.md` and `writing.md`. This card builds on a branch, never in the main checkout, and rebases after that card's steps are committed; § Sizes is recounted at the rebase.
  - [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14): this card lands before its row 3 starts on `work`, written in the pilot style so row 3 has nothing to redo. Row 3 already started → wait for it to land, then build against its text. Never beside row 3. Rows 0 to 2 touch none of these files but § Sizes.
- **Tier**: sonnet, shaper and fixer.
- **Review**: adversarial, asked for here: rule text that binds every later shaping. Scoped to three walk-throughs, each step with one owning file.
- **Verify**:
  - Bounced card: checks 1 and 2 are available again. Session change inside one stay, one CHECK on the thread: the next check is round 2, not round 1.
  - Recusal at shaping and at build: no counsel is alive after the RECUSE line; § Cost, § Back and the roster cell agree; a later need reaches a new consult through § When.
  - Round 2 leaves only "drop X": the body shows X decided with its reason, no ask is posted, `waiting` is not set, and the sweep's "Approved, unruled" row finds nothing. Round 2 leaves "drop X" and one other point: only the other is asked.
  - No added line under `skills/` holds a card link or card id. `tests/check-refs.sh` and `tests/check-sizes.sh` pass, plus the sections `tests/scope.sh main` names.
- **Open calls**:
  - After the second check, a question counsel says to drop. **Decide in body** (recommended): the session records it decided with counsel's reason, no ask; it is read at the Proposed gate like any decided line. **Still ask**: every point left after the second check is asked, as today. It sets how many asks reach the owner before their own gate, so it is the owner's. The body is shaped for the first, with its open-call line; the ask's default is the first.
- **Back if**:
  - the counsel record on the sibling card counts checks or marks "checked" in a way this one's per-stay count contradicts
  - a stay in Shaping cannot be told from the thread without a new record line or a script
  - the open call is ruled "Still ask": the third rule and its docs clause leave the scope
  - `counsel.md` or `team.md` moves on `main` before the merge, or row 3 of the cut starts on `work`
