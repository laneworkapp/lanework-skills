---
schema: 1
kind: comment
created:  {at: 2026-12-06T02:03:38Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:03:38Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: REQUEST-CHANGES.** Three blocking findings: one wrong table row that was copied into a filed Issues card, one missed result, and a Back-if that I read as fired on row 14.

- **Stance**: standard
- **Round**: 1
- **Card**: [the inventory card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371)
- **Tree**: `8197922a`, no branch; [the record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa)

**Blocking**

1. Table section G, fourth row, `"Active"` | found | 0 | 1 | no: the title run was `"\u0041ctive"` (R41), and the escape was lost. A plain `"Active"` is seen by `lint-leases.sh` and is in the set, as the first row says. [The title-matching card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4) repeats the false line as a reproduce step, and [the direction card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493) carries the same table. Fix: restore the escape in all three.
2. No row for `heal-descriptors.py` writing template bodies that name a renamed lane (`find_changes`: fill-body, replace-body, insert-actor). Run: `Proposed` retitled `Review`, customised Shaping body, `--apply` writes "moves it to Proposed" into Shaping. Acts wrongly; rows 28 to 30 do not cover it. Fix: add the row and update the counts.
3. Back-if, row 14: with `Resolved` renamed, a ticket whose dependency is closed is filed to `Blocked`, not `Frontier` (R18 against R19). [The check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/ac3f73bc-4aff-42b9-9bb0-36ffa786368b) cleared the `start-card.sh` rows because they write to the lane meant; this one does not. The record's "no renamed-name case writes to another lane" is wrong. Nothing is removed or overwritten. Fix: correct the sentence and take row 14 to counsel.

Row 66 does not fire it anew: its title drop is [already filed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) from counsel's own check.

**Notes**

1. Row 66 carries none of the three result labels, yet the record's 28 silent counts it (27 are labelled SILENT).
2. The four follow-up cards are filed but not yet linked on this card, which the done-when asks.

**Checked**: all nine items walked; both-paths and fail-before do not apply. [The walk](attachments/c64a0213-ca30-495a-97dd-7eb5c7ba9c76/blob.md).

- **Own run**: G1 to G6 print 289 lines and the 43 cases rerun with the same results, reproducing [the record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa).
- **Names**: no missed name found in `arm-pass.sh`, `resolve-ticket.sh` or `heal-descriptors.py`; the gap is blocking 2's result.
- **Not checked**: rows marked `read` outside the sample and the three scripts read whole. No smoke run: no file changed.
