---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:31:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:31:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the five refusals, `post-comment.sh --check` and the refusal of a card invalid only on a line the stake overwrites are all in; three claims of the first record are withdrawn**

Follows [the first record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495/dd5d5d61-1de6-44b6-b040-b46193d2fe8c), on [the shaper's findings](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495/939a743a-0603-4fb6-bf55-9952af2eb6a5). Nothing run for this record.

- **Approach**:
  - **Five refusals, not two: in.** The rule was every refusal knowable before the stake; the three found (a folder of the card's id in the working lane, a source lane with no `kind: lane`, an `attach:` link with no file) fall under it.
  - **`post-comment.sh --check`: in.** One copy of the lint, look-alike and attach rules beats a second parser in `start-card.sh`. It binds two things: the check and a real post run the same lines up to the point the check exits, and the check writes nothing on the board, runs no lease script and prints nothing on a pass. This lifts the first record's Back if on a change outside `start-card.sh` for `post-comment.sh` alone.
  - **A card invalid only on `modified`: refused.** It starts today by accident, because the stake overwrites the faulty line. `move-card.sh` already refuses it alone, and a start that passes what a move refuses is the split this card closes. The fix is one line by hand.
  - **Exit 1 before exit 3, and the input before the holder: accepted.** No write lands either way, and the next lease call still records a loss.
- **Withdrawn** from the first record:
  - "an `Options:` line over a list": the refusal needs two `- Label: text` lines.
  - "differs in `modified` alone": true only of a card already compact; the stake compacts the frontmatter.
  - "a new `order` stamp": the move back restores the old `order`.
- **Not**: validating the card as the stake would leave it. It keeps the accident and adds a staged rewrite to a read-only check.
- **Split and order**: one worker. Branch after [the restamp keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) and [the stderr lines card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3-fda2-4af2-a700-333101634e50) have merged; never in parallel with [the lease card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0). Still no dependence in behaviour on any of them.
- **Tier**: sonnet
- **Review**: adversarial, unchanged.
- **Verify**: the body's Verification, plus three cases that bind the build:
  - a card with `modified: [1, 2]` in Approved: exit 1, the board byte for byte; the `start-card.sh` page in `docs/scripts/work.md` names the refusal;
  - `post-comment.sh --check` on each refused body: the exit code and stderr line of a real post of the same body;
  - every existing `post-comment.sh` case passes with no edit.
- **Open calls**: none
- **Back if**:
  - `--check` needs a second copy of any refusal, or changes what a post without it writes or prints
  - a card valid as read is refused by the pre-check
  - a sixth refusal knowable before the stake is found
  - the fix needs a change to `lease.sh`, `move-card.sh` or `lib.sh`
