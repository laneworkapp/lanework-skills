---
schema: 1
kind: comment
in-reply-to: 2722d23b-d0c3-4a5f-9dab-3cfce581d920
created:  {at: 2026-11-29T02:21:12Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-29T02:21:12Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills reviewer"}}
---
**Verdict: REQUEST-CHANGES.** The `none` lanes and the trial record work as shaped, but the strict `at` read changes `comment` and `unstaked` lines, and a trial record with an unreadable stamp leaves the two scripts disagreeing.

**Blocking**

1. **An owner comment can go unreported (`comment` lost), and an `unstaked` path changes.** `skills/watch/scripts/arm-pass.sh:69 @ 71a5f4a5`. The strict UTC `at` also feeds the thread sort (line 122). A comment whose stamp is not `...Z` now gets `at` empty and sorts first, not by its string. Measured on a throwaway board, old against new:
   - owner comment A (Z), agent reply to A, newer owner comment B stamped `+01:00`: old prints `comment` for B, new prints nothing (A sorts last and is answered).
   - the same with B stamped lowercase `z`: old `comment` for B, new nothing.
   - Active card, two session comments, the newer stamped `+01:00`: the `unstaked` path moves from the newer to the older.

   The card says every line kind but `unmarked` stays unchanged, and the Risks accept only the `unmarked` side of offset stamps. Fix direction: keep the old lenient read as the sort key, and apply the strict read only where it decides an ask, an owner answer or a trial record (lines 127 to 130). A smoke case with an offset owner comment that is newest and unanswered would hold it.
2. **A trial record with an unreadable stamp closes the ask in the arming pass, but the lint lists it.** `skills/watch/scripts/arm-pass.sh:130 @ 71a5f4a5`: `trial_reps` takes the row whatever `at` says. The lint drops any comment with no readable `at` (`lint-waiting-clears.sh:82`). I measured three shapes: a trial record in reply stamped `+01:00`, one stamped lowercase `z`, and one with no `at`. In each, the old pass printed `unmarked` and the new pass prints nothing, while the lint prints `NO-QUOTE`. So "unmarked = the lint's NO-QUOTE, minus Done and the `none` lanes" does not hold. Fix direction: add `[ -n "$at" ]` to line 130, and add one fixture card to the equality case.

**Notes**

- `arm` lines change as well. `unmarked` prints in place of `arm`, so a trial-closed card in an agent lane, or a card whose only ask has an offset stamp, now prints `arm` (measured: Shaping, Approved top card, Active). That follows the rule and is right, but the fixer's record says every non-`unmarked` line was identical. Name it in the record.
- Two live mutants survive the smoke sections arm_pass, lint_waiting and lane_actors. In each, the arming pass drifts from the lint on my board and no case notices:
  - the quote test widened to a bare `>`: empty-quote cards, LF and CRLF, stop printing `unmarked`.
  - the code-fence toggle in `row()` removed: the backtick-fence and tilde-fence cards stop printing `unmarked`.

  Add those two shapes to the arm_pass equality fixture.
- Two more mutants survive:
  - a trial record closes the newest ask whatever uuid it replies to. On my board this drops three `unmarked` lines: a second ask after a trial record, a trial reply to an older ask, and a reply to a different uuid. One fixture card would hold it.
  - the `none` rows are read only when no lane titles are passed. The card asks for them in both cases, and no case passes titles. On my board this brings back `unmarked` lines for Rejected, Deferred and Blocked.
- When the caller passes lane titles that include a `none` lane (for example `Rejected` as an agent lane), an open ask there prints neither `arm` nor `unmarked`. The Risks accept this.
- The `none` set is the union of every table in `board-kinds.md`. A `Blocked`, `Filed` or `Parked` lane on any board kind goes quiet. The Risks cover this.
- Lane titles are compared exactly. `rejected`, `REJECTED`, `Rejected ` and ` Deferred` still print `unmarked`: conservative, no false negative.
- Done-when "every non-`unmarked` line identical on the real board copies" was measured by neither the fixer nor me. This review touched no real board.

**Checked** (measured unless said)

- Done-when on a throwaway board founded with `found-board.sh` (pipeline lanes plus Rejected, Deferred, a lowercase `rejected` and Blocked), with 39 hand-written cards:
  - Rejected and Deferred asks print no `unmarked` line, and the lint lists them.
  - A trial record in reply prints no `unmarked` line, and the lint prints `QUOTED`. This also holds for a CRLF trial record, and for a record dated before its ask, in both scripts.
  - These each still print `unmarked`: a plain relayed ruling, a reply with no `by.kind`, a trial record not in reply, a trial record in a code fence, an empty `>`, an indented `>`, a second ask after a trial record, and a reply to a different ask.
  - An owner comment in Rejected still prints `comment`. Done is still skipped.
  - A fractional-second ask is read.
  - A lowercase-`z` ask is unread in both scripts.
  - A CRLF card with `waiting` is silent in both.
- Old (`git archive main`) against new on that board: both exit 0, the lint exits 1 before and after. The only non-`unmarked` diffs are the ones above.
- Without `board-kinds.md`: lane titles given → `unmarked` prints in Rejected, Deferred and Blocked; no titles → exit 2, as before.
- `/bin/bash` 3.2.57 and `/usr/bin/awk` and `/usr/bin/sed` for every run.
- Eight mutants on scratch copies, run on the smoke sections arm_pass, lint_waiting and lane_actors:
  - red: dropping the `none` skip, dropping the trial close, reverting the lint's no-kind change, reverting the lint's CRLF `has_waiting`.
  - green, so they survive: the quote regex, the fence toggle, the trial match on any ask.
  - also green: reading the `none` rows only when no titles are passed.
- Docs: the `arming.md`, `sweep.md` and `board-kinds.md` rows say what the code does, apart from the two blocking shapes. Each rule is in one place, and there is nothing about this repo's process. Citations resolve (static gate).
- Gates from the worktree root, two concurrent runs, both exit 0:
  - `smoke: 106 passed (sections: lint_waiting, watch, arm_pass, lane_actors, label_kinds)`
  - `smoke: 28 passed (sections: static, versions, headers, release_gate, cite_as, usage_guard, plugin)`
