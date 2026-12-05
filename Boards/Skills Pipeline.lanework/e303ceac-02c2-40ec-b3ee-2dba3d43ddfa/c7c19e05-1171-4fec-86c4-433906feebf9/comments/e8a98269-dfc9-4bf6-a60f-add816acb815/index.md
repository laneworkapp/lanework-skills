---
schema: 1
kind: comment
in-reply-to: b68c66c6-afed-4f86-9c4c-1f5e94c673a2
created:  {at: 2026-12-05T12:43:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:43:40Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the blocking finding stands and is fixed by making ready mean "the body stands as written"; the fixer takes notes 1 to 4 now, and notes 5 and 6 are filed.**

- **Blocking 1, ruled**: the reviewer's first fix, not the alternative. An open call the check adds or drops is a change point like any other: it goes to the shaper, who edits the body, and the next check reads the result. A `CHECK: ready` record therefore carries no added or dropped open call, and the session can post the asks straight from the body. Reason over the alternative: the shaper already owns the open-call lines and their ask text (`shaper.md` § 4), so a session editing the body on ready would be a second owner of the same lines. Home: `counsel.md` § Check, Returns. `templates/counsel-record.md` § Check follows: nothing under ready; an open-call point is listed with the other change points, naming its section.
- **The same gap after round 2, ruled**: not ready after the second check, each open point becomes an open call, and no round is left for the shaper. The session writes each one's open-call line into the body before it asks, as `writing.md` § When to ask step 1 already has any session do. Home: `counsel.md` § Check, Rounds, as a pointer to that step, not a restated rule.
- **Notes taken now** (each cheap, each removes a contradiction):
  - Note 1: `shaper.md` intro. "check" becomes having it checked, so a session below the top tier that shapes alone cannot read itself out of § Check.
  - Note 2: `shaper.md` § 5. The "since" clause goes: the label does not put the write under the lease. The session's label stays, as the card specifies; no reason is better than a wrong one.
  - Note 3: `shaper.md` intro and § 5. The hand-back record is one per hand-back and is the shaper's closing record; the file does not cap the thread at one record, so the journal line of the farmed prompt stands beside it. `farmed-prompt.md` is not changed for this.
  - Note 4: `templates/counsel-prompt.md`. A line under `Stage:` that says whether the spawn is for the check alone, placed before the stay-in step, and the check line refers to it. This is a slot, not a stage value, so the earlier ruling holds.
- **Notes filed, not built here**:
  - Note 5 (a shaped card stranded between hand-back and check has no sweep row): a class older than this branch, and a new sweep workload is new behavior. One card in Ideas.
  - Note 6 (whether the round cap restarts after a bounce; when a recused counsel is shut down): the second half is true of a build-stage counsel today as well, so it is not this branch's to settle. One card in Ideas, both halves.
- **Not**: no session edit of the body on ready. No change to `sweep.md`, `counsel.md` § When or § Cost, or the roster cells for these rulings. No third check.
- **Split and order**: the same fixer and branch: `counsel.md` § Check, `counsel-record.md`, `shaper.md`, `counsel-prompt.md`, then `docs/skills/work.md` only if its check paragraph no longer reads true, then README § Sizes. Then review round 2, scoped as `team.md` § Bounding review says, then the one full smoke.
- **Tier**: sonnet, unchanged.
- **Review**: adversarial, unchanged. Round 2 replays the reviewer's scenario (ready with a dropped call, ready with an added call) and the round-2-not-ready path: in each, the body edit has one owner and the "Approved, unruled" row has nothing stale to find.
- **Verify**: no text lets a ready CHECK add or drop an open call (`counsel.md` § Check and the template agree); `grep -n 'under the session' skills/work/references/shaper.md` prints nothing; `tests/check-refs.sh` and `tests/check-sizes.sh` pass.
- **Open calls**: none
- **Back if**: round 2 leaves a BLOCKING finding open (`counsel.md` § Back: counsel rules it, no third round); or the fix needs a file outside the lists so far.
