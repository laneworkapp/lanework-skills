---
schema: 1
kind: card
title: "The README date list still dates the heal word counts to 2026-10-10"
order: 161792
labels: [{text: "heal", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T05:17:29Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T14:58:50Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
Drop the hand-kept measurement dates from the README's Sizes section, because `tests/check-sizes.sh` already proves every count on each smoke run and the dates are wrong for eight of nine skills.

## What is wrong

The sentence under the Sizes summary table reads: "Measured with `wc -w` on 2026-10-10 (`plan` on 2026-11-23, `import` on 2026-11-26, `lanework` and `watch` on 2026-11-28, `merge` on 2026-11-29, `migrate`, `work` and `discovery` on 2026-12-02), over the Markdown an agent reads". The card's own reading is right as far as it goes: `heal` is not in the list, so the first date covers it. But the first date is wrong for it: `heal/references/descriptors.md` last changed its word count on 2026-12-03 (commit 1782cbcf, README row refreshed in b0a458c8), and only `heal/SKILL.md` (311) still dates from before 2026-10-10.

Adding `heal` to the list would not fix the class. Comparing each skill's last commit that changed a counted file's `wc -w` against the sentence:

| skill | README says | a counted file last changed |
|---|---|---|
| `lanework` | 2026-11-28 | 2026-12-02 (`references/writes.md`) |
| `work` | 2026-12-02 | 2026-12-03 (`references/writing.md`) |
| `watch` | 2026-11-28 | 2026-12-04 (`references/arming.md`) |
| `discovery` | 2026-12-02 | 2026-12-02, correct |
| `plan` | 2026-11-23 | 2026-12-02 (`templates/board.md`) |
| `merge` | 2026-11-29 | 2026-12-03 (`references/rules.md`) |
| `migrate` | 2026-12-02 | 2026-12-03 (`SKILL.md`, `references/rules.md`) |
| `heal` | 2026-10-10 | 2026-12-03 (`references/descriptors.md`) |
| `import` | 2026-11-26 | 2026-12-03 (`references/mapping.md`) |

Nothing checks the sentence. `tests/check-sizes.sh` parses only table rows, and the smoke section `sec_label_kinds` runs it (the check sits near the end of that section), so a count that drifts fails the run while a date that drifts passes. Each README sizes commit refreshes counts and forgets the dates, so the sentence is wrong again after every skill edit. Run `tests/check-sizes.sh` on main: `check-sizes: 61 rows, 0 wrong`, with the stale sentence still in place.

## Proposal

Delete the date list and keep what the sentence says about method. Replace the sentence with one that names no date: the counts are `wc -w` over the Markdown an agent reads (`SKILL.md`, references, and the templates it fills in), `tests/check-sizes.sh` checks every row against the files on each smoke run, and scripts plus the templates only a script reads are left out as before. A reader loses nothing: a date says when a count was measured, and the check says it is true now.

Not chosen: adding `heal` and fixing the other seven dates. It repeats on the next skill edit and nothing would catch it. Not chosen: teaching `check-sizes.sh` to verify dates. Git history is the only source for a measurement date, and a count that matches `wc -w` has no age that matters.

## Files

- `README.md`: the one sentence after the Sizes summary table loses its date list and names `tests/check-sizes.sh` as the check. The exclusion wording for scripts and script-only templates stays as it is.

## Verification

- `tests/check-sizes.sh` still prints `0 wrong` (the edit touches no table row), and `tests/check-refs.sh` still reports 0 missing.
- `grep -n '2026-' README.md` returns no line from the Sizes section.
- Fail-before and pass-after do not apply to a prose change. The control is the first grep, which matches the sentence before the edit and nothing after.
- `tests/smoke.sh` is not changed. The section `sec_label_kinds` runs the same script, so a normal smoke run covers it.

## Done when

- The Sizes section names no measurement date.
- The sentence says `tests/check-sizes.sh` checks the counts, and still names what is counted and what is left out.
- `tests/check-sizes.sh` passes.

## Risks

- A reader who wanted to know how fresh the counts are loses the date. The check runs on every smoke run and release, so a count that has drifted cannot sit on main, which answers that question.
- The README holds no other date today (`grep -n '2026-' README.md` hits only this sentence), so nothing else needs the same treatment.

## Recommendation

Build: delete the date list, which cannot be kept true by hand, in preference to extending it by one skill.

## Source

A note from the review of [The heal dry run misstates where the actor sentence goes above markup](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/b0fea4ff-1464-4250-8102-a0c6806b8a68) and [heal skips a lane whose title line has a trailing comment, without saying so](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/534b76df-eb7a-45e3-90a6-029bbaaaa676).
