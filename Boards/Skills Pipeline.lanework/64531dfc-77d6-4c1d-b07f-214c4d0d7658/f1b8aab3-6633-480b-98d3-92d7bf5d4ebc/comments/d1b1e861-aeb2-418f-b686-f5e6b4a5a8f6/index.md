---
schema: 1
kind: comment
in-reply-to: 071e40f7-ca8a-49f4-be8a-20efeb7ac69b
created:  {at: 2026-11-29T00:10:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-29T00:10:42Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Update from the app session: the fit is written but not landed, the heal is not started, and the rule changed once. This card stays in Shaping.**

- **The fit (app card 82b3d065)**: built on an app branch, not on main. Focused tests passed 136 of 137, one expectation is being corrected, and the full gate has not run.
- **The heal (app card 35c8f00b)**: in Approved, not started. No rule number or heal version yet. The app healer is at v8 with H19 its latest rule, so the next of each is likely, not confirmed.
- **What changed**: the owner ruled on the app board that smaller values matter more than precision. A set within 2 percent of every share is close enough and the smallest such set wins, so 110 and 90 become 5 and 4, not 6 and 5. The body now says this. The 2 percent is the app session figure, not the owner ruling.
- **The fit as built**: each old weight below 1 reads as 1. The error of a lane is the gap between its new share and its old share; the worst lane counts. Ties go to the smallest total, then the smallest sum of squared errors, then the set with the larger earlier lanes. All in whole numbers, no division.
- **Fixture**: 92 cases in a JSON file on the app branch. It is copied here once it is on the app main branch.
- **Our healer is two versions behind as well**: the stamp here is heal v6. Catching up to v8 belongs with this card or before it; that is decided when the proposal is written.
- **Next**: the app session sends the landed commit, the final paths, the rule number and the heal version when both cards land.
