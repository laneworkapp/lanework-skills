---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:05:10Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:05:10Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built at 37251b44 on `fix-prose`: `arming.md` now says no `fswatch` means no watch, and the card's checks pass.**

- **Decided**: the bullet text is the card's suggested text. README § Sizes moved: `references/arming.md` 1,001 to 1,014, `watch` total 2,515 to 2,528.
- **Before, at 0bdfb386**: `grep` for `sleep|poll` in `skills/watch` had 1 hit, the stale bullet. With `fswatch` off `PATH` the script printed its `needs fswatch` line, exit 2, no state file.
- **After**: the same `grep` has 0 hits. The script's message occurs byte for byte in `arming.md` (1 match).
- **Smoke**: `--only merge` 20 passed, including case 19 (no `fswatch` exits 2). `check-sizes` 67 rows, 0 wrong. `check-refs` 321 references, 0 missing.
- **Back if**: not met. No other file under `skills/` promises a fallback.
- **Pending**: the full smoke, shared with other approved fixes.
