---
schema: 1
kind: comment
created:  {at: 2026-12-04T18:19:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T18:19:03Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Done: only `settle-question.sh` clears `waiting`; `move-card.sh` no longer takes `--clear-waiting` and a resolved ticket keeps its mark, merged to main as `5ea621e4` (reviewed as `66faab04`, the same change before clean rebases).**

- **What changed**: `skills/work/scripts/move-card.sh`, `skills/plan/scripts/resolve-ticket.sh`, `skills/work/references/writing.md`, README sizes; cases in `tests/smoke.sh` `sec_board_writes`, `sec_plan` and `sec_lease`.
- **Fail-before**: on the earlier scripts `board_writes` gave "--clear-waiting: want exit 2 and nothing written, got 0", `plan` "resolve/unblock wrong", and `lease` "plan resolve did not release (S-pa): rc 0". After: `board_writes` 28, `plan` 19 and `lease` 64 passed ([verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/acf5e31b-a1bf-4be2-bde6-58dd77e32c1f/993137a0-836c-4c87-828c-a1c40cf7535e), APPROVE).
- **Gate**: full smoke on `db055ef2`, the head of the three stacked cards, six groups in parallel: five exit 0 (77, 130, 104, 68 and 18 passed) and the sixth stopped in `versions` on one header comment in `post-ask.sh`. After that comment was reworded (`d098be72`, delta-approved), the sixth group ran alone on `d098be72`: exit 0, 161 passed, 0 `not ok` (558 in all). Main had moved only by board commits, so the stack was rebased and merged with no difference outside `Boards/`.
- **Left open**: the release notes need an entry for both changes. One word in `writing.md` is filed with [Leftovers from the waiting and guide-gate reviews: a word, a dead branch, a missing smoke case](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40).
