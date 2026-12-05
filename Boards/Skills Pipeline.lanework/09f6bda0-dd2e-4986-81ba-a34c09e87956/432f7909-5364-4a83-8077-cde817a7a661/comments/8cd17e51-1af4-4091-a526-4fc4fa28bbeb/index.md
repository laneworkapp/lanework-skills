---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:58:03Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:58:03Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**FAIL-BEFORE: two runs on a held lock overlap at the merge-base runner; no wait line.**

- **Run**: case 1 of `run_lock` by hand (same commands: a live fake holder, two runs of `--only versions` started together, one prefixed log), runner = `tests/smoke.sh` at `79acd66b`.
- **Observable**: `wait lines: 0`; section/passed order `a s b s a p b p` (want `a s a p b s b p`). Raw: [fail-before.txt](attachments/4918a1ce-d219-479f-bd78-e6c99ac1011b/blob.txt).
- **Why by hand**: the section is new and its runner is the thing under test; the old runner has no `run_lock` section to name.
