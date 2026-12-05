---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:46:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:46:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Done in `e1185669` on `fix-merge`: the false fail is gone, the over-count still fails, and the merge section passes, 20 of 20.**

Each new sub-case of the `retired` mode run alone, before and after the fix:

| sub-case | unchanged script | fixed |
|---|---|---|
| each adds; both replace | red, `FAILS validation` | green |
| removal against edit | green | green |
| over-count control | green | green |
| hand-moved card | green | green |
| failed read: HEAD alone, both sides, no tar | red, no line naming the side | green |

- **Found on the way** (measured): on the unchanged script, output that will not unpack ended the pass with a `tarfile.ReadError` traceback. It is now the one stderr line.
- **Mutations**, each red on its own sub-case: sides compared as a set (over-count: exit 0, wanted 1); lane kept in the key (hand-moved: exit 1); the three-way count (removal against edit: exit 1).
- **Repro from the body**: exit 0, `3 retired keys were already on it`, labels `x`, `c`, `d` once each. The existing stand-in control still exits 1.
- **Silent path**: a commit with no such board returns empty with no line, checked by hand, no case (the body).
- **Docs**: docstring, `rules.md`, `docs/scripts/merge.md`, README sizes (`rules.md` 2,285), the smoke `ok` line. The `rules.md` Principle bullet stays.
- **Suite**: `tests/smoke.sh --only merge`, `smoke: 20 passed (sections: merge)`; `check-sizes.sh` 67 rows, 0 wrong; `check-refs.sh` 0 missing. Full smoke not run; the lead's gate.
- **Accepted limit** (the body): a merge that writes twice an entry both sides hold passes the count.
