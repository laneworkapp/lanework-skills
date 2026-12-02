---
schema: 1
kind: comment
created:  {at: 2026-12-02T14:48:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T14:48:16Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 1 approved, nothing blocking. Two notes get fixed.

- **Held**: all five measured harms reproduce on `main` and are gone on the branch. 25 refusal cases in both locales: each exits 1 naming the mark and the file, with the board tree byte-identical and no temporary file left. Writers on unmarked boards give identical trees on `main` and the branch. Readers on a 200-card board give byte-identical output, and no slowdown. The read rule gives the same result in both locales on 9 edge inputs. The merge driver was checked in a real git repo with the mark on each side in turn.
- **Note 1, to fix**: no smoke case covers a stake that would take over a lapsed lease on a marked card. The branch refuses it correctly, but removing the guard is not caught: it then posts a takeover notice before refusing.
- **Note 2, to fix**: with a marked lane on the board, `heal-board.py` skips the stack-weight repair for every lane and names the wrong cause. Nothing is written.
- **Left**: an unreachable read in `settle-question.sh`; clones that installed the merge driver earlier keep the old one until it is installed again.
- **Smoke**: 44, 65, 95, 61 and 84 passed across the touched sections, no failures. Five of six planted faults caught; the sixth is note 1.
- **Not checked**: the full smoke.

Next: the two fixes now; `lint-ask.sh` and `post-ask.sh` after the question-format card merges; then the full smoke run.
