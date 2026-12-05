---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:29:39Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:29:39Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: subtract a named set of the 31 code points from the category M test, cite it to UAX #29, and cover both paths with a fixture each**

- **Approach**: keep the category M test in `extends()` and subtract one named constant holding the 31. The 31 are exactly the exception list in the SpacingMark rule of UAX #29 (Mc code points the standard keeps out of SpacingMark), so the list is a fact of the standard, not a quirk of one Swift build. The docstring and the constant's comment cite that rule. `label_len`, `joins_first` and `inexact` all go through `extends()`, so the 31 leave all three together: they then count as characters of their own, exactly, and a long label holding one is plain "no option", not doubtful. The body's Risks section is reworded to say this. Checked at counsel with a scan of every code point on Swift 6.4 against the script's rule on Python's Unicode 16 tables: the rule accepts these 31 that Swift does not join, and nothing else.
- **Not**: a frozen table of every code point Swift joins. It would make the script independent of Python's tables, but it is some hundreds of ranges for a case no real board has shown, and the old app's own tables moved with the OS, so no single table is "the old app". Not a fold-in of the reverse difference either: the same scan shows 42 code points Swift joins that Python's Unicode 16 tables leave unassigned (marks added in Unicode 17). That is table-version drift, a different cause. It goes into the known-differences bullet of `skills/migrate/references/rules.md` as one clause, and stays out of the code.
- **Split and order**: one worker. Fixtures first, shown red on the unchanged script, then the script, then `rules.md` and the docs.
- **Tier**: sonnet
- **Review**: standard. No trigger for adversarial: one predicate, no write path changes.
- **Verify**: two fixtures, each red before and green after. One for the first-label path: `A` + U+102B as a label beside B and C converts with 3 options. One for the count path: a label of 24 ASCII characters plus U+102B, which the old app counted as 25, is no option and prints no doubtful skip, and the comment converts with the other options. Every older migrate fixture keeps its outcome, `label_lead_mark`, `label_marks_long` and `label_sara_am` included. The closing comment quotes the scan rerun: no code point the script joins that Swift does not.
- **Must also land**: the joiner bullet in `rules.md` gains the exception in place (it says "a combining mark", which reads as covering these). The migrate pages under `docs/` are read against the change and updated if they describe the rule. `README.md` sizes rows follow `tests/check-sizes.sh`.
- **Open calls**: none
- **Back if**: any older migrate fixture changes outcome; the scan rerun shows a difference outside the 31 and the code points unassigned in Python's tables; the count-path fixture cannot be made red on the unchanged script; the work would reach for a full table or touch the prepend or doubtful rules.
