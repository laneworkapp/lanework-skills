---
schema: 1
kind: comment
created:  {at: 2026-12-05T15:31:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T15:31:05Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**The pilot rewrite of `skills/work/references/writing.md` is on `main` as `6ca7b54c`: 2,341 words to 1,864, every rule kept.**

- **Decided**: the ask stays "under 80 words", because `lint-ask.sh` enforces it. The Short form keeps one sentence on `--option`, since a choice left in the body posts cleanly and draws no buttons.
- **Changed**: Short form as five bullets, the ask rules as a table keyed on the `post-ask.sh` flags, START as a who-posts table.
- **Dropped**: the "167 of 618" measurement, the trial's end condition, the `lib.sh` constant names and the "one second" timing wording.
- **Evidence**: smoke green in every section across two runs, 326 cases up to the merge section and 264 from it onward. The first run stopped on a stale untracked `skills/merge/scripts/__pycache__`, removed before the second.
- **Not done**: the other files in the catalogue.
