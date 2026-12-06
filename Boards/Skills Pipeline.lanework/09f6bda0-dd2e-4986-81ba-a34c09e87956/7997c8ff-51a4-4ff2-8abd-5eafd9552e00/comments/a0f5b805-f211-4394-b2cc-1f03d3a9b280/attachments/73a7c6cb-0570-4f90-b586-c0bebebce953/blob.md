# Review walk: branch `build-sweep-rules` at `74a8b137`, merge-base `4de77fff` (adversarial, opus)

Shared by the three cards on the branch: 9409ea34 (proposal-check corners, `dc288cdc`), 7997c8ff (stranded Shaping cards, `66fbb346`), 8abc0e3c (researcher privacy, `74a8b137`). Read in a detached scratch worktree at the merge-base, then at each commit. No board written, no smoke run (the lead owns the gate; the fixer's 187-pass run is on the threads).

**Hypotheses**, written after reading the cards and the diff, before the fixer's walks and its "Limits of these walks".

1. The stranded block's unfolded-answer exception masks any owner write made after an answer, since an app write carries no `by` either way. HELD (blocking 1 on 7997c8ff).
2. A card at the bar with no hand-back record (owner-written, self-shaped, a shaper that died before its record) has no anchor for "later", so the block either reshapes it or moves it unchecked. HELD (blocking 2 on 7997c8ff).
3. A same-session write after a silent bounce reads as a renewal and the card is moved. HELD, but it is the residual of counsel's own ruling (CHECK on 7997c8ff: "acted on only when that stamp carries the session that signed that record"), so a note.
4. The per-stay round cap contradicts § Check, When, which owes a check on every hand-back. HELD in one corner (a reshape after a ready check in the same stay), pre-existing in kind: note.
5. The recusal rule contradicts `lead.md` § Tear down ("Fixer and counsel: when the card closes"). Text disagrees, but counsel ruled `lead.md` stays ("true of a counsel that stayed in"): not a finding.
6. The drop rule's decided line could keep the `**Open call**` marker and trip the Approved, unruled row. REFUTED: § Rounds sends the format to `shaper.md` § 4 (decide it in the body, with the reason), and the card's own body shows the ruled/struck form; nothing in `sweep.md` greps the marker.
7. The privacy sentence widens to card text and bans the question's third-party subject. REFUTED: it names only names, paths, hosts, emails, ids and secrets, word for word with the body that counsel's CHECK: change produced.

## Checklist

- **Context**: the three cards, every comment on each thread (counsel records, CHECKs, shaper hand-backs, the ruling A and its fold on 9409ea34, fixer plans and build records, walks and smoke attachments), the board's Shaping and Proposed lane bodies, the repo `CLAUDE.md`. Fixer's linked context real: the block cites `counsel.md` § Check, Rounds as the first commit leaves it.
- **Diff from the merge-base**: 7 files, +40 −15. `dc288cdc`: `counsel.md`, `team.md`, `templates/counsel-record.md`, docs § Counsel, README. `66fbb346`: `sweep.md`, docs § Sweeps and § Shaping, README. `74a8b137`: `researcher.md`, docs § Research, README. Each commit touches only its card's Files list.
- **Correctness vs done-when**:
  - 9409ea34: three rules, each stated once in `counsel.md` (Rounds sub-bullets, § Cost bullet with one § Back line). `team.md` cell states no rule. Template asks for the reason on a drop. Docs § Counsel agrees. The four walks give the stated result.
  - 7997c8ff: the row and block are present; the fixer's 14 cases hold as written. Two cases outside them do not (below). Docs § Shaping agrees with the block, except where blocking 1 makes its "shaped again instead of moved on" untrue.
  - 8abc0e3c: both sentences word for word with the body. Replays 1 to 3 hold.
- **Project conduct**: one topic one file holds (rounds and drop in `counsel.md`, recusal in § Cost, the stranded steps in `sweep.md`, each cited elsewhere). Telegraphic. Citations within `work` as `<file>`, matching the rest of `sweep.md`. No card link or id under `skills/`. No real user, path, host or email in any added line (grep of `+` lines for user names, `/Users`, `/private`, `.dev`, `@`, `lanework://`, uuid shapes: nothing).
- **Both paths**: the stranded block's paths walked below; two unflagged in the body (blocking).
- **Fail-before**: prose; REASONED by the fixer and by me. Before: no row routes a card at the bar in Shaping; `counsel.md` had only "No third round" and "when its card closes".
- **Test adequacy**: no script change, so no smoke case (repo `CLAUDE.md`).
- **Blast radius**: as planned on each card; README § Sizes is the only shared file.
- **Population**: `tests/check-sizes.sh` 68 rows, 0 wrong, and `tests/check-refs.sh` 324 references, 0 missing, at each of `dc288cdc`, `66fbb346`, `74a8b137` (own run). `wc -w`: counsel.md 944, researcher.md 596, sweep.md 1,350, team.md 685, counsel-record.md 203: the README rows.

## The departure in the "no round left" line (7997c8ff)

Body: "no round left → its open points are open calls". Built: "none → its open points as `counsel.md` § Check, Rounds says". Right, and allowed: the same body says "Rounds are not restated: cite `counsel.md` § Check, Rounds"; the build counsel record says the block cites § Rounds as the first commit leaves it; and the body's literal words would contradict the ruled drop rule (a drop point is decided, not asked). No Back if fires: it adds no word to `counsel.md`.

## Own walks of the stranded block (`sweep.md` lines 39 to 52 at `74a8b137`)

Stamps: the app writes `modified: {at}` with no `by` (`tests/fixtures/app-writes/README.md`); the app clears `waiting` when a human replies (`writing.md`, "The app clears it when a human comments after `since` or replies to the ask"); a lease write replaces `modified` with the holder's session id (`lanework/references/writes.md` § Lease); records carry the free `--session` label (`post-comment.sh` header).

**W1. Answered ask, then an owner write, no comment (the folded vs unfolded case).** Shaper S hands back with an open call; CHECK: ready; S posts the ask (in Shaping, as this board's Shaping lane body has it: "once ... its open questions are answered, the agent moves it"); S dies. Owner clicks an option: app clears `waiting`, `modified` no `by` at T1. Owner then edits the body (narrows scope), or drags the card to Proposed and back, no comment: `modified` no `by` at T2 > T1.

- `waiting` set? no.
- Back below the bar: owner comment answering no ask? no (the click answers the ask). `modified` later, no `by`? yes, but "unless an answered ask's open-call line is still unfolded": it is unfolded → not counted. START? no.
- Not shown unmoved: needs a `by`; none. Lapsed claim from a session with no record? S has records.
- Else, "or the unfolded-answer case" → fold → nothing owed → **move to Proposed**. The owner's later edit gets no reshape and no check.
- Folded variant: a watch W folds at T1' (modified by W), then the owner writes at T2: no `by`, nothing unfolded → Shaping to advance. Correct. So the fault is the unfolded window only.
- Tellable from stamps already on the card: the app's clear lands at the answer, so `modified.at` later than the answering comment's `created.at` is a later owner write. Not verified against app bytes (the fixtures hold no app clear of `waiting`).
- An owner edit before the answer (T0 < T1) is overwritten by the clear's stamp and cannot be told: residual.

**W2. A hand-back from the same session as a later write (gap 1).** S hands back, CHECK: ready, S moves the card to Proposed and releases. Owner bounces it to Shaping, no comment. Same session S (a long sweep or watch, or a later run reusing the same `--session` label) stakes it to reshape and dies before its `**START: shaping:` (a separate `post-comment.sh` call, `writing.md` § START; only builds stake and START in one call). Lapsed claim from S, which has records; `modified` from S → "its renewals" → Else → nothing owed → **move to Proposed** past the bounce. Inside counsel's ruled rule, so a note. Same class: two runs sharing a free label read as one session. The reverse (label differs from the lease's session id) turns the normal walk 1 into a report: safe.

**W3. A card at the bar with no hand-back or CHECK record (gap 3).** Three sources: an owner-written card filed or edited to the bar in Shaping; a card a session shaped itself (its closing record carries the session's own stamp name, `shaper.md`: "stake, stamp ... stay its own", and its line 1 has no fixed form: "SHAPED:" and "Shaped:" both appear on this board); a shaper that wrote the body and died before its record.

- "Counted from the newest hand-back or CHECK record": there is none.
- Reading (a), every no-`by` stamp is "later" → Shaping to advance: a reshape of an owner's finished card.
- Reading (b), nothing is "later" → Not shown unmoved does not fire (no lapsed claim) → Else: no CHECK, "hand-back not checked" does not fit → open call with no ask → ask, or nothing owed → **move to Proposed with no counsel check**. On `main` this card was left alone.
- Two next steps from one state: the build counsel record's Back if "a walk reaches two next steps, or none".

**W4. Lapsed lease.**

- Lapsed claim from the hand-back session, its renewal later than the record → Else → acted on. Correct.
- Lapsed claim from S2 with no record (staked, died before START) → report. Correct; reported on every later sweep until the owner acts.
- S2 posted a Takeover notice before staking: it has a comment, so the second bullet misses, but its stamp is not the hand-back session's → first bullet → report. Correct.
- S2 posted `**START: shaping:` → Back below the bar. Correct.

**W5. Recusal and the per-stay cap (9409ea34).**

- Recused at shaping → no check (`counsel.md` § Check, No check), nothing goes back (§ Back), shut down at the reply (§ Cost), roster cell agrees. Later stakes → new consult; § When's "no consult" fires only on a counsel record, and a RECUSE line quoted in a START is not one. Consistent.
- Owner comments on a card in Shaping after its second check (ready) and before the move: same stay, so no round left; the new hand-back still owes a check "before any ask or move" (§ Check, When) and the cap allows none. Two readings. The cap existed on `main` for the card's life, so not new; the per-stay text does not settle it.
- `lead.md` § Tear down ("Fixer and counsel: when the card closes") reads untrue for a recused or shape-stage counsel; counsel ruled it stays.

## Privacy (8abc0e3c)

- `researcher.md` § Privacy: the sentence closes the two-way reading; it scopes to the listed identifiers, so card text and the third-party subject stay governed by the bullet's first sentence (replays 2 and 3 allowed).
- Docs § Research: "Those names" points at a docs list that omits "any person named in them" (in `researcher.md`); pre-existing, the user page says less than the rule.
- No added line names a real user, path, host or email.
