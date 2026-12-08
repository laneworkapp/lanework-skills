---
schema: 1
kind: card
title: "The skills look for the board scripts in .schema/bin; the app moved them to .bin (guide v137)"
order: 35840
labels:
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - {text: "repo", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-07T05:41:02Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
waiting: {for: rzen, since: 2026-12-08T16:47:35Z, comment: 530af6b4-572f-42f2-a327-1d60d6bf3166}
modified: {at: 2026-12-08T17:47:16Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-08T18:17:16Z
---
On a board the current app has opened, the skills' scripts again find the board's validator and healer in `.bin/`, and the skill text matches guide v137.

## What is wrong

The app (commit `4a5a18acd` there; now guide v137, heal v16, validator v13) writes the validator, the healer and `HEAL.md` to `.bin/`, deletes its old copies under `.schema/bin/`, and splits the guide into a core plus `.agentguide/`. Run on a throwaway board in the new layout, with main's scripts:

- `file-card.sh` prints `no .schema/bin/lanework-validate.py on the board; card not validated` and exits 0. `move-card.sh` and `label-card.sh` test the same path (by reading).
- `heal-board.py` does not see the board's v16 healer and heals with its own v11. On a card with `#` comments inside `labels`, `--apply` deleted both with no record. The board's copy posted one for each.

By reading:

- `lanework-merge.py`: the closing validation looks only at the old path and reports `has no validator`. `classify` counts only `.schema/` and the guide files as app-versioned, not `.bin/` or `.agentguide/`, and `version_of` cannot read the `.agentguide/` header line.
- `tests/smoke.sh`, `tests/merge-case.sh` and `tests/scenarios/lib.sh` take the validator and healer from the Skills Pipeline board's `.schema/bin/`. That board is still at v131. Once the new app opens it, those runs lose both. `scripts/release.sh` silently stops warning about a newer healer.

## Proposal

1. **One lookup**, in `lib.sh`: the board's copy of a tool is `.bin/<name>`, else `.schema/bin/<name>`. The first one present decides, as in the app's healer. `file-card.sh`, `move-card.sh`, `label-card.sh` use it; `label-card.sh` keeps `--schema <board>/.schema`. The no-validator note names `.bin/`.
2. **`heal-board.py`**: the same order for the copy it defers to.
3. **Merge**: the same order for the validator. `.bin/*` and `.agentguide/*` are app-versioned, and `version_of` reads the `.agentguide/` header, so the higher version wins.
4. **Text**: read every skill against v137 and its `.agentguide/` files. Name `.bin/` and `.agentguide/` where app-owned files are listed. A citation of a guide section whose content moved names the `.agentguide/` file. Whoever is told to read the guide is also told to read the files its key table names before writing past an example.
5. **Tests and release script**: work with the Skills Pipeline board in either layout.
6. **Stamp**: `lanework-agent-guide v137` in `CLAUDE.md`. The `app-writes` fixtures are re-copied only if the board holds writes by the new app at build time; else the closing record says they are owed.

Order: build on top of part 3 of [2f923020](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced), which edits the same three `work` scripts, and after the open text and script branches of [3e1d6a28](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14) land, or on top of them: they edit those scripts and references too.

Not here: the [healer port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af8b67fd-2009-43c5-a6e7-bd29356889fa). Not touched: the frontmatter reader work of [2f923020](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced). Its transcribed reader is from validator v6, and its own risk line sends it back to Shaping if a newer validator reads a fixture differently.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/lib.sh` | the lookup |
| `skills/work/scripts/file-card.sh`, `move-card.sh`, `label-card.sh` | use it; headers and note text |
| `skills/lanework/scripts/heal-board.py` | the board-copy path, docstring. No rule change |
| `skills/merge/scripts/lanework-merge.py`, `skills/merge/references/rules.md` | validator path, versioned files |
| `skills/lanework/references/` (`authority`, `format`, `founding`, `writes`, `healing`) | paths, `.agentguide/` |
| other `skills/` references and templates that cite a guide section (`work`, `plan`, `watch/references/events.md`) | citations, as the read finds |
| `docs/scripts/lanework.md`, `work.md`, `merge.md` | same facts |
| `tests/` (`smoke.sh`, `merge-case.sh`, `scenarios/lib.sh`, `scope.sh`), `scripts/release.sh` | either layout; new cases |
| `CLAUDE.md`, `README.md` (word counts), `CHANGELOG.md` | stamp, counts, entry. In the stamp paragraph of `CLAUDE.md`, the board healer `.schema/bin/lanework-heal.py` and catalog `.schema/HEAL.md` become `.bin/lanework-heal.py` and `.bin/HEAL.md` |

## Verification

On throwaway boards, red on main and green after:

- New layout: filing, moving and labeling run the validator (no note). A card it rejects is refused by `move-card.sh`.
- New layout with the app's healer in `.bin/`: `heal-board.py` exits 2 naming it.
- `scripts/release.sh` warns when a healer in `.bin/` is ahead of `HEAL_VERSION` (the release case in `tests/smoke.sh` seeds only `.schema/bin/` today).
- A conflict in a `.bin/` script and in an `.agentguide/` file keeps the higher version; the merge validates the board.

Green before and after: the same cases on an old-layout board. Both layouts present: `.bin/` is used. The suite passes with its borrowed board in either layout. `tests/smoke.sh --only` per `tests/scope.sh main`.

## Done when

- No script under `skills/` looks for a board tool only under `.schema/bin/`.
- Every skill has been read against v137; the closing record names what changed and what did not need to.
- The stamp says v137 and the checks above pass.

## Risks

- Validator v13 is stricter than v6. A card that passed before can be refused once the scripts find it. That is the intent; the message names the rule.
- A board never opened by the new app, or just founded, has no `.bin/`; behaviour there is as today.
- Until the port lands, `heal-board.py` still heals with v11 rules on a board with no copy of its own, comment loss included.

## Open calls

None. Ruled A by the owner: [a separate card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af8b67fd-2009-43c5-a6e7-bd29356889fa) ports v16 and takes the three Approved heal cards; this card ships the path fix first.

## Recommendation

Build, High as filed: on an updated board the writes go unchecked and the older healer can delete comments.
