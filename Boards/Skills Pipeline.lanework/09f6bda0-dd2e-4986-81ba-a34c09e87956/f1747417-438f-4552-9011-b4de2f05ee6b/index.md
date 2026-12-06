---
schema: 1
kind: card
title: "Check for fswatch before the arming pass, not after it"
order: 30720
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T17:10:53Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:10:38Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:40:38Z
---
A watch that is going to be refused at start stops before the arming pass writes anything to a board.

## What is wrong

`skills/watch/references/arming.md` runs § Arming pass before § Monitor, and only § Monitor starts `watch-boards.sh`, where every start refusal lives. The pass's `comment` and `arm` lines answer comments and start work, so "watch not armed" can come after board writes. This holds for a missing `fswatch` and for the other refusals: usage, a bad `--skills` root, a path that is not a board, two boards with one folder name.

Repro on a throwaway board with `fswatch` off `PATH`: the script prints `watch-boards.sh: needs fswatch (brew install fswatch)` and exits 2, but nothing in `arming.md` runs it before the pass. It has no check-only run: `--check <state> <board>` is read as a state file named `--check` and exits 2 with `not a board`.

## Proposal

**`watch-boards.sh --check`** makes the start refusals and stops there.

- `--check` is the first argument, ahead of `--skills`, so the check is the Monitor's command line with one word added.
- It exits 0 right after the `fswatch` line: before `snap > "$STATE"` and `skills_check`, so no state file, no `.skills` file, no `fswatch` process.
- The refusals, their messages and exit 2 are unchanged, with one copy of each check.
- Usage line: `watch-boards.sh [--check] [--skills <skills-root>] <state-file> <board-path>...`.

**`arming.md`** gains § Check between § Boards and § Arming pass:

```markdown
## Check

Before the arming pass: the § Monitor command with `--check` as its first argument, once per Monitor to be armed (two boards with one folder name = two). Writes and watches nothing.

- Exit 0 → go on.
- Exit 2 → give the user the message; no arming pass, nothing armed. `needs fswatch` → tell them to `brew install fswatch`; arm nothing in its place.
```

The `fswatch` bullet under § Monitor shrinks to what § Check does not say: needs homebrew `fswatch`; without it the script exits 2 with `watch-boards.sh: needs fswatch (brew install fswatch)`.

Rejected: a `command -v fswatch` line in `arming.md` (covers one refusal and copies the script's check); moving § Monitor above the pass (events would arrive while the pass is still classifying).

## Files

- `skills/watch/scripts/watch-boards.sh`: the flag, the exit, the usage string, the header (usage and what `--check` does).
- `skills/watch/references/arming.md`: § Check, the bullet.
- `docs/scripts/watch.md`: the command block, a `--check` input row, the `--skills` row ("It must come first" becomes first, or right after `--check`), a `0` exit row, and the "no success exit code" row.
- `docs/skills/watch.md`: the check as a step before the catch-up pass.
- `README.md`: § Sizes for `watch` (`references/arming.md`, the total, the summary row).
- `tests/smoke.sh`: new cases in `sec_merge`; one pattern in `sec_watch`.

## Verification

New cases beside the existing no-`fswatch` case in `sec_merge`, which runs without `fswatch` installed:

| run with `--check` | after | on main |
|---|---|---|
| no `fswatch` on `PATH` | exit 2, `needs fswatch`, no state file | red: `not a board` |
| a stub `fswatch` on `PATH`, with `--skills` | exit 0, no state file, no `.skills` file, stub never run | red: exit 2 |
| a path that is not a board | exit 2, `not a board:` naming that path | red: names the state file |
| two boards with one folder name | exit 2, `share a folder name` | red: `not a board` |

- The existing usage case in `sec_watch` greps `usage: watch-boards.sh \[--skills`; the new usage line breaks that pattern, so it changes with it.
- The run without `--check` passes the existing `merge` and `watch` cases.
- `zsh -n` on the script, and one real `--check` run on a throwaway board with the result in the closing record and the output attached.
- `tests/smoke.sh --only` with the line `tests/scope.sh main` prints, README sizes included.
- § Check is read against the guide version the skills target.

## Done when

- `watch-boards.sh --check` exits 2 with the usual message for each start refusal, and 0 otherwise, writing and watching nothing.
- `arming.md` runs it before the arming pass and arms nothing on exit 2.
- Both docs pages describe the flag and the step.
- The scoped smoke run passes.

## Risks

- The check runs once per Monitor. One run over every board would refuse two boards with one folder name, which § Monitor handles by splitting them.
- `fswatch` or a board can disappear between the check and the Monitor. The Monitor still refuses as today.
- A state file in a folder that does not exist is not one of the refusals; `--check` does not catch it.
- [Answer an Add Context click on a record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ea72a215-5f34-4e63-9ad6-fc0bb67786c4) also edits `README.md` § Sizes, `docs/scripts/watch.md` (`arm-pass.sh`) and `tests/smoke.sh`, in other places. Resolve sizes by recounting.
- [The braces section is most of the full smoke run](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-cc53-4fbc-8995-81ff0d4dd858) may change what a `watch-boards.sh` change selects. Either order.

## Open calls

None.

## Recommendation

Build: a small flag plus one arming step keeps a refused watch from writing to a board; sonnet tier, standard review.

## Source

A note from the review of [arming.md promises a polling fallback without fswatch; watch-boards.sh exits 2 instead](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cd152732-dee5-4745-923d-94e95131531f).
