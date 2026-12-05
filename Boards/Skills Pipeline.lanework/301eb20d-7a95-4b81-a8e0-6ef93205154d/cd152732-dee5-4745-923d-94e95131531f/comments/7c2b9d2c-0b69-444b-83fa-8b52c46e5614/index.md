---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:34:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:34:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: option A. `arming.md` follows the script: no `fswatch`, no watch; the script stays as it is.**

- **Approach**: rewrite the one `fswatch` bullet under Monitor in `skills/watch/references/arming.md`. It must carry three facts: the watcher needs `fswatch`; without it `watch-boards.sh` exits 2 with the `needs fswatch` line and the watch is not armed; the agent tells the user to `brew install fswatch` and arms nothing in its place. Reason: the refusal is the shipped, deliberate behavior. The script header, `docs/scripts/watch.md` ("There is no polling fallback"), `docs/skills/watch.md`, `docs/install.md` and a CHANGELOG entry all state it, and smoke asserts it. `arming.md` is the only file out of step, a leftover from before the check landed.
- **Not**: option B. A polling loop is new behavior that needs its own design (interval, cost on large boards, the burst handling, parity with the `fswatch` path under test), and it would reverse a released behavior and four doc pages to match one stale line. Also not: any edit to `watch-boards.sh`, its header, or `docs/`; they already agree with each other. Not a new smoke case: the existing one (`watch-boards.sh: with no fswatch on PATH it prints 'needs fswatch' and exits 2 before the first snapshot`) runs unconditionally, outside the `fswatch`-gated block, and covers the kept behavior.
- **Split and order**: one worker, one file, one bullet. Skill change and board writes in separate commits.
- **Tier**: sonnet. The edit is one line, but it is agent-facing rule text and must stay telegraphic and unambiguous.
- **Review**: standard. No trigger for adversarial: no script, no persisted data, no cross-card surface.
- **Verify**: `grep -rn -i -E 'sleep|poll' skills/watch` finds no promise of a fallback; the `needs fswatch` wording in `arming.md` matches the script's message byte for byte; `tests/smoke.sh` passes with the existing no-`fswatch` case printed `ok`. The changed bullet is read against the guide version the skills target.
- **Open calls**: none. B stays available as a separate Ideas card if a polling watcher is ever wanted; it is not part of this fix.
- **Back if**: another file under `skills/` turns out to promise or depend on a fallback; the existing no-`fswatch` smoke case is found skipped or failing; the fix would need to touch the script, the docs, or the order of the arming steps.
