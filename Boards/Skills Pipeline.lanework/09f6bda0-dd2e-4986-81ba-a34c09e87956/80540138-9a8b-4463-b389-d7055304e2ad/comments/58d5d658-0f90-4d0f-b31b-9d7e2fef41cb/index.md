---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:27:29Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:27:29Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a wording move with one new remedy and no refusal changed; it lands after the heal v11 card; the guide floor is one open call**

- **Approach**:
  - **The read-through is bounded.** The diff of this board's guide from v130 to v131 is the version line and one hunk, the byte-order-mark line under Hard rules. So reading every skill against v131 means reading every passage about a marked file: `grep -rniI 'byte-order\|bom' skills docs`. The body's file list comes from that grep, and it is longer than the body's now (`lint-ask.sh`, `lib.sh` line 37, `docs/scripts/work.md`, `heal.md`, `merge.md`, `migrate.md`, `docs/skills/migrate.md`).
  - **One rule for every passage.** The reason clause stops saying what the app does: `which the app and the validator refuse` becomes the validator alone, which still fails the file (`byte-order-mark`, validate v6). This stays true on a board whose app is older, and it names no guide version, which smoke forbids under `skills/`.
  - **The remedy becomes the heal.** Where a script or a reference tells the reader to save the file without the mark, it now says to heal the board (`lanework/references/writes.md` § Healing; H21 strips the mark). The `work/references/sweep.md` Marked file row changes its action the same way: heal, in place of report and wait. § Healing already covers a file the validator fails that the agent did not write, and H21 drops no fact.
  - **Behavior stays.** Every writer still refuses a marked card with the same exit code, `lint-stamps.sh` still lists it with exit 1, `migrate-asks.py` and `heal-descriptors.py` still skip it. Only message text and comments change.
  - **Stamp.** `lanework-agent-guide v131` in the repo `CLAUDE.md`. Schema stays v1. The heal stamp belongs to [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91).
  - **Fixtures.** The step in `tests/fixtures/app-writes/README.md`: scan the board history since `7242b80e`, replace a fixture only from a commit pair one clean app write apart, and add the v131 note either way.
- **Not**:
  - Not writers that write through a mark or strip it themselves. One script removes a mark, the healer; a second path would need its own parity cases.
  - Not `the app reads it` in place of `the app refuses it`. The skills run on boards whose app still refuses, and the guide owns that sentence.
  - Not the merge driver's remedy. A marked ours is found mid-merge, on a board that holds conflicts. Its reason clause changes; `save our copy without the mark and commit it, then merge again` stays unless the shaper shows on a scratch repo that a heal is safe at that point.
  - Not a new remedy for a body file the agent is about to post (`post-ask.sh`, `lint-ask.sh` on a staged file): that file is not on a board, and `write it without one` stays.
  - Not a fold into [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14), and no wait on it. Each change here replaces a clause and adds no passage, so whichever lands second rebases cheaply. A row of that card that has already cut a passage leaves nothing to reword there.
  - Not a CHANGELOG entry or a version bump here: both belong to the release. The move makes that release a minor bump.
- **Split and order**:
  1. The board's app-written v131 files (`CLAUDE.md`, `AGENTS.md`, `.schema/HEAL.md`, `.schema/bin/lanework-heal.py`) are still uncommitted on `main`, where HEAD reads guide v130. The session commits them as a board write. The body's When section is rewritten: its condition is met on disk, and this commit is what remains.
  2. [18debd69](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) lands first. This card depends on it: the new remedy is only true once `heal-board.py` strips the mark. Still unmerged when this card is approved: its branch carries both, its commits first, one full run. Merged by then: this card branches from `main`.
  3. No dependency on the other four fixes in flight. They touch the same files (`lib.sh`, `post-ask.sh`, `tests/smoke.sh`), so the build starts from `main` after them or rebases.
  4. One worker, one commit for the skills, docs, smoke and stamp. A fixture replacement, if the scan finds one, is a second commit.
- **Tier**: sonnet, for the shaper and the fixer.
- **Review**: standard. No trigger: no persisted data, no refusal added or removed.
- **Verify**:
  - `grep -rnI 'app refuses\|app and the validator refuse' skills docs` prints nothing.
  - Every `bom_refused` case in `tests/smoke.sh` passes unchanged in both locales: same exit codes, nothing written. A case that pins the old remedy text is updated to the new one, and fails before the change.
  - One new smoke case closes the loop: a marked card is refused by a writer, `heal-board.py --apply` runs, the same writer then succeeds.
  - `tests/scope.sh main` names `full` (`lib.sh`). The run prints no guide note and no heal note, with the board's v131 files on `main`.
  - `tests/check-sizes.sh` and `tests/check-refs.sh` pass.
- **Open calls**:
  - **Whether the guide floor follows the stamp.** [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) was ruled `Guide 130` under an option that read `Require the current guide`, hours before this board moved to v131. *Keep 130* (recommended): v131 adds no key or shape that a script gates on, so a floor at 131 would refuse every board last opened by a v130 app and delete no further branch. *Follow to 131*: the floor always equals the stamp, one number to remember. The answer changes one constant in row 1 of that card and no file of this one, so this card's build does not wait on it.
- **Back if**:
  - the grep finds a passage whose behavior, not wording, rests on the app refusing a marked file;
  - 18debd69 lands with H21 reaching fewer files than the writers refuse, so the heal remedy would be false somewhere;
  - the fixture scan finds an app write of a new shape;
  - the floor is ruled 131 before this card is built, or a row of 3e1d6a28 lands first in a file this card lists and removes the passage's owner file.
