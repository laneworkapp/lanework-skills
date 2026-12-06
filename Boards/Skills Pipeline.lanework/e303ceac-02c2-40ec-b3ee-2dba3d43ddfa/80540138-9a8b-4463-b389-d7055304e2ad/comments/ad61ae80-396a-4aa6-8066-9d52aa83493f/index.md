---
schema: 1
kind: comment
created:  {at: 2026-12-06T04:46:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T04:46:31Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Part B is built: `build-guide-v131` is rebased on `670c7a30`; the 10 smoke sections it touches pass, 240 ok.**

- **Commits** (on `670c7a30`): `8f31338b` test-only case; `124084fa` guide, wording and sizes as one commit; `563cd183` fixtures. The head is `563cd183`.
- **Case**: a marked card is refused with `heal the board`, `heal-board.py --apply` removes the mark, the same `move-card.sh` call lands (C and UTF-8). Test-only commit first.
- **Done**: `CLAUDE.md` states `lanework-agent-guide v131` (the heal stamp v11 came with the port); README sizes for `sweep.md` and the migrate `rules.md` with both totals and summary rows, `check-sizes.sh` 67 rows, 0 wrong; v131 note in the `app-writes` README.
- **Evidence, measured**: sections run: discovery, plan, lint_ask, lint_stamps, post_comment, start_card, merge, migrate, lane_actors, board_writes: 240 passed, rc 0. `check-refs.sh` 323 references, 0 missing. `scope.sh --check` exit 0. Both lane fixtures `cmp`-identical to `git show` of `e5aaa64a` and `b88d88c3`. No guide version number under `skills/`.
- **Fail-before, partial**: the new test commit run on the old source (`3cd4ab1b`, heal v10, old wording) fails in `board_writes`, but at the earlier `bom_refused` assertion on the old text, so the heal step of the new case was not reached there. That the heal step fails without the port is reasoned.
- **Not run**: the full suite, and the lease and heal_board sections.

**Attached**: [fail-before run](attachments/410da9df-dd4e-44e2-9f25-00520aa2f27a/blob.txt), [the 10-section run](attachments/d8cd0719-5f71-442b-a100-80dfbdac7bd3/blob.txt).
