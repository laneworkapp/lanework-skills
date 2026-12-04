---
schema: 1
kind: comment
created:  {at: 2026-12-04T11:28:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T11:28:16Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Item 9 now links the lease rule's one home, names both guide files with the board prefix the watcher prints, and counts the pair as one change and one report line; 0 notes.

- **Stance**: adversarial, set by the lead's brief for this batch
- **Round**: 1
- **Card**: [Watch item 9 does not link the lease release, names the guide without the board prefix, and leaves the report count unclear](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe5f4c27-2458-4a92-91be-22e734edcba3)
- **Branch**: `card/small-batch` at `66cdd071`

**Blocking**: none.

**Notes**: none.

**Checked**

- **Correctness vs done-when**, at `skills/watch/references/events.md:16 @ 66cdd071`:
  - Lease: "release its lease (`lanework/references/writes.md` § Lease)"; `skills/lanework/references/writes.md` has `## Lease`, which holds the release rule (the **Release** bullet). `check-refs.sh`: 285 references, 0 missing (284 before, so the new citation is counted).
  - Prefix: "`<Board>.lanework/CLAUDE.md` or `<Board>.lanework/AGENTS.md`", matching what `watch-boards.sh` prints: its snapshot `find` (line 61) covers every `*.md`, so both guide files are emitted with the board's folder name, as the item 9 smoke case greps `CHANGED Item9.lanework/CLAUDE.md`.
  - Pair: "`CLAUDE.md` and `AGENTS.md` changing together is one change." sits right before "One report line per change." The board guide's first line says it is "written at two names, CLAUDE.md and AGENTS.md, kept byte-identical" and overwritten on upgrades, so one app update is one change with one new first line.
  - README counts match `wc -w` (own run: `check-sizes.sh` 61 rows, 0 wrong).
- **Project conduct**: same commit `66cdd071` as card 9b4a9d8e, as both bodies say. The lease rule stays in `writes.md`; item 9 links it rather than restating it. Cited as `<skill>/<dir>/<file>`, per the repo `CLAUDE.md`.
- **Both paths**: a guide change that touches only one of the two files still matches item 9 as one change; the pair rule only stops it being counted twice. The `.schema/` exclusion at the end of the item is unchanged.
- **Fail-before**: FIXER RUN checked: the same red-then-green `check-sizes` run as card 9b4a9d8e (657 to 688 words; 2,461 to 2,492). OWN RUN agreed at the head (`check-sizes`, `check-refs`, `--only label_kinds` 25 passed). A prose rule has no other failing test.
- **Test adequacy**: `tests/smoke.sh` unchanged by this card, as the card says.
- **Blast radius**: expected three in-place edits to item 9 and the shared README cells; actual exactly those, no renumbering.
- **Population**: three gaps named, three closed; one new citation, counted by `check-refs` (284 to 285).

**Hypotheses**, written before reading the fixer's raw outputs (`c56-sizes-red.txt`, `c56-green.txt`, `c56-smoke.txt`). 0 of 3 held.

1. The `§ Lease` citation points at a heading that does not exist: refuted, `## Lease` is in `writes.md` and `check-refs.sh` resolves the file.
2. The watcher prints the guide without the board prefix, so the new names would never match: refuted, the snapshot diff prints every path under the board's folder name.
3. The pair rule would merge an unrelated sheet edit landing in the same burst: refuted, it names only the two guide files; the sheet is its own change.
