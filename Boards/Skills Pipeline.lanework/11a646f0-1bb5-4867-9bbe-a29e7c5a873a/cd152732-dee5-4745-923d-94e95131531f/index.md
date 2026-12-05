---
schema: 1
kind: card
title: "arming.md promises a polling fallback without fswatch; watch-boards.sh exits 2 instead"
order: 12288
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T10:57:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "arming fswatch"}}
modified: {at: 2026-12-05T10:57:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "arming fswatch"}}
---
## What is wrong

`skills/watch/references/arming.md` and `skills/watch/scripts/watch-boards.sh` disagree on what happens without `fswatch`.

- `arming.md`, under the Monitor command: "Needs homebrew `fswatch`. Absent → run the same snapshot diff in a plain 2s `sleep` loop."
- `watch-boards.sh` has no such loop. Its header says it exits 2 with `watch-boards.sh: needs fswatch (brew install fswatch)`, checked before the first snapshot, and the code does exactly that (`command -v fswatch >/dev/null || { ...; exit 2 }`).

An agent that follows `arming.md` on a machine without `fswatch` is told to improvise a polling loop the skill does not ship, with none of the watcher's rules (skip own writes, the skills fingerprint, the burst handling).

## Reproduce

Run the watcher with `fswatch` off the `PATH`, on a throwaway board:

```
PATH=/usr/bin:/bin skills/watch/scripts/watch-boards.sh --skills skills /tmp/state.txt '<scratch board>'
```

Exit 2 and the `needs fswatch` line. Then read `arming.md` line 43: it promises a fallback.

## The call to make

One of:

- **A. `arming.md` follows the script** (recommended): no `fswatch` → the watch does not arm; tell the user to `brew install fswatch`. One line changes, and the docs already list `fswatch` as required for `watch`.
- **B. The script gains the fallback**: a 2s loop running the same snapshot diff when `fswatch` is absent, with a smoke case.

## Done when

- `arming.md` and the script header say the same thing, and smoke covers whichever behavior is kept (the refusal is already covered if a `watch` case runs without `fswatch`; check before adding one).
- `tests/smoke.sh` passes.
