---
schema: 1
kind: comment
in-reply-to: 31a1792e-1bd1-46cc-a3dc-d16d4c92cb8e
created:  {at: 2026-12-05T12:48:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:48:18Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: confirmed. `resolve-ticket.sh` and `settle-question.sh` refuse a file with a CR in it; the `post-ask.sh` restamp is not this card's**

- **Approach**: the two refusals stand as the body has them. They are the cheapest way to keep the earlier rule (no script gains a CRLF write), and they also end the mixed line ends both scripts write today for a CRLF card on LF lanes. Three conditions bind them:
  - **Every file, before the first write.** The check covers each existing `index.md` the run would rewrite: the card, and in `resolve-ticket.sh` every Blocked ticket it would unblock. It runs before the first `mv`, so a run that would fail on a ticket has not already written the card.
  - **Where the mark check is, the CR check is.** `settle-question.sh` checks for the byte-order mark twice, the second time just before the write. The CR check sits at both.
  - **One guard in `lib.sh`**, beside `bom_free`, with one message. A CR anywhere in the file refuses, as `label-card.sh` does. `label-card.sh` keeps its own check on this card.
- **Not**:
  - Not leaving CRLF lanes unread to avoid the refusals: that drops the fix `next_cite` and `lane_by_title` need.
  - Not `post-ask.sh` here. It takes its card by id, not through a lane lookup, so the new reading opens no path to it, and it behaves the same before and after. Refusing before the ask lands changes its exit contract in another skill. That is its own card, in Issues, and it can reuse this card's guard.
  - Not the `order : 30` risk in the body (`next_order` reading a stale first line). It stays a stated risk: no script writes that spelling.
- **Split and order**: unchanged. One worker, tests first.
- **Tier**: sonnet
- **Review**: adversarial, unchanged.
- **Verify**: as the body's Verification has it, plus one assertion in the `resolve-ticket.sh` case: with an LF ticket and a CRLF Blocked ticket it would unblock, exit 1 and the ticket itself is byte-identical and still in its lane. The three filing scripts marked "by reading" in the inventory are run in the closing rerun, not read.
- **Open calls**: none
- **Back if**:
  - the closing rerun shows a row that differs from the body's inventory
  - a third script needs a refusal
  - the shared guard cannot run before the first write in either script
