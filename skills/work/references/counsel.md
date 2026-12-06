# Counsel

One agent per card and stage on the **top** tier (`tiers.md`). Makes the card's key calls before any work is handed off, posts them, leaves. Lets the session (lead, watch, sweep) run on a cheaper model. Holds nothing: no lease, worktree, slot, merge or move; writes no code; never mentions the human.

## When

Session below the top tier → consult before:

- shaping a card, building one, resuming a stalled one
- farming an action request (`watch/references/responding.md` § Action-calling)

No consult:

- the session is on the top tier: it makes the calls itself
- a reply, a ruling fold, a lane exit, a label, an inventory, an archive sweep, a lookup (`references/researcher.md`)
- the thread already holds a counsel record for this stage of the card

Low stakes is never the session's reason to skip: recusal is counsel's call.

## Consult

Before the stake (`lead.md` § Dispatch; a watch: `watch/references/responding.md`).

1. Spawn: Agent tool, `model` = the top tier, named `counsel-<card id8>`, prompt `templates/counsel-prompt.md`.
2. Counsel reads the card whole, the board sheet, the lane body and the repo `CLAUDE.md`. Then one of:
   - **Recuse** (§ Stakes): no board write. Reply, one line: `RECUSE: <why>; tier <t>`. The session quotes it in its START or plan record.
   - **Decide**: reads the code it needs, posts the record (`templates/counsel-record.md`) with `scripts/post-comment.sh --name counsel`, its own `--model`, no `--session`. Replies with the comment uuid and one line.
     The record holds decisions and what must be delivered, not implementation detail: a wrong detail there cascades through every worker.
3. The session acts on the record: tier, stance, split and order as written. Each open call → the session posts the ask (`writing.md` § When to ask; at shaping, after § Check); nothing is built past an open call (`sweep.md`: Approved, unruled).

## Stakes

Counsel stays in when any holds, else recuses. Doubt → stay in.

- more than one defensible approach, or the spec leaves a call open
- hard to undo or outward-facing: persisted data, a migration, deletion, a release, public text
- crosses cards or surfaces (a merge-ordering fact, `lead.md`)
- concurrency, auth or security
- the card body or board sheet asks for it

Recuse = tightly specified, one obvious way, cheap to undo.

## The record binds

- The session, the fixer and the shaper (`shaper.md`) follow it. They read it on the thread (`templates/farmed-prompt.md`).
- Depart only through counsel (§ Back) or the owner. An owner's ruling beats the record.
- Review stance: the record may raise it to adversarial, never lower a trigger in `team.md` § Review stance.

## Check

A shaped proposal is checked before the owner's gate.

- **When**: the shaper hands back (`shaper.md` § Hand back). Before any ask or move, the session sends it to the same counsel, by name; that one gone (a later session, a card back in Shaping) → spawn a new one for the check alone: top tier, `templates/counsel-prompt.md` with stage shape and its check line, the prompt saying it is for the check alone, counted as a consult. That one skips § Stakes, never recuses, posts only the CHECK record: the record on the thread binds.
- **Reads**: the body against the counsel record on the thread and the bar (the sheet's sections, else `shaper.md` § Proposal).
- **Returns**: a follow-up record, same stamp (`templates/counsel-record.md` § Check). Ready = the body stands as written. Else change, point by point; an open call to add or drop is such a point.
- **Rounds**: change → the same shaper, by name, then a second check. No third round, as for review (`team.md` § Bounding review).
  - The two-check cap counts per stay in Shaping: left and came back → round 1. A later session in the same stay continues the count from the CHECK records on the thread. Thread can't show which stay a CHECK belongs to → count from round 1.
  - Not ready after round 2 → each open point is an open call: the session writes its open-call line into the body (`writing.md` § When to ask, step 1), then asks. Except a point that only drops an open call → no ask: the session rewrites that open-call line as decided, with the reason from the CHECK record (`shaper.md` § 4).
- **No check**: counsel recused at shaping. A top-tier session consults no one: it checks its shaper's proposal itself, same bar; one it shaped itself, the owner's gate reads first.

## Back

The same agent, by name: it still holds the card. A rule, not a judgment. Go back when:

- a `Back if` line of the record fires
- the work would depart from the record, or meets something it does not cover
- Phase-2 blast radius differs from Phase-1's expected
- BLOCKING findings stay open after round 2: counsel rules, in place of a lead below the top tier (`lead.md` § Disagreements)
- the closing evidence is in doubt (`evidence.md`)

Answer = a follow-up record on the thread, same stamp. Scope or priority → still the owner.

Nothing goes back to a counsel that recused (§ Cost); stakes met later → a new consult (§ When).

## Cost

- The recuse path reads the card and the sheets, nothing else.
- Shut counsel down when its card closes (`lead.md` § Tear down).
- A shape-stage counsel stops sooner, after its last check (§ Check); the build stage spawns a new one.
- A counsel that recuses, at any stage, is done at its RECUSE reply: shut it down then.
- The final report counts consults and recusals with the other agents (`sweep.md` § Close).
