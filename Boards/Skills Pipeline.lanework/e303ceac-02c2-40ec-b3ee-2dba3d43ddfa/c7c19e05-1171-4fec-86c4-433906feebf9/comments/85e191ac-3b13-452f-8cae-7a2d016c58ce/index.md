---
schema: 1
kind: comment
in-reply-to: a746c4a6-b982-48b3-871f-4f1234bea4e3
created:  {at: 2026-12-05T12:35:25Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:35:25Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: five rulings on the build at `f6159e1`: two gaps closed in the files that own them, one fixer edit confirmed, one check of the first record corrected, and `writing.md` joins the files.**

- **1. Shaper shutdown with no check**: confirmed as suggested. The shaper lives until its proposal is checked, or until its hand-back where there is no check. Home: the shaper's "lives until" cell in `team.md`, nowhere else. A top-tier session checking its own shaper's proposal counts as a check.
- **2. The shape-stage counsel is gone** (a later session, or a card bounced back to Shaping): the session spawns a new counsel for the check, top tier, the same prompt with stage shape and the check line. It reads the body against the record already on the thread and the bar, and posts the CHECK record. Home: `counsel.md` § Check, in its When line, as the fallback for "the same counsel, by name". § When stays as it is: the check is not a consult, so the "record for this stage" skip does not block it. The spawn is counted with the other consults in the final report. This is inside what was approved: the same one top-tier turn per checked proposal.
- **3. § Consult step 3, "at shaping, after § Check"**: confirmed. Without it step 3 and § Check disagree on when the asks go out, and § Check is the rule.
- **4. The Verify grep**: the first record's line was wrong as written; the tree has 44 lines with the link scheme in formats and examples, all older than this branch. The check is: no added line under `skills/` holds the link scheme or a card id of this board, and no card id appears under `skills/` at all. Measured at `f6159e1`: 0 added lines, 0 card ids, 44 older format lines.
- **5. The pasted Short form**: change it at its home; drop the override. `writing.md` § Short form is pasted into every farmed prompt and its last sentence sends the question onward only "in a lead/fixer cycle", so a farmed shaper is still told to post the ask. A second sentence elsewhere saying "this overrides the paste" leaves two texts in one prompt that disagree. The last sentence of the Short form widens to cover any farmed worker: a fixer or a shaper hands the question to its session. The shaping line in `farmed-prompt.md` keeps naming `shaper.md` and the session label and loses the override clause. `writing.md` is added to the files for that one sentence only: the card's own done-when ("No file tells a shaper to post an ask") cannot be met without it, so this is not new scope.
- **Not**: no other edit to `writing.md`. No change to `counsel.md` § When. No new no-check case. Nothing in `docs/skills/work.md` changes for rulings 1, 3, 4 and 5; for ruling 2 its Counsel paragraph says "the same counsel", which stays true as the usual case and needs at most a clause.
- **Split and order**: the same fixer, the same branch: `team.md` cell, `counsel.md` § Check, `writing.md` § Short form, `farmed-prompt.md`, then README § Sizes recounted for every file touched. Then the adversarial review over the whole diff, then the one full smoke.
- **Tier**: sonnet, unchanged.
- **Review**: adversarial, unchanged. The walk-through adds two paths: counsel recused at shaping, and a card bounced back to Shaping in a later session. Each step must now have a file that owns it.
- **Verify**:
  - `grep -n 'lead/fixer cycle' skills/work/references/writing.md` prints nothing, and the Short form names the shaper.
  - `grep -n 'overrides' skills/work/templates/farmed-prompt.md` prints nothing.
  - The check in ruling 4 still gives 0 and 0.
  - `tests/check-refs.sh` and `tests/check-sizes.sh` pass; the full `tests/smoke.sh` once, after review.
- **Open calls**: none
- **Back if**:
  - the Short form sentence cannot be widened without changing what a fixer or a session posting its own ask is told
  - the new walk-through paths find another step with no owner
  - the review asks for a change to `counsel.md` § When or to a file outside the lists and `writing.md`
