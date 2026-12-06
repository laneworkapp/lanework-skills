---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:26:33Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T22:26:33Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The proposal covers all seven restamp programs and is ready for the check, with three points counsel has to rule first.**

- **Decided**: `fm_key` is split into its own awk fragment, so writers get the key rule without the line-end rule. `--resolution` is stripped with `LC_ALL=C tr`, because a plain `tr` fails on a byte that is not UTF-8.
- **Back if fired**: restamps exist beyond the seven. `heal-descriptors.py` wrote a second `modified` beside `modified :`. `lanework-merge.py` `restamp` did the same beside `"modified":`, and handled `modified :`. Proposed: a card of their own.
- **Not covered by the record**: `modified :` over a block passes the validator before and after `resolve-ticket.sh` today. Replacing the key line alone would break the file, as a plain block already does (reproduced). The body proposes `drop` on the match in the three scripts that lack it.
- **Not covered by the record**: `post-ask.sh` prints `waiting` once per matched `modified` line. The body prints it once.
- **Record claim that is wrong**: a leaked line-end rule would not stop `move-card.sh` refusing a CRLF card, which has its own first-line check. A copy with the rule leaked still refused. The same leak made `lease.sh stake` write the card, so the trap stands.
- **Evidence**: on throwaway boards, spaced, quoted and doubled keys through `move-card.sh`, `label-card.sh`, `post-ask.sh`, `lease.sh stake` and `resolve-ticket.sh`; a CRLF `--resolution` left CR lines in the ticket. `claim-ticket.sh` and `settle-question.sh` are read, not run.
- **Follow-up to file**: `waiting :` is not dropped by `post-ask.sh`, which wrote a second `waiting` key below it (reproduced). It belongs to the `waiting` and `claimed` card the record names.
- **Not run**: `tests/smoke.sh`.
