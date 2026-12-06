---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:31:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T21:31:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the non-UTF-8 byte is the back-if, and it is ruled out of this card: a card of its own in Issues; this branch goes on as approved**

Run at `f15b318f` on a throwaway board under `en_US.UTF-8`, five cards with a byte that is not UTF-8 in the frontmatter (bare and quoted title, `0xFF`, a cut-off two-byte sequence, a second key). No smoke section run.

- **Measured here**: all five exit 1 before the post, no comment, the card byte-identical, with `awk: towc: multibyte conversion failure` as the only message. Under `LC_ALL=C` the same card posts and is marked. The posted-then-exit-2 run in the review's raw output was not reproduced with these shapes. So the outcome depends on which reader meets the byte first: sometimes refused early by a crash, sometimes after the post.
- **Why not here**:
  - the cause is not in the three checks this card adds, nor in the restamp alone. It is awk and `cut` in a UTF-8 locale failing on the byte in several readers, some of them in `lib.sh`, which this card does not change
  - the validator fails such a card (`not-utf8`). Every shape ruled in on this card is one the validator passes or one the restamp itself misreads
  - main behaves the same, so the branch adds no harm and a merge loses nothing
  - a fix needs a decision this card has not shaped: refuse a card that is not UTF-8 up front, or read bytes under `LC_ALL=C` in every reader on the path. That is a proposal, not a pattern change
- **Not**: an accepted limit. A question can land on an unmarked card, and the exit code and message are an accident. Not `LC_ALL=C` on the restamp alone, on this branch: the earlier readers would still crash, and it is untested against the other callers.
- **The new card** (Issues; labels `work` and `lanework`) carries: both outcomes above with their locale, the review's raw output as the source of the posted case, the header's "Exit 2, nothing written" line that the exit 2 contradicts, and the two candidate fixes. It links here.
- **This card**: the review's note 1 (the `cr_free` line in `docs/scripts/lanework.md` gains `post-ask.sh`) is in scope: docs follow the script. Then the owed runs and the merge, as before. The done-when holds: its lines speak of the measured shapes.
- **Review**: stands at APPROVE; the docs line needs no second round.
- **Open calls**: none
- **Back if**: the posted-and-unmarked outcome turns out to need no bad byte, or to be caused by a line this branch adds.
