---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:32:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:32:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: one sweep row for every card stranded in Shaping at the bar, read from the thread; prose only, no marker, no script.**

- **Approach**: widen the class, not the title. A session can end after the hand-back, after a `CHECK: change`, after `CHECK: ready` with asks unposted, or after the ruling with the move unmade. All four leave a card at the bar with no live lease, and "Shaping to advance" (below the bar) skips each. One row in `sweep.md` § Inventory catches them all: Shaping, at the bar, no live lease → resume at the first hand-off step the thread does not show, in the order `shaper.md` § 5 gives (check, asks, move). The check itself needs no new rule: `counsel.md` § Check, When already has a later session spawn a counsel for the check alone; the row only routes there. Checked = a `CHECK: ready` newer than the newest hand-back record; the no-check cases stay in `counsel.md` § Check and are cited, not restated. Extend the existing Shaping row or add one beside it, whichever is fewer words (entries replace).
- **Not**:
  - No frontmatter key or thread marker saying a check is owed: a second source of truth that the same dead session would also fail to clear. The thread already holds the fact.
  - No new lint script. `lint-leases.sh` already prints the lapsed claim such a session leaves, and "at the bar" is a reading, not a grep.
  - No edit to `counsel.md`, `shaper.md`, `team.md` or the templates. The round cap after a bounce and a recused counsel's lifetime belong to [9409ea34](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01).
  - Not the reviewer's wording alone ("or shaped and not yet checked"): it leaves checked-but-unmoved and ruled-but-unmoved cards stranded.
- **Must hold** (the shaper words them; these are the deliverable):
  - A live lease → the row does not fire. The window between hand-back and check is normal inside a running session.
  - A card the owner bounced or touched after its last check is below the bar again: it is reshaped, never moved back through the gate on an old `CHECK: ready`.
  - An open ask with `waiting` set → report, no move, no second ask.
  - A `CHECK: change` with no later hand-back → back to a shaper, then a check. Its round count: as [9409ea34](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01) rules, else the natural reading (a new hand-back starts at round 1); say which in the body.
- **Files**: `skills/work/references/sweep.md` (the row); `docs/skills/work.md` (the sweep sentence and § Shaping); `README.md` § Sizes. No script, so no smoke case.
- **Split and order**: one worker.
  - Independent of the five fixes in worktrees ([18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69), [87be3b6d](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/87be3b6d), [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc), [a02ebda3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a02ebda3), [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9)): none touches these files.
  - Main's uncommitted edits (`work/SKILL.md`, `fixer.md`, `writing.md`, `pipeline-lanes.md`, `docs/skills/work.md`, `tests/scope.sh`, `templates/result-record.md`) are [c56370a3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c56370a3-1aac-4d81-984f-aa8136d40d11)'s. The shaper reads claims against committed main (`git show HEAD:<path>`), not the working tree. The build runs in a worktree and rebases after that card lands: `docs/skills/work.md` and README § Sizes are the two shared files.
  - [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) row 3 rewrites `work/references/` and sends each duplicated rule to its owner file. So this row is written in the pilot style, cites `counsel.md` § Check and `shaper.md` § 5 and restates neither, and lands before row 3 where it can (row 3 then rewrites one more row, already in style). If row 3 lands first, this card rebases onto the new `sweep.md`; the proposal names the row by its label, never by position. The stranded card is a good candidate for that card's scenario set (row 0); not required here.
  - [80540138](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138) (guide v131) is order-neutral.
- **Tier**: sonnet, shaping and build.
- **Review**: standard. Adversarial only if the build edits a file outside the three.
- **Verify**: a walk-through from the skill text alone, one per stranding (hand-back with no check; change with no round; ready with asks unposted; ruled and unmoved; ready, no open calls, unmoved), each reaching its next step with one owner; and three that must not fire (live lease; owner bounce after a ready check; open ask waiting). The bounce case is the one that fails if this is done wrong: a sweep would push a bounced card back to Proposed. Then `tests/check-refs.sh`, `tests/check-sizes.sh` and the sections `tests/scope.sh main` names.
- **Open calls**: none
- **Back if**: "checked" or "bounced" cannot be told from the thread and stamps without a new key or record; the row needs text in `counsel.md` or `shaper.md` to hold; [9409ea34](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/9409ea34-f21a-4897-a6fd-4dba26799b01) is ruled first and changes the change-round case.
