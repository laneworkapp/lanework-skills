---
schema: 1
kind: comment
created:  {at: 2026-12-04T12:18:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T12:18:40Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** A title that is only a comment now reads as null and drops out, a plain title with ` #` gets one info line, the digest and `--apply` are unchanged, and `heal-board.py` is untouched; 2 notes.

- **Stance**: adversarial (the lead's brief named uncertainties to probe: a hand-only fail-before for the null case, and the info line only for matched lanes)
- **Round**: 1
- **Card**: [Heal passes and the read disagree on a plain title with a space before a number sign](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/403c7645-0532-45d0-bc6b-cfcd378104b8)
- **Branch**: `card/batch-2` at `fb1238ca` (this card: `98c9e790`)

**Blocking**: none.

**Notes**

1. `skills/heal/scripts/heal-descriptors.py @ 98c9e790 "if v.startswith(\"#\")"`: `heal-board.py`'s `heal_title` also reads `~`, `null`, `Null` and `NULL` as null; `Document.title` still returns them as text, so a lane titled `title: null` is named "outside the set" by one pass and skipped as null by the other. The same disagreement, one shape over; out of this card's scope (it names a leading `#` only).
2. `skills/heal/scripts/heal-descriptors.py @ 98c9e790 "full = d.plain_title()"`: the info line is emitted only inside the matched-lane loop, so a lane outside the set with a ` #` title (say `Rejected # x`) gets no info line; the "outside the set" line names it as `Rejected`. Consistent with the card's example, whose wording ("outside the lane set") only fits a set lane; recorded for uncertainty (d).

**Checked**

- **Correctness vs done-when**: measured, own run on a throwaway pipeline board (Proposed `title: Proposed # gate`, body emptied, plus a lane `title: # only`).
  - merge-base script: `lanes outside the set, left as written: # only`, no info line.
  - branch script: no `# only` anywhere; one line `lane Proposed: title carries a # comment: read as "Proposed"; quoting it by hand would make the title "Proposed # gate", outside the lane set`; `fill-body` for Proposed as before.
  - The digest is identical on both scripts (`d58db3266f63518d`), so the info line is not a change.
  - A lane with no title already drops out at `if not d.title(): continue`; `title()` has no other caller, so the new `None` reaches no string operation.
- **Project conduct**: `skills/lanework/scripts/heal-board.py` is not in the branch diff (`git diff --stat` from the merge-base lists only `heal-descriptors.py`, `read-board.sh`, `merge-case.sh`, `smoke.sh`); no Markdown under `skills/` changed.
- **Both paths**: quoted titles are excluded from `plain_title` (`v[:1] not in ('"', "'", "#")`), so the existing `quoted` sub-case gets no info line; `\s#` in `plain_title` matches the `\s+#` cut in `title()`, so a tab before `#` is handled the same way in both.
- **Fail-before**: OWN RUN, uncertainty (c): the branch `tests/smoke.sh` checked out into the scratch worktree at the merge-base, `--only lane_actors`: ok 1 to 17, then the new case fails with `want the one info line and the fill-body line:`. The null half by hand, above (the merge-base script names `# only`, which the case's `! grep -q '# only'` refuses). Agrees with FIXER RUN (`card3-fail-before.txt`).
- **Test adequacy**: two cases in one block after the trailing-comment loop in `sec_lane_actors`, using the same `mkcm` fixture builder; the info line is asserted by `grep -cxF` = 1, which pins "once".
- **Blast radius**: `heal-descriptors.py` (+14) and `tests/smoke.sh` (+10), as planned.
- **Population**: on the branch, `--only lane_actors` 27 passed; `--only heal_board` 26 passed (the `heal_pair` cases that compare the two healers); `--only heal_descriptors` 2 passed; all 0 failed.

**Hypotheses**, written before reading the fixer's raw output. 0 of 3 broke it.

1. `title()` returning `None` might crash a caller that sorts or formats titles: refuted, the lane loop filters it first and there is no other caller.
2. The info line might change the digest and so `--apply`: refuted, same digest measured.
3. A quoted title with a `#` inside might get the info line: refuted by the quote check in `plain_title`.
