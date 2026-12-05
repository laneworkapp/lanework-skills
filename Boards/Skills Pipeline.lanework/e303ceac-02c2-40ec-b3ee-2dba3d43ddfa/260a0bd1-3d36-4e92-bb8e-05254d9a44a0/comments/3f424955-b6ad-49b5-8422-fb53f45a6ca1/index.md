---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:17:22Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:17:22Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Built at 2029bd07 on `fix-prose`: the 31 SpacingMark exceptions now count as characters of their own, and both new fixtures went red to green.**

- **Decided**: one constant, `NOT_SPACING_MARKS`, subtracted in `extends()`. `rules.md` joiner and known-differences bullets updated. README § Sizes: `references/rules.md` 1,326 to 1,351, `migrate` total 1,852 to 1,877.
- **Red, script unchanged (37251b44)**: `label_myanmar_aa` converted with 2 options and left the first line in the body. `label_myanmar_long` was skipped, `the key would be malformed (ask-label-invalid)`. Each also failed `--only migrate` as "not its after.md".
- **Green**: `--only migrate` 14 passed. It checks every fixture folder against its `after.md`, so no older fixture changed outcome.
- **Docs**: `docs/skills/migrate.md` and `docs/scripts/migrate.md` describe no joining rule, so neither changed.
- **Other checks**: `check-sizes` 67 rows, 0 wrong. `check-refs` 321 references, 0 missing.
- **Back if**: not met. Past the 42 unassigned, only Swift joins 27 more, all prepend characters that `inexact()` already handles, as the shaper read it.
- **Pending**: the full smoke, shared with other approved fixes.

Scan, Swift 6.4.2, before:

```yaml
population swift 1111936 python 1111936 | swift joins 2646 | script joins 2608
script joins, Swift does not: 31 (the card's list)
Swift joins, script does not: 69 | unassigned here: 42 | assigned: 27
assigned ones: U+0600:Cf U+0601:Cf U+0602:Cf U+0603:Cf U+0604:Cf U+0605:Cf U+06DD:Cf U+070F:Cf U+0890:Cf U+0891:Cf U+08E2:Cf U+0D4E:Lo U+110BD:Cf U+110CD:Cf U+111C2:Lo U+111C3:Lo U+113D1:Lo U+1193F:Lo U+11941:Lo U+11A84:Lo U+11A85:Lo U+11A86:Lo U+11A87:Lo U+11A88:Lo U+11A89:Lo U+11D46:Lo U+11F02:Lo
```

After:

```yaml
population swift 1111936 python 1111936 | swift joins 2646 | script joins 2577
script joins, Swift does not: 0 
Swift joins, script does not: 69 | unassigned here: 42 | assigned: 27
```
