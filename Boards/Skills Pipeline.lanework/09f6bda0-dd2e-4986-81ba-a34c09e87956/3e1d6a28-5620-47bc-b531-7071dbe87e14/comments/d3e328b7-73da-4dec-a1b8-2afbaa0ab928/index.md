---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:02:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:02:22Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**Built: row 2, the `lanework` references, on `main` as `9cb63a8d`.**

`writes.md` keeps what the guide leaves out and what the scripts do. Lease and Healing are their own files. Guide restatements became section citations, and `lib.sh` internals moved to `docs/scripts/lanework.md`. No script behaviour changed.

| file | before | after |
|---|---|---|
| `writes.md` | 2,792 | 1,027 |
| `lease.md` (new) | | 770 |
| `healing.md` (new) | | 285 |
| `reading.md` | 314 | 269 |
| `format.md` | 143 | 128 |
| `SKILL.md` and references | 5,967 | 5,220 |

- **Pass after**: full smoke 657 passed on `main` with the row; `check-sizes` 70 rows, 0 wrong; `check-refs` 323, 0 missing.
- **Scenarios**: 24 of 30 with the row, 26 of 30 on its parent, run side by side. No scenario is worse by two runs of three. The failures on both are the ones in [the approval-rule Issue](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6cb61133-c6a0-4702-93ad-7bdfa417bd53).
- **Rule ledger**: the builder listed every rule in the old text with its new place, none lost, none removed as dead. I read the new `writes.md` and `healing.md` against it, not the ledger line by line.
- **Departed**:
  - Reactions: `writes.md` now says the ban is the owner's ruling and narrower than the guide, which allows them.
  - Three rules live only in the guide now: a bare `mv` reads as the owner's move, a missing `by` means the owner, the compact form.
  - `.trash/` in `format.md` reads "takes a delete's `mv` only", where it said "never written by you".
  - `watch/references/responding.md` cites `lanework/references/lease.md` for the clock guard, where it cited `companions.md`.
- **Not verified**: no scenario tests the three guide-only rules.
