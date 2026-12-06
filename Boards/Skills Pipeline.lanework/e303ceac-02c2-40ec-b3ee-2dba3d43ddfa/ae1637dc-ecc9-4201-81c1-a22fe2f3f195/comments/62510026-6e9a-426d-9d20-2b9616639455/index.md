---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:21:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:21:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the seven restamp awks match `order` and `modified` by the readers' key rule and nothing else changes in what they write; `resolve-ticket.sh` appends `--resolution` with every CR dropped**

- **Approach**:
  - **Scope is seven awks, not two scripts.** The same `^order:` / `^modified:` test sits in `resolve-ticket.sh`, `settle-question.sh`, `claim-ticket.sh`, `move-card.sh`, `post-ask.sh`, `label-card.sh` and `lease.sh` (`write_card`). All seven take the fix on this card: one left behind is the same split again.
  - **The defect has two shapes, and the body states one.** Confirmed by running the `resolve-ticket.sh` awk on `order : 30` and `"modified": …`: both lines come out unchanged. `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh` add nothing when no line matches, so the card moves with its old `order` and no new stamp. `move-card.sh`, `post-ask.sh`, `label-card.sh` and `lease.sh` add a line when none matched, so they leave the old spelling and write a second key beside it. The body's "What is wrong" names both.
  - **One key rule, the readers' own.** The key test in these awks is `fm_key` from `lib.sh`, shared, never a second regex written per script. The readers already moved to it, so the writers follow.
  - **What lands is the canonical line.** A matched line is replaced by `order: N` or `modified: {…}` as today. The spaced or quoted spelling is not kept.
  - **Every matching line is replaced, as today.** A file with two `order` lines ends with two equal ones. No collapse to one: first-wins and last-wins readers then agree, and a plain file is written byte for byte as before.
  - **`--resolution`**: every CR dropped, as `settle-question.sh` does for `--ruling` and `--record`. Sibling scripts, one behaviour. The header and `docs/scripts/plan.md` say so in the words `settle-question.sh` uses.
- **Not**:
  - Not `FM_KEY_AWK` spliced whole into a writer. Its first line drops the CR from every line it reads. In a writer that turns a CRLF card into an LF one, and `move-card.sh` would stop refusing a CRLF card, because its fence test would start to match. The key function is shared without the line-end rule, and the three readers keep printing what they print today.
  - Not the `waiting` and `claimed` tests in the same awks. Their readers (`waiting_comment`, `has_waiting`, `frontier.sh`, `read_claim`) still match the plain spelling only. A drop that matches wider than its reader removes a key the script never read, and in `lease.sh` that is another session's claim. Reader and drop move together, on a card of their own.
  - Not one shared restamp function in place of the seven awks. They differ in what they drop, whether they add a missing key, and how `lease.sh` lands its write. That is a refactor, not this fix.
  - Not adding a missing `order` or `modified` in the three scripts that add none, and not their handling of a `modified` written as a block. Both are real, both are other defects.
  - Not `post-ask.sh` on a CRLF card: the source card left it to its own card in Issues.
- **Split and order**: one worker, one branch. Tests first in their own commit, red. Then `lib.sh`, then the seven scripts, then headers and `docs/scripts/` rows where a sentence about the restamp or `--resolution` stops being true. Never in parallel with a card that touches `lib.sh` or one of the seven scripts: [lint-leases and arm-pass read session and name differently in a few hand-written shapes](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ec9b9ccb-26f7-4ea5-812d-2d793be70ec9) and [bc320377](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477) are the two known.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. Trigger: this record asks for it. Seven writers change, `lease.sh` among them, and the trap under Not turns a refusal into a line-end rewrite without failing any existing case.
- **Verify**:
  - Per script, red then green, on a throwaway board: a card with `order : N` and one with `"modified": …` (and `modified : …`). After the run the frontmatter holds exactly one `order` key and one `modified` key, both canonical, with the new value. `label-card.sh`, `post-ask.sh` and `lease.sh` assert `modified` alone.
  - A card with a plain and a spaced `order` line: both lines carry the new value after `move-card.sh`.
  - A CRLF card through `move-card.sh`, `claim-ticket.sh`, `label-card.sh` and `lease.sh stake`: refused as before, the file byte-identical. This is the case that fails if the line-end rule leaks into a writer.
  - Plain boards: each of the seven scripts writes the same bytes before and after, the timestamp aside. `read-board.sh`, `arm-pass.sh` and `frontier.sh` print the same.
  - `resolve-ticket.sh` with a CRLF `--resolution`: the ticket has no CR after the run.
  - The proposal names the smoke sections; `tests/scope.sh main` decides the run.
- **Open calls**: none
- **Back if**:
  - the key function cannot be shared without the line-end rule, or sharing it changes what a reader prints
  - a plain board is written or printed differently after the change
  - any script starts to rewrite a file with a CR in it
  - the app or the validator turns out to refuse a spaced or quoted `modified` key, which would make the case unreachable
  - an eighth restamp is found, or the `lease.sh` change needs more than its `modified` test
