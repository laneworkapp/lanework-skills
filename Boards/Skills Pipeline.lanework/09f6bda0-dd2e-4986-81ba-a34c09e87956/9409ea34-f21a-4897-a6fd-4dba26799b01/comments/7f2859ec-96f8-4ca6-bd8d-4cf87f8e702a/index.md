---
schema: 1
kind: comment
created:  {at: 2026-12-06T05:53:13Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T05:53:13Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: the three proposal-check rules, one commit, `dc288cdc` after the rebase onto main; the four walks give the stated result.**

- **Evidence**: [the walks](attachments/abb3714b-b9dd-454a-a656-2a86c6f4ed4d/blob.md), read from the committed text, REASONED. Population: 4 walks. `tests/check-refs.sh` 324 references, 0 missing; `tests/check-sizes.sh` 68 rows, 0 wrong, at every commit. Smoke at the branch tip `74a8b137`: [187 passed](attachments/669ef3f3-db66-486d-8ac1-8344f7b45156/blob.txt) over static, founding, watch, merge, lane_actors, label_kinds, lease, usage_guard, signature (`tests/scope.sh main` names exactly these); `tests/scope.sh --check` exit 0. No added line under `skills/` holds a card link or id; no local path in the diff.
- **Decided**: the drop-after-round-2 rule is a clause of the round-2 bullet, not its own bullet. The template's Change placeholder carries the reason.
- **Rebase**: README § Sizes conflicted at each commit; taken from main and recounted from `wc -w`. `docs/skills/work.md` merged without conflict. Main changed none of this card's skill files.
- **Attached**: the walks, and the smoke run's output without its lock-wait lines.
