---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:29:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:29:20Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build this card and [c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1) as one change: one fixer, one branch, one review, one full smoke run, with `docs/skills/work.md` added to the files.**

- **Approach**: the fold stands, for both cards. Each file cites the other (`shaper.md` § Hand back names the proposal check, `counsel.md` § Check names `shaper.md` § Proposal), and both remove the same `team.md` placeholder row, so landing them apart leaves one side citing a section that is not there yet. Both specs are built as approved: the union of the two Files lists, nothing dropped, nothing added but the docs page. The docs page is not new scope: both bodies were shaped before `docs/` existed, and the repo `CLAUDE.md` puts a skill's behavior change and its page in the same change. `docs/skills/work.md` gains the shaper and the proposal check (the Counsel section, the sweep paragraph that mentions Shaping, the Reference table row for `shaper.md`), in the page's plain user-facing prose.
- **Not**:
  - Not a card link inside a skill file. The bodies say `shaper.md` § Hand back has the proposal "checked ([c3922ad5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/c3922ad5-34b1-4078-98b0-c493047c61a1))". In the shipped file that is `counsel.md` § Check. Nothing under `skills/` names this board or its cards.
  - Not a second home for a rule. The check's when, rounds and no-check cases live in `counsel.md` § Check only; `shaper.md` and `team.md` link it. The proposal bar lives in `shaper.md` § 3 only; `counsel.md` links it.
  - Not a roster that still says "lead" where a shaping session is meant. Once the opening line widens, the counsel row's count and spawner cells and the "Only the lead ..." line must read true for a session that shapes without fielding a build team. Keep the words `stakes and releases leases` in `team.md` and the `Lease: ` line in `farmed-prompt.md`: smoke greps both.
  - Not a new `Stage` value in `counsel-prompt.md`, and no shaper prompt template: both bodies decide this, and it holds.
  - Not `lead.md`: its tear-down line is about a build campaign and stays true. Not the `work` description in `SKILL.md`. Not `CHANGELOG.md`: its entries are written at release, which is a minor bump (new behavior).
- **Split and order**: one fixer. Order inside the branch: `shaper.md` and `counsel.md` § Check first (they cite each other), then `counsel-record.md` and `counsel-prompt.md`, then `team.md`, `sweep.md`, `farmed-prompt.md`, `SKILL.md`, then `docs/skills/work.md`, then README § Sizes last, from `wc -w`. Skill and docs changes in commits apart from any board write. [f8ccf948](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f8ccf948-b23f-4793-b212-8df98a905011) builds after this merges, on its own branch: it adds a row to the settled roster and rewrites the same § Sizes lines, so it cannot run beside this one.
- **Tier**: sonnet. Both bodies give the text section by section; no script changes.
- **Review**: adversarial, asked for here: the diff is agent-facing rule text that binds every later shaping, and a wrong line cascades. Fail-before does not apply to prose; instead the reviewer reads each new or changed line against `lanework-agent-guide v130` (stamping, the ask and `waiting`, comments, body edits) and against every file it links, hunting a restated rule or a contradiction, and walks one shaped card through the new text end to end: shaper hands back, counsel checks, a change round, the session posts the asks and moves the card. A step with no file that owns it is BLOCKING.
- **Verify**:
  - `grep -rn 'proposal reviewer' skills docs` prints nothing.
  - `grep -rn 'lanework://\|c3922ad5\|c7c19e05' skills` prints nothing.
  - No file tells a shaper to post an ask: the closing paragraph of `farmed-prompt.md` is gone, and `grep -rn -i 'shaper' skills` shows no line where the shaper posts one.
  - `tests/check-refs.sh` and `tests/check-sizes.sh` pass after every edit pass; the full `tests/smoke.sh` runs once, on the finished branch rebased on main.
  - `docs/skills/work.md` names `shaper.md` and says a shaped proposal is checked before the gate.
  - The guide read and the walk-through are recorded on this thread; this card's and the folded card's done-when lines are each ticked in the closing record.
- **Open calls**: none
- **Back if**:
  - a rule the specs place in `shaper.md` or `counsel.md` § Check turns out to have a home already and the two disagree
  - the walk-through finds a hand-off step neither body covers (who shuts the shaper down after a recusal, who checks after counsel recused)
  - `shaper.md` cannot hold its five sections without restating a linked rule
  - the build needs a file outside the two Files lists and `docs/skills/work.md`, or a script or smoke case changes
  - main's `team.md`, `counsel.md` or `farmed-prompt.md` moves before the merge
