---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:37:06Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:37:06Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPER: proposal written to the body, recommend Build after ed1f335f and e38bfe6a**

- Retitled to say author and any spelling. Both body corrections from the counsel record applied: `kind :` reads as no kind in `lib.sh` (the owner reading comes from `by :` and `"by":` through the three `by:` tests, and from `kind :` and `"kind":` in `settle-question.sh`); a quoted inner key is read by `by_read` and `by_kind` but not by the three `by:` tests or the two `kind:` matches, and `is_recap_click` takes an agent's `Recap:` as the owner's click under both `kind :` and `"kind":`.
- Approach as the record has it: `KEY_END` takes blanks before the colon, the three `by:` tests ask `lib.sh`, `is_recap_click` and `newest_ask` take the kind from `by_kind`, no second pattern.
- Order: ed1f335f, e38bfe6a, this; never beside e38bfe6a. Neither is on `main` yet, so line shapes are read again before the build.
- Left out and named in the body: the comment's time in an inner `at :`, and the claim read in `lease.sh` `read_claim`. No card is filed for either yet, because the shared-reader card 2f923020 (Shaping) may absorb them.
- Claims checked against `main`: every reader named in the record is there with the shape it says. One new pin for the build: a bare value with a spaced colon (`name: a : b`) may turn garbled once `KEY_END` takes the blank; the smoke must say which and match the app.
- Open calls: none.
