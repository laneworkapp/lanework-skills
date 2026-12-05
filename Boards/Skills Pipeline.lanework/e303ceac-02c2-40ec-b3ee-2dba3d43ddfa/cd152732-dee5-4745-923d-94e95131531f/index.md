---
schema: 1
kind: card
title: "arming.md promises a polling fallback without fswatch; watch-boards.sh exits 2 instead"
order: 202752
labels: [{text: "watch", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-05T10:57:11Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "arming fswatch"}}
modified: {at: 2026-12-05T18:17:50Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card makes `watch`'s arming rules say what the watcher does without `fswatch`: it stops, and the watch is not armed.

## What is wrong

- `skills/watch/references/arming.md`, under Monitor: "Needs homebrew `fswatch`. Absent → run the same snapshot diff in a plain 2s `sleep` loop."
- `skills/watch/scripts/watch-boards.sh` has no such loop. Its header says it exits 2 with `watch-boards.sh: needs fswatch (brew install fswatch)`, checked before the first snapshot, and the code does exactly that (`command -v fswatch >/dev/null || { ...; exit 2 }`).

An agent that follows `arming.md` on a machine without `fswatch` is told to improvise a polling loop the skill does not ship, with none of the watcher's rules (the snapshot's exclusions, the skills fingerprint, the bulk line).

Repro, from the repo root, on a machine whose `fswatch` is not in `/usr/bin` or `/bin`:

```sh
d=$(mktemp -d); mkdir "$d/w.lanework"
printf -- '---\nschema: 1\nkind: board\ntitle: w\n---\n' > "$d/w.lanework/index.md"
PATH=/usr/bin:/bin skills/watch/scripts/watch-boards.sh --skills skills "$d/state.txt" "$d/w.lanework"; echo "rc $?"
```

It prints the `needs fswatch` line, `rc 2`, and writes no state file.

## Proposal

`arming.md` follows the script. Rewrite its one `fswatch` bullet to carry three facts: the watcher needs `fswatch`; without it `watch-boards.sh` exits 2 and the watch is not armed; tell the user to install it and arm nothing in its place. Suggested text:

```markdown
- Needs homebrew `fswatch`. Absent → `watch-boards.sh` exits 2 (`watch-boards.sh: needs fswatch (brew install fswatch)`): watch not armed. Tell the user to `brew install fswatch`; arm nothing in its place.
```

Why this way:

- The refusal is the shipped, deliberate behavior: the script header, `docs/scripts/watch.md` ("There is no polling fallback"), `docs/skills/watch.md`, `docs/install.md`, a CHANGELOG entry and a smoke case all state it. `arming.md` alone is out of step.
- **Rejected: giving the script a polling fallback.** New behavior needing its own design (interval, cost on large boards, burst handling, parity under test), reversing a released behavior to match one stale line. It can be filed as its own idea.
- The order of the arming steps does not change.

## Files

- `skills/watch/references/arming.md`: the one bullet.
- `README.md`: § Sizes for `watch` (`references/arming.md`, the total and the summary row), because the word count changes and `tests/check-sizes.sh` checks it.

No change to `watch-boards.sh`, `docs/` or `tests/`.

## Verification

- `grep -rn -i -E 'sleep|poll' skills/watch` finds one hit on main, the stale bullet, and none after that promises a fallback.
- The message quoted in `arming.md` matches the script's byte for byte.
- No new smoke case: `tests/smoke.sh --only merge` already runs "watch-boards.sh: with no fswatch on PATH it prints 'needs fswatch' and exits 2 before the first snapshot", outside the `fswatch`-gated `sec_watch` block. It is red if the refusal changes, not for this prose fix.
- `tests/smoke.sh` passes with that case printed `ok`, README sizes included.
- The changed bullet is read against the guide version the skills target.

## Done when

- `arming.md` says no `fswatch` means no watch, and quotes the script's message.
- No file under `skills/watch` promises a polling fallback.
- `tests/smoke.sh` passes.

## Risks

- A person without Homebrew gets no watch at all until `fswatch` is installed. That is already true of the script.
- README § Sizes is also edited by other open work; a conflict there is resolved by recounting.

## Recommendation

Build: one stale line in agent-facing rules, sonnet tier, standard review.
