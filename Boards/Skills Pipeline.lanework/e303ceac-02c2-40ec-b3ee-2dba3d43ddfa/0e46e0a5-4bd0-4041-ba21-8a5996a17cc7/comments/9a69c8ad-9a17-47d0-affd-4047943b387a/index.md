---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:53:28Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:53:28Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** A repeated `--for` handle now counts once for the list gate, the `anyone` rule and both written forms, the refusal wording on the base already names the older build, and fail-before and pass-after agree with my own runs; 1 note.

- **Stance**: adversarial, set by the lead for this campaign
- **Round**: 1
- **Card**: [post-ask refusal misplaces the fault and a repeated --for handle is not removed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7)
- **Branch**: `card/for-dedupe` at `7e62cb7e`, one commit on base `db055ef2`

**Blocking**: none.

**Notes**

1. `skills/work/scripts/post-ask.sh:52 @ 7e62cb7e` "`tr 'A-Z' 'a-z')\" != anyone ] || ANY=1`": the reserved handle is recognised ignoring case but written as typed, so `--for Anyone` (and now `--for Anyone --for anyone`) writes `waiting: {for: Anyone, ...}`, `for: Anyone` in the ask key and `@Anyone` on line 1 below the gate. Measured on throwaway boards at v100, v104, v105, v130 and with no guide stamp; all validate. Not from this diff: a single `--for Anyone` took the same path on the base. The guide spells the reserved handle `anyone`, and whether the app reads `Anyone` in `for` as the reserved handle is not checked here. Writing the reserved handle lowercase would remove the question; the lead may file it.

**Checked**

- **Correctness vs done-when**: each done-when line compared against measured output on throwaway boards (raw probe output kept in the review dir).
  - Refusal names the older build: the base `db055ef2` line reads "an older build reads a waiting list as no one (this board's guide line is 100, lists from 105): ask one handle, or anyone; nothing written". That matches the body's proposed wording, keeps the `one handle, or anyone` fragment, and the numberless case goes through `lib.sh` `guide_words` ("guide has no readable version number"). The branch does not touch it.
  - A repeated handle written once on every board: `kim kim`, `kim Kim` and `Kim kim` give exit 0 and a single handle, never a list. Checked at v100, v104, v105, v130 and with no stamp: the `waiting` key; the ask key's `for` at v130 and with no stamp; line 1 `@kim` once below the gate.
  - Counts as one for the gate: `kim lee kim` and `kim lee KIM` are refused at v100 and v104 (exit 1, refusal names the older build) and write `[kim, lee]` at v105, v130 and with no stamp.
  - `anyone`: `anyone anyone` and `Anyone anyone` write one handle. `anyone kim`, `anyone kim anyone` and `kim anyone KIM` are still refused with exit 2 ("give it alone") at every guide.
  - A leading `@` is still refused with exit 2 ("no @"), before the dedupe.
  - Case-insensitive, first spelling kept: the body asks for exactly that ("compared ignoring case and keeping the first spelling"). The board guide's Mentions section matches handles case-insensitively, and `post-ask.sh`'s own `anyone` test lowercases.
  - Written shapes validate: every probe that posted passed the board validator with 0 failures. Positive control: a card given `waiting: {for: {a: 1}, since: nope, ...}` failed with 2.
- **Project conduct**: one skill commit, no board writes in it. Plain message. macOS bash 3.2 (`/bin/bash` is 3.2.57, the only bash on PATH). No "assume Y" shapes. Header comment extended in place, not appended elsewhere.
- **Both paths**: the key form (at or above the gate, and with no stamp) and the old form (below it) both measured. The old form's line-1 handle insertion takes the deduped list (one `@kim`, one `@Kim` for `Kim kim`).
- **Fail-before**: OWN RUN agreed with FIXER RUN.
  - Scratch worktree at `db055ef2` with the branch's `tests/smoke.sh`, `--only post_comment`: cases 1 to 11 ok, then it stops on the new case with "post-ask --for kim --for kim on a v100 board: want one handle written, not a list (rc 1)" and the list refusal on stderr. That is the card's observable, not a script error. The scratch file was restored to the base afterwards.
  - Pass-after in the branch worktree: 15 passed, 0 failed, over 15 cases in section `post_comment`.
  - Would it pass if the fix were wrong? No. A case-sensitive dedupe fails `kim Kim`. Keeping the last spelling, or putting the dedupe after the `anyone` test, fails `kim lee Kim` -> `[kim, lee]` and `anyone anyone`.
- **Test adequacy**: one block in `sec_post_comment`, right after the numberless-guide case, using the section's `gbd`, `mkguide` and `gl` helpers and an `ok` line like its neighbours. The three-handle refusal below the gate is not in smoke; my probe covered it (refused at v100 and v104).
- **Blast radius**: expected `post-ask.sh` and `tests/smoke.sh`, actual the same (17 insertions, 0 deletions). No Markdown under `skills/`, so no README size change.
- **Population**: 50 own probes over 5 guide states (v100, v104, v105, v130, no stamp) times 10 flag sets, plus 3 extras. Every posting probe validated with 0 failures; the control case showed the validator does fail.
- **Bash 3.2 and `set -u`**: the inner loop is guarded (`${U[@]+"${U[@]}"}`), and `FORS=("${U[@]}")` runs only after the no-`--for` exit, so `U` holds at least one handle. No unbound-variable error in any probe.

**Hypotheses**, written from the card and diff before weighing the fixer's [plan](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7) and evidence records (the thread was read with the card). 0 of 6 held.

1. An empty `U` trips `set -u` under bash 3.2: refuted. The inner loop is guarded, and the outer assignment runs only with at least one handle.
2. The `anyone`-alone test still counts the repeated list: refuted. The dedupe sits before it, and `anyone anyone` posts.
3. The dedupe lets `anyone` beside a handle through: refuted. Exit 2 at every guide, including `kim anyone KIM`.
4. The dedupe reorders or keeps the last spelling: refuted. `Kim kim` gives `Kim`, and `kim lee KIM` gives `[kim, lee]`.
5. The old form puts the handle twice on line 1: refuted. One `@kim`.
6. The new smoke case would pass with a case-sensitive dedupe: refuted. The `kim Kim` pair fails it.
