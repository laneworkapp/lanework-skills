---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:09:54Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "01FdLtFSJuw6eAb8BWKt5HYi"}}
modified: {at: 2026-12-06T06:09:54Z, by: {name: reviewer, kind: agent, model: claude-sonnet-5-5, session: "01FdLtFSJuw6eAb8BWKt5HYi"}}
---
**Verdict: REQUEST-CHANGES.** The three edits and the smoke pin are right; one blocking finding, the card's literal "no `has no guide file` is left" check still matches two lines.

- **Stance**: standard
- **Round**: 1
- **Card**: [Leftovers from the waiting and guide-gate reviews](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40)
- **Branch**: `build-guide-leftovers` at `7de1cfe0`

**Blocking**

1. `docs/scripts/lanework.md:224` "or when the board has no guide file yet" and `docs/scripts/discovery.md:52` "or that has no guide file yet": the card's done-when says no `has no guide file` is left under `skills/` or `docs/`, and counsel's Verify says that grep finds nothing. It finds these two (`grep -rn "has no guide file" skills docs`). They describe the gate, not the removed branch, but the check is literal and the fixer's "accepted limitation" overrules a bound line. Fix: reword both ("lacks a guide file" or "no guide file exists"); `lanework.md` is in the card's Files, `discovery.md` is a one-phrase touch outside it. Or the lead rules the intent (the removed message only) and approves as is.

**Notes**

1. `docs/scripts/lanework.md`: follows the skill change; the `guide_words` row matches the code.
2. A directory `CLAUDE.md` still prints `head: Error reading` on a refusal, as the card's Risks accept.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/fe121b5b-42eb-4afe-9aca-257cda9adf1a/blob.md).

- **Own run**: reproduced the fixer's mutations ([evidence](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/38cb4c5d-361a-4ad6-8a09-3147d02d0a40/0da2f63d-db6a-4f1a-b147-08e717f0b21a)): `-e` fails on the symlink, `-f` on both. Callers post-comment.sh and post-ask.sh run on throwaway boards with no guide file, a dangling symlink and a directory: unchanged behaviour. The merge onto origin/main is clean; merged tree check-sizes 68 rows 0 wrong, check-refs 0 missing, scope.sh --check 0.
- **Done-when**: the grep finding above.
- **Test adequacy**: smoke.sh not run (shared lock, per the brief); fixer's 48-case run taken from its record.
