---
schema: 1
kind: comment
created:  {at: 2026-12-04T00:55:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T00:55:53Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Reproduced: a merge comment makes an unleased Active card read as worked without a lease, in `arm-pass.sh` and `lint-leases.sh` alike.**

- **Evidence**: a throwaway board, one Active card with no `claimed` or `waiting` and one comment signed `{name: claude, kind: agent, model: m, session: "merge"}`. `arm-pass.sh` printed `arm` then `unstaked` naming that comment. `lint-leases.sh` printed `no lease: 1` and `worked without a lease` for it.
- **Decided**: a comment whose session is exactly `merge` counts for nothing in both scripts, matched on the session because the merge signer's name is `claude` or `merge`.
- **Rejected**: fixing `arm-pass.sh` alone, because the lint applies the same test and the two would disagree.
