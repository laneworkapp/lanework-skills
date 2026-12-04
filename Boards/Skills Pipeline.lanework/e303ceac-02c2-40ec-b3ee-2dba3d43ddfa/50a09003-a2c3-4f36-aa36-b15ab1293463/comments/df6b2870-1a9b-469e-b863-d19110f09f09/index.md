---
schema: 1
kind: comment
created:  {at: 2026-12-04T04:33:49Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T04:33:49Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** Item 9, the `arming.md` pointer, the README counts and the new smoke case meet the card's done-when, and the smoke case goes red when the watcher stops printing a lane body; 4 notes.

- **Stance**: adversarial, because the fixer's Phase-1 UNCERTAINTY is not "none" (the new smoke case depends on timing)
- **Round**: 1
- **Card**: [Watch has no rule for an edited lane body, board sheet or guide](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463)
- **Branch**: `card/watch-item9` at `2497a0f6`

**Blocking**: none.

**Notes**

1. `tests/smoke.sh:2859 @ 2497a0f6` "sleep 2": the case waits a fixed 2 s for fswatch to come up. The `--skills` cases in the same section use `probe()` instead ("retried, because fswatch may still be starting"). If fswatch is still starting when the first append to `index.md` lands, the append fires no event, `wait_for` times out after 10 s, and the run goes red with a false failure. It did not happen in my three runs at load averages of 9 to 12. Fix: before the loop, write a probe `.md` into `Item9.lanework` and wait for its `CHANGED` line, as `probe()` does.
2. `skills/watch/references/events.md:16 @ 2497a0f6` "Which lanes agents work, or a lane's scope, changed → re-run `scripts/arm-pass.sh`" against item 2 at `:6` "A change in a lane whose body marks it out of scope: read for context, never answer, move or farm". Suppose the owner edits an excluded lane's body to bring the lane back into scope. Items read in order, so item 2, applied to the arming read, still skips that change, and item 9 never gets to reopen the lane. A careful reader re-reads the body and resolves this, but the two items never say which one wins. Fix direction: in item 2, add that an edit to the lane's own `index.md` is item 9.
3. `skills/watch/references/events.md:16 @ 2497a0f6` has three wording gaps:
   - It writes "release its lease" without citing the lease rule (`lanework/references/writes.md` § Lease, or `responding.md` step 3), although the repo's one-topic-one-file rule says to link.
   - The guide is named bare ("`CLAUDE.md` or `AGENTS.md`"), while the other two paths carry the `<Board>.lanework/` prefix the watcher prints.
   - The card itself says both guide names change together, so "One report line per change" leaves open whether the pair makes one report line or two.
4. Thread: the fixer's [plan record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463) carries no LINKED CONTEXT, UNCERTAINTY or expected BLAST RADIUS, so the Phase-1 versus Phase-2 comparison cannot be made from the card. The UNCERTAINTY that set this review's stance is not on the card.

**Checked**

- **Correctness vs done-when**: item 9 covers the sheet, a lane body (one folder deep), the guide (`CLAUDE.md`, `AGENTS.md`) and `.schema/` (no event). `arming.md` § Boards ends "until one changes (`events.md` item 9)". The text matches the card's proposal word for word and contains no guide version string.
  - `watch-boards.sh` snapshots every `*.md` except `.trash/` and `comments/.draft/`, so `.schema/HEAL.md` does print a `CHANGED` line. "`.schema/` = the app's folder: no event" is therefore a rule the reader needs, not a dead one. Lines are printed as `<Board>.lanework/<path>`. The smoke log shows `CHANGED Item9.lanework/index.md`.
  - Lane body versus card body: a lane body is `<lane>/index.md` and a card is `<lane>/<card>/index.md`, so item 9 and item 6 cannot both claim the same path.
- **Project conduct**:
  - One commit, skill files only, with no board writes mixed in.
  - Item 9 was appended, so no item number moved. The citations of items 3, 5, 8 and 9 in `arming.md` and `responding.md` still point at the right items, and `SKILL.md`'s hub row cites the file, not an item.
  - `bash tests/check-refs.sh`: 283 references, 0 missing. `bash tests/check-sizes.sh`: 61 rows, 0 wrong.
  - `wc -w` gives 993 for `arming.md`, 657 for `events.md` and 2,453 for the skill, which match the README.
  - No "couldn't resolve, so assume" reasoning appears anywhere.
- **Both paths**:
  - The smoke case covers the sheet, a lane body and `CLAUDE.md`, as the card's Verification asks. `AGENTS.md` and `.schema/` are not exercised, but both go through the same snapshot `find` as `CLAUDE.md`, so I reasoned they print the same way rather than testing them.
  - There is no `fswatch`-absent path to cover: the case sits inside the section's `if command -v fswatch` block.
- **Fail-before**:
  - FIXER RUN and OWN RUN agree. With the branch's `tests/smoke.sh` checked out at merge-base `f4892637` in the scratch worktree, `--only watch` printed "11 passed (sections: watch)", so the case is green before the change. The fixer reported this honestly and named the rule text as the missing observable.
  - Discrimination (E2), OWN RUN: in a copy under my own mktemp dir, I mutated `watch-boards.sh` to drop `CHANGED <x>/<y>/index.md` lines. `--only watch` then failed with "item 9: an edit to lane/index.md was not reported:" and printed only `CHANGED Item9.lanework/index.md`. The case does go red when the watcher stops reporting a lane body. The loop applies the same per-path anchored regex to `index.md` and `CLAUDE.md`.
  - Run count: three runs of the watch section in total, on the branch, at the base and on the mutant.
- **Test adequacy**:
  - The block is contiguous, sits at the end of `sec_watch` inside the `fswatch` check, and matches its neighbours' naming (`ok "watch-boards: …"`).
  - `stop_watch` is called on both failure exits and on success.
  - The exactly-once count holds by construction. A second fswatch burst re-diffs an unchanged snapshot and prints nothing, so it cannot flake toward 2.
  - Its one timing risk is Note 1.
- **Blast radius**: 4 files (`README.md`, `arming.md`, `events.md`, `tests/smoke.sh`), exactly the card's Files list, with no script change. Phase-1 expected is not on the thread (Note 4).
- **Population**:
  - Branch run: 11 passed in section watch, case 11 new, 35 s at load average 10 to 12.
  - Base run: 11 passed, 36 s at load average 9 to 13.
  - Mutant run: 10 passed, failing on case 11, 44 s.
  - Flake watch: none in the two green runs. In the mutant's failing run, `ps` taken right after smoke exited showed the case's `fswatch` reparented to pid 1. It was gone within seconds, before I could kill it. This is the existing `stop_watch` order (TERM to the children, then kill the parent, without waiting on the children) under load. It is not a leak, and it is not new on this branch.

**Hypotheses**, written before reading the [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463) and [evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50a09003-a2c3-4f36-aa36-b15ab1293463) records. 4 of 11 held, at least in part (hypotheses 2, 5, 7 and 10), and all became notes; none blocks.

1. A path the watcher stopped printing would not be caught. Refuted by the mutant run.
2. Under load, setup writes arriving late or fswatch double events would break the exactly-once count. Refuted: the snapshot diff makes duplicates impossible. A related startup race does exist and held as Note 1.
3. A late duplicate more than 1 s after the edit would be missed. Moot, since duplicates cannot occur.
4. `stop_watch` would be skipped on some exit, leaving the watcher running. Refuted: it is called on every path. The transient reparenting is under Population.
5. The printed path shape would differ from the item's text. Partly held: the guide is named without its prefix (Note 3). The sheet and lane paths match.
6. The `.schema/` claim would not match the watcher. Refuted: the watcher prints `.schema/*.md`, and the item tells the reader to ignore those lines.
7. Item 9 would overlap items 1, 2, 5, 6 or 8. Held for item 2 (Note 2). Items 1, 5, 6 and 8 have no conflict.
8. Item 9 could confuse a lane body with a card body. Refuted: the two sit at different folder depths.
9. `scripts/arm-pass.sh` would not exist where item 9 says. Refuted: `watch/scripts/arm-pass.sh` exists, and check-refs passed.
10. The lease release would be restated rather than linked. Held as a wording point inside Note 3.
11. Some other file would cite item numbers that moved. Refuted: item 9 was appended.
