---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:58:14Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-05T16:58:14Z, by: {name: fixer, kind: agent, model: claude-opus-5-5}}
---
**Scope sample: 14 past changes, 4 go `full`, every new `ok` line inside a named section.**

`tests/scope.sh <base> <tip>` at the branch's map (today's map on older trees). ok = new `ok` lines in `tests/smoke.sh`, in = inside a named section.

| change | base | tip | printed | ok | in |
|---|---|---|---|---|---|
| fix-commitlock | bd09978d | 60f692e3 | full (smoke.sh lines 89-90, a helper) | 0 | - |
| fix-labels | 1fb3f665 | face3ebf | full (lib.sh) | 5 | 5/5 |
| fix-merge | 0bdfb386 | e1185669 | static, founding, braces, merge, label_kinds, usage_guard, signature | 1 | 1/1 |
| fix-nulltitle | 0bdfb386 | af9f0423 | 10 sections, lane_actors among them | 1 | 1/1 |
| fix-prose | 0bdfb386 | 2029bd07 | static, watch, migrate, lane_actors, label_kinds, usage_guard | 0 | - |
| fix-readers | 0bdfb386 | 0a308072 | full (lib.sh) | 18 | 18/18 |
| attach (worktree-agent) | 6395c0b3 | eda7717c | 24 sections, post_comment among them | 3 | 3/3 |
| card/import merge | 69bbe896 | c721a056 | static, label_kinds, usage_guard, signature, import | 0 | - |
| dup-title | f791fa33 | 53f5a151 | full (lib.sh) | 5 | 5/5 |
| lost-ask | c15f723f | c3757f0b | static, founding, braces, merge, label_kinds, usage_guard, signature | 0 | - |
| block-by | 997e0e47 | c15f723f | 10 sections, arm_pass and lint_leases among them | 2 | 2/2 |
| migrate-stamp | 99d141e4 | 997e0e47 | static, migrate, label_kinds, usage_guard | 0 | - |
| merge-probe | 63fdcf42 | f791fa33 | static, merge | 0 | - |
| writing.md | bb206553 | 6ca7b54c | static, watch, label_kinds, lease, signature | 0 | - |

- **Full**: 4 of 14. Today's seven: 3 full (two `lib.sh`, one helper line), as the counsel record read.
- **Map check, one section dropped** (`start_card` off `move-card.sh`'s row): exit 1, `row lacks start_card, which runs or reads it` and `..., a section of skills/work/scripts/start-card.sh, which runs it`. Raw: [drop.txt](attachments/8cca968c-f020-4fde-a7ff-2186eb3bb678/blob.txt), [sample.txt](attachments/afa70759-fe7c-4a9f-babb-021951108736/blob.txt).
