---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:08:25Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T15:08:25Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: refuse the four shapes in `parse_value`, guard `title`, `rel` and `to`, and build it with the quoted-key card on one branch.**

- **Decided**: counsel's record binds. Body now holds the repro table, the refusal rules, files, cases and Done when.
- **Found wrong**: counsel's measurement says a refused title leaves the driver stopped. Run on a throwaway repo, `lanework-merge.py resolve` dies with a traceback and every later card stays unmerged. The guard is for that, not only for the loss line. The card's "reads as that single character" is also off: a top-level block scalar reads as `| a b`.
- **Evidence**: a prototype of the rules passes every existing comment-in-a-value case in `sec_merge`. Over 150,000 fuzzed values YAML reads, it refuses 2,475 that main misread and none that main read correctly. Over every tracked `.md`: 16,401 keys, 2 refused (the `{{labels}}` placeholder in two templates), 0 other differences.
- **Open call (lead or counsel, not the owner)**: YAML also refuses `@`, a backtick and `%` openers and reads `[? a]` and `{a:b}` differently from this reader. Default: not in this build, one follow-up Idea.
- **Order**: [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) lists its own anchor and text-left-over refusals and says a title raise is not caught; both change once this lands. [51892f02](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca) shares the title lines.
