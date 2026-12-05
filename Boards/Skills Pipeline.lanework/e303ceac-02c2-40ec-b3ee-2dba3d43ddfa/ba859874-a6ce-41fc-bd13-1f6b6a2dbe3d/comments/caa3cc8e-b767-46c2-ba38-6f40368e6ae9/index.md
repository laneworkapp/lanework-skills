---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:25:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:25:23Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Done in `2c8ab2e1` on `fix-merge`: the new case was red in all three modes before the fix and is green after; the merge section passes, 20 of 20.**

- **Before** (test on the unchanged script): `merge`, `rebase` and `nodriver` each fail with `ask removed: the merge comment must say the later edit removed the ask, with both stamps`; the comment read `kept the later ask (...)`.
- **After**: all three modes pass; the line reads `Comment <id8>: the later edit (2026-01-03T00:00:00Z, bob) removed the ask; the earlier ask (2026-01-02T00:00:00Z, alice) is below.`
- **Repro from the body**: report and merge comment carry the new sentence, `merge-board.sh` exit 0.
- **Unchanged**: the two existing ask assertions pass as written.
- **Suite**: `tests/smoke.sh --only merge`, `smoke: 20 passed (sections: merge)`. Full smoke not run; the lead's gate.
- **Also**: the second `OURS` line is gone; one assignment remains.
- **Docs**: none changed, as the body has it.
