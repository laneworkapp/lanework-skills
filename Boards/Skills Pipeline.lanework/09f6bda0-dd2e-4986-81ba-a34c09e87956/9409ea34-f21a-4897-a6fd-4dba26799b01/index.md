---
schema: 1
kind: card
title: "Settle the loose corners of the proposal check: rounds after a bounce, a recused counsel, a dropped question"
order: 19456
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T13:53:05Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:57:40Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:27:40Z
---
The proposal check will say how its rounds count after a bounce, when a recused counsel ends, and what happens to an open call the second check drops.

## What is wrong

- **Rounds**: `counsel.md` § Check, Rounds caps the checks at two ("No third round") and does not say whether a card back in Shaping starts again.
- **Recusal**: `counsel.md` § Cost says "Shut counsel down when its card closes". The earlier stop is for one "after its last check", and a recused counsel gets no check. So it lives across the owner's gate. The roster cell in `team.md` says the same.
- **Drop after round 2**: "Not ready after round 2 → each open point is an open call", and § Check, Returns makes "an open call to add or drop" such a point. A call counsel wants dropped is asked.

## Proposal

Three short rules in `counsel.md`, in the telegraphic style of the file:

1. **Rounds** (§ Check): the two-check cap counts per stay in Shaping. Left and came back → round 1. A later session in the same stay continues the count from the CHECK records on the thread. The thread cannot show which stay a CHECK belongs to → count from round 1.
2. **Recusal** (§ Cost, one clause in § Back): a counsel that recuses is done at its RECUSE reply, at any stage, and is shut down then. § Back has nothing to send it. Stakes met later → a new consult through § When.
3. **Drop after round 2** (§ Check, Rounds; ruled below): a point that only drops an open call → the session rewrites that line as decided, with the reason from the CHECK record, and posts no ask. Every other open point stays an open call.

Decided here:

- The decided line gives the call and its reason, as `shaper.md` § 4 has it. It does not take the `ruled <date>` form in `writing.md` § Card bodies, which records an owner's ruling.
- `templates/counsel-record.md` § Check asks for the reason on a drop point. Its Change line asks only for the point and the section, so the reason could be missing.

Not in scope: a third check, a new `Stage` value, a round number in the CHECK record, a script, any change to § When, `lead.md`, `shaper.md`, `sweep.md` or `writing.md`.

## Files

- `skills/work/references/counsel.md`: the three rules.
- `skills/work/references/team.md`: the counsel row's "lives until" cell adds the recusal. It states no rule.
- `skills/work/templates/counsel-record.md`: the reason on a drop point.
- `docs/skills/work.md`, § Counsel: the two checks count per stay; a counsel that steps aside ends there; a dropped call is decided, not asked.
- `README.md` § Sizes, recounted last.

## Verification

Prose only, so walk-throughs from the skill text. Each step has one owning file. Before the change, none of the first three reaches the stated result.

- **Bounced card**: checks 1 and 2 are available again. A new session in the same stay with one `CHECK: change` on the thread: the next check is round 2.
- **Recusal**, at shaping and at build: no counsel is alive after the RECUSE line. § Cost, § Back and the roster cell agree. A later need reaches a new consult through § When.
- **Round 2 leaves only "drop X"**: the body shows X decided with its reason, no ask, no `waiting`, and the sweep's "Approved, unruled" row finds nothing.
- **Round 2 leaves "drop X" and one other point**: only the other is asked.
- `tests/check-refs.sh`, `tests/check-sizes.sh` and the sections `tests/scope.sh main` names pass. No added line under `skills/` holds a card link or id.

Review: adversarial, as counsel asks: rule text that binds every later shaping.

## Done when

- `counsel.md` states each of the three rules once.
- `team.md`, the record template and the docs page agree with it.
- The walk-throughs and checks above pass.

## Risks

- **Stay boundaries**: nothing records them. The round-1 fallback costs one spare check at worst.
- **A call already asked** in an earlier stay: the drop rule only withholds a new ask and does not close that one.
- **Order with other cards**:
  - Land with [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00): one branch, one fixer, one review, this card's commit first. Its sweep row takes the round count from here.
  - [Shorten what the skills make agents write on cards](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11) has uncommitted edits to `README.md` and `docs/skills/work.md`. Build on a branch, rebase after it, recount § Sizes.
  - [Cut the skill text](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14): land before its row 3 starts on `work`. Row 3 started → wait and build on its text.
  - The five script fixes in progress touch none of these files.

## Open calls

~~**Open call**: after the second check, a question counsel says to drop.~~ **ruled 2026-12-05: A, decide it in the body and do not ask.**

- **A. Decide in body** (recommended): the session records it as decided with counsel's reason and posts no ask. You read it at the Proposed gate.
- **B. Still ask**: every point left after the second check is asked, as today. Then the third rule and its docs clause leave the scope, and so does the template edit.

## Recommendation

Build, sonnet, landing with [Catch a card that was shaped but never checked](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7997c8ff-51a4-4ff2-8abd-5eafd9552e00).

## Source

Notes from both review rounds of [Define the shaper role: a roster row and its own procedure file](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c7c19e05-1171-4fec-86c4-433906feebf9).
