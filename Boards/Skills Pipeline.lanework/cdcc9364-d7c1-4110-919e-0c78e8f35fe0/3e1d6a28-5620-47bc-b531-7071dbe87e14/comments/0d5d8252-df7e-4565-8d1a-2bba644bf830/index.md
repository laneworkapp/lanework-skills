---
schema: 1
kind: comment
created:  {at: 2026-12-05T12:47:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T12:47:35Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
**The catalogue covers all nine skills: duplication and narrated script internals are the two large inefficiencies, and no finding depends on a word target.**

- **Duplicated rules**: about 65 rules stated in two to five places. Each has a proposed owner file. `work` 19, `lanework`/`merge`/`migrate` 12, `watch`/`discovery`/`plan`/`heal`/`import` 35.
- **Script internals in agent text**: `merge/references/rules.md` and `migrate/references/rules.md` call themselves the source for what the script does, so an agent loads a script spec. `lanework/references/writes.md` names `lib.sh` functions and temp-file handling. Keep what the agent must predict: the principle, what each report line means, the limits, the next step.
- **Guide restated**: about a dozen passages of `writes.md` repeat the in-board guide and add nothing (compact frontmatter, colours, moves, comment order, `in-reply-to`, the heal ids). `format.md` and two lines of `reading.md` likewise.
- **Structure**: `writes.md` is a third of the base skill and every writer loads it whole. Lease and Healing split out. `discovery` and `plan` share asking and records, but `plan` cites files written in discovery's vocabulary. A neutral `asking.md` and a neutral `records.md` remove about eight restatements.
- **History**: dates, measurements and one stale trial end condition in `writing.md`, `writes.md`, `finding.md`, `evidence.md`, `companions.md`, `conduct.md`. The lesson stays, the date goes.
- **Overloaded sentences**, nine rewritten: `work/SKILL.md:12`, `lead.md:39`, `sweep.md:26`, `writes.md:43`, `writes.md:14`, `merge/rules.md:69`, `watch/arming.md:25`, `events.md:12`, `discovery/rounds.md:32`.
- **Faults found on the way**, not wording:
  - `writes.md:45` forbids an agent reaction that the guide allows. It cites an owner ruling and does not say it overrides the guide.
  - `discovery/templates/board.md:22` says records are filed at the close of a round. `records.md:3` says before the question settles.
  - `watch/references/responding.md:16` cites `companions.md` for the clock guard. It lives in `writes.md` § Lease.
  - `discovery/SKILL.md:43` and `plan/references/sessions.md:22` test "owner comment newer than `waiting.since`", but the app clears `waiting` on that comment. Unverified.
  - `heal/references/descriptors.md:31` holds a maintainer rule that belongs in the repo's `CLAUDE.md`.
  - `writing.md:76` ends the off-board ruling trial on a figure "filled in when 0.9.0 is cut". The plugin is at 0.15.0.
- **Kept on purpose**: each catalogue lists the passages whose reason prevents a regression (`find -H`, truncated reads, "prose terminates nothing", the fswatch filter, all of `traps.md`, the owner-facing template prose).
- **Pilot**: `work/references/writing.md` rewritten as a draft for the owner to judge. Nothing under `skills/` has changed.
