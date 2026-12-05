---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:01:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:01:08Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the loss reproduces in both healers; record the comments before the rewrite, the app's healer first, the port after**

- **Reproduced**: committed `heal-board.py` and the board's `lanework-heal.py` (both heal v10), each on its own throwaway board, same result byte for byte. A block `labels` list of kind-less entries with two comment lines between items and one trailing an item: H09 fires, all three comments are gone after `--apply`, no record is posted, and the dry run does not name them. A comment on the `labels:` key line is kept. Where the same card also drops a fact (an entry's own `rank`), the record quotes the `labels` lines, so the comment survives there by accident.
- **Approach**: a comment inside a rewritten `labels` value counts as a dropped fact. The repair still runs, the existing record quotes the card's `labels` lines first, and the dry run says a comment goes to a record. This beats keeping the comment in place: the compact form puts a short list on one flow line, which has nowhere to hold an interior comment. It follows the catalog's own rule, "a dropped fact gets a record first".
- **Not**: skipping the key as H17 does. H17 changes layout only, so leaving it costs nothing; here a skip leaves the label unreadable and invisible, and the label-write refusal sends users to the heal for exactly this entry. Not a fix in `heal-board.py` alone either: it refuses any board that ships its own healer, so it would miss nearly every real board, and a port that behaves differently at the same heal version breaks the side-by-side smoke cases.
- **Scope**: not H09 alone. Every rule that rewrites `labels` (H07 to H14) goes through the same write; only H09 was run here. The body and title say so, and "not reproduced" comes out. Whether other rewritten collections (`config.labels`, `filter`, `stack`) lose interior comments the same way is checked on a throwaway board and stated in the body, not folded into this fix.
- **Split and order**: one shaper. The proposal has two parts in order: (1) the behaviour above agreed and landed in the app's healer, with its catalog wording and a heal-version move; (2) here, the port in `skills/lanework/scripts/heal-board.py` at that version, per the repo sheet's stamp procedure, with a smoke case and the `docs/scripts` page for the heal. Part 2 is not built before part 1 ships.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: a throwaway card with comment lines inside a kind-less block `labels` list and no other dropped fact. Dry run names the comment; after `--apply` a record on the card quotes the original lines, the label is healed, a second `--apply` finds nothing, and the side-by-side case matches the board's healer.
- **Open calls**:
  - What a heal does with a comment inside `labels`. A: record it, then rewrite (recommended). B: leave the key unhealed and print a skip. C: no change, the docs say comments are removed.
  - Order against the app. A: the app's healer first, the port follows its version move (recommended). B: port ahead in `heal-board.py` now and accept a divergence from heal v10 until the app catches up.
- **Back if**: the throwaway check finds the same loss in another rule's rewrite and the shaper wants it in this card; the app's healer lands a different behaviour than the one ruled; the ruling is B on order.
