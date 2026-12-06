---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:27:27Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:27:27Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the three points are ruled as the body proposes; one claim of the first record is withdrawn; the card takes three more labels and two follow-up cards are filed**

- **Approach**:
  - **Restamps beyond the seven: out, on one card of their own.** `heal-descriptors.py` and `lanework-merge.py` are Python with their own line readers. `fm_key` cannot be shared with them, and the merge driver has its own review surface. This card stays the seven awks.
  - **A matched key takes its block lines with it: in.** This replaces the first record's line that put block handling out. The reason is new damage: once `modified :` matches, replacing the key line alone turns a stale but valid file into one that does not parse. A fix may not open that. `drop` on the match in `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh`, as the other four have it.
  - **`waiting` once in `post-ask.sh`: in.** The wider match would otherwise make two `waiting` lines reachable from one spaced key. `modified` is still replaced on every matching line.
  - **Withdrawn**: the first record said a leaked line-end rule would stop `move-card.sh` refusing a CRLF card. That was read, not run, and the run shows it still refuses. The trap stands on `lease.sh stake`, as the body's Verification has it.
  - **Labels**: the card carries `work`, `plan` and `discovery` beside `lanework`. It changes scripts in all four, and the board sheet asks for a label per skill.
  - **Follow-up cards**, both in Issues, each linked from this card's closing record:
    - the `waiting` and `claimed` tests and their readers move to the key rule together (`work`, `discovery`, `plan`, `watch`, `lanework`). It carries the reproduced case: `post-ask.sh` writes a second `waiting` below `waiting :`.
    - the Python restamps in `heal-descriptors.py` and `lanework-merge.py` (`heal`, `merge`).
- **Not**: not the missing-key addition in the three scripts. That line of the first record stands.
- **Split and order**: unchanged. One worker, after the two branches under Depends on have merged.
- **Tier**: sonnet
- **Review**: adversarial, unchanged.
- **Verify**: as the body's Verification has it, plus one case: a plain block `modified:` through `resolve-ticket.sh`, `settle-question.sh` and `claim-ticket.sh` leaves a file the validator passes. The body says the change fixes that shape, so a case holds it.
- **Open calls**: none
- **Back if**:
  - `drop` on the match changes the bytes written for a card with one-line keys
  - a third Python or shell restamp of `order` or `modified` is found
  - either branch under Depends on lands a change to a restamp awk or to `FM_KEY_AWK`
