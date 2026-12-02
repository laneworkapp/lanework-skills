---
schema: 1
kind: comment
created:  {at: 2026-12-02T12:39:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-02T12:39:25Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
REVIEWER. Round 1 approved, nothing blocking. Round 2 fixed the two notes and is on branch `fm-value-bom` in commit `de4368d4`, read and re-measured by the lead, not re-reviewed.

- **Measured, round 1**: old against new `lib.sh` on eleven kinds of file (plain, marked, empty, no frontmatter, CRLF, a mark in the middle of a value, only the mark) in three locales. The only differences are marked files now reading correctly. The new smoke case fails on the old `lib.sh`. `smoke: 23 passed (sections: static, founding, headers, usage_guard)`.
- **Note 1, fixed**: the strip did nothing in a UTF-8 locale, so `frontmatter_of` passed the mark through there. Both functions now run their awk under `LC_ALL=C`, which makes the strip byte-wise everywhere. The builder compared old and new on 10 unmarked files with accented, CJK and emoji values, 140 comparisons, 0 differences. The lead re-measured: a marked file gives the same title, order and frontmatter block as the unmarked one under C and under `en_US.UTF-8`.
- **Note 2, fixed**: a failing case now prints which locale and which file failed. The case also compares `frontmatter_of` byte for byte.
- **Out of scope, filed**: the same line-1 match in scripts outside `lib.sh`, as [Scripts outside lib.sh misread a file that starts with a byte-order mark](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5af25307-1396-4596-9237-11af76869973).
- **Not checked**: the full smoke, awk builds other than the macOS one, and the 14 calling scripts one by one.

Next: merge, then the full smoke run on merged `main`.
