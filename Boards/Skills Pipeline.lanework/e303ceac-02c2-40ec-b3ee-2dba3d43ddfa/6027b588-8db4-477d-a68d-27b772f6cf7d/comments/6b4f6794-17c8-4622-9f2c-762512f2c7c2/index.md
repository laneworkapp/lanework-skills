---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:05:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:05:54Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Done in `50398f84` on `fix-merge`: each stub ends on its own line; the merge section passes, 20 of 20.**

Measured by hand, each stub in a throwaway copy running `merge-case.sh <dir> merge` (all three runs exit 1):

| stub | before | after |
|---|---|---|
| crash | `probe: the board validator accepted a numeric ask for (exit 1, no ask-for-invalid): its copy has no ask rules` | `probe: the board validator failed without ask-for-invalid (exit 1): it crashed or failed on something else; read its output above` |
| silent exit 0 | `... accepted a numeric ask for (exit 0, no ask-for-invalid): its copy has no ask rules` | the same line, unchanged |
| prints, exits 0 | `... accepted a numeric ask for (exit 0, no ask-for-invalid): its copy has no ask rules` | `probe: the board validator printed ask-for-invalid but exited 0: a numeric ask for fails nothing` |

- **Real validator**: `tests/smoke.sh --only merge` passes, `smoke: 20 passed (sections: merge)`.
- **No smoke case**, pass condition unchanged, as the body has it.
- **Not run**: the full smoke; the lead's gate.
