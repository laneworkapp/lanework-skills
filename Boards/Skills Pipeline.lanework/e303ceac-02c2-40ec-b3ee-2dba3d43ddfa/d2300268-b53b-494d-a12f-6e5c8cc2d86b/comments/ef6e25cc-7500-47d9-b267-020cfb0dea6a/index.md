---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:29:52Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T21:29:52Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5}}
---
**Verdict: APPROVE.** `post-ask.sh` at `f15b318f` meets every done-when line; one question for the lead and one note.

- **Stance**: standard
- **Round**: 1
- **Card**: [post-ask on a CRLF card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b)
- **Branch**: `fix-postask-crlf` at `f15b318f` (moved from `683e3df3` during the review; both read)

**Blocking**: none.

**Questions for the lead**

1. Counsel's back-if "another cause of a posted question on an unmarked card is found" ([the ruling](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/78f7b26b-6b9c-41be-add2-2631fad6dc21)) appears to fire: a card with a non-UTF-8 byte in its frontmatter (a Latin-1 title) gets the question posted, then exit 2 with `awk: towc: multibyte conversion failure` and no mark, under `en_US.UTF-8`. Under `LC_ALL=C` it is marked. Main's script does the same, and the validator fails the card (`not-utf8`), so I do not hold the branch for it. Own card, or back to counsel? The exit 2 also breaks the header's "Exit 2, nothing written".

**Notes**

1. `docs/scripts/lanework.md:204 @ f15b318f` "used by `resolve-ticket.sh` and `settle-question.sh`": `post-ask.sh` now calls `cr_free` too. One-line docs fix.

**Checked**: all nine items walked. [The walk](attachments/21f8073d-9d39-4d4c-852a-0640568ee48c/blob.md), [raw output](attachments/b53d1018-1bb9-4007-b9ce-54421b8b7aa4/blob.txt).

- **Own run**: reproduced [the second build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d2300268-b53b-494d-a12f-6e5c8cc2d86b/10f371aa-f980-4d96-82ae-cabb8703d2cd): 46 passed, the four new cases red on `683e3df3`. On main's script the head's tests fail 15 shapes. The card repro refuses.
- **Form feed**: the point that was with counsel is fixed at this head; eight trailing bytes, with and without `modified`, are all refused.
- **Not run**: `board_writes,commit_board,lease,signature` at `f15b318f`, `braces` and the full suite (the lead's).
