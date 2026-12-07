---
schema: 1
kind: card
title: "Port the board healer from v11 to the app's current version"
order: 1024
labels:
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
created:  {at: 2026-12-07T12:46:57Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-07T13:08:56Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`heal-board.py` repairs a board exactly as the app's healer does at the version on the app's `main` when it is built (v17 on 2026-12-07): it keeps the comments it would have removed, and leaves what it cannot read as written.

## What is wrong

The port is at heal v11; the app's `main` is at v17. Run over the app's 176 heal fixture cases when it was at v16: the app's script passes all of them, the port fails 94 (2 of them crash). All 18 attachment-extension cases bar two fail (rule H22, which the port lacks), as do all 22 files the app now leaves whole.

What the port is missing, by version:

| heal | change |
|---|---|
| v12 | plain values read as the app reads them; a record posted by either healer is not posted twice; layout repair only on keys the format names; new rule H22 |
| v13 | only YAML's escapes are read; a file holding a raw refused character is left whole; control characters are written as escapes |
| v14 | the board's healer is looked for in `.bin/` (taken by [the path fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb)) |
| v15 | a comment inside a rewritten value is quoted in a record on a card, or holds the repair back on a board or lane |
| v16 | a file or key the heal did not fully read is left as written, with a skip line |
| v17 | also left as written: an anchor, alias or tag on the key's own line, a list inside a list, a key written twice |

The card as filed names three cards for v15 and v16. v12 and v13 come with them: a port cannot state a later version without them. Wherever this card says v16 below, read the version on the app's `main` at build time; the fixture counts are taken again then.

## Proposal

- **Start from the app's v16 script** and put the port's own differences back on it: its name and docstring, the label catalog it loads, the which-copy rule and the signing. Every other differing hunk between the app's v11 and the port is read and kept or dropped on purpose. Not replaying five version diffs onto the port.
- **Skip and record wording** byte for byte from the app.
- **Script writes follow.** `lib.sh` and `read-board.sh` load this file. The layout repair now takes the document's kind, so `compact_fm` passes it, and its writes stop compacting keys the format does not name. Every `hb.` use is read against the new functions.
- **No compaction guard comes back.** [The script-write drop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7) (Done) put one ahead of `heal_layout` and meant its list of shapes to serve this port too. Part 2 of [the frontmatter reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced) has since deleted it from `main`: a writer refuses a file outside the written form, and `compact_fm` keeps a rewritten key only if it reads the same. Both stay. v16's left-as-written read replaces neither: it is the heal's protection for files it meets, and the shared list is no longer needed.
- **Fixtures**: all of the app's heal cases replace the three rules copied today, and smoke runs them. The cases already copied are synthetic; the new ones are checked for the same before they are committed.
- **Docs guard.** The first part of [the unread-frontmatter card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534) (fix an unparseable file by hand before `--apply`) never landed and is dropped: the v16 port leaves such a file itself, and heals every board whose own copy is older. The healing page says instead: never `--apply` a board's own copy older than v16 on a file that does not parse.

## The three cards

Their app-side parts shipped as v15 and v16. This card is their port; each closes when it lands. Where their bodies differ from what the app shipped, the app wins (a comment bound for a record is named on its own `record` line, not on the repair line).

## Order

1. After [the path fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb), by the owner's ruling, and so after part 3 of [the frontmatter reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced), which also edits `lib.sh`.
2. Before the two Approved cards on the same functions:
   - [the control-character card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8c554ecf-b72b-449a-b7bb-5a7c94f97fcc): the port writes the app's `\xNN` spelling, which replaces that card's `\uNNNN`. Re-check it after; likely nothing is left.
   - [the unicode-escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1): the port reads those escapes strictly. Its `ask-key.py` half remains.
3. [The brace-comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) is mostly met. Not all: on a throwaway board the app's v16 still writes `{glyph: star,#why` then `tint: x}` as a key `#why tint`. The port copies that; the rest of the card waits on the app.

## Files

| path | change |
|---|---|
| `skills/lanework/scripts/heal-board.py` | v16, `HEAL_VERSION` |
| `skills/lanework/scripts/lib.sh`, `read-board.sh` | follow the changed functions |
| `skills/lanework/references/healing.md` | `record` lines, what is left and why, the guard |
| `docs/scripts/lanework.md`, `docs/skills/lanework.md` | same facts |
| `tests/fixtures/heal/` | the app's cases and their commits |
| `tests/smoke.sh`, `tests/scope.sh` | run every case; side-by-side cases updated |
| `CLAUDE.md`, `README.md`, `CHANGELOG.md` | heal stamp, word counts, entry |

## Verification

- Every app fixture case: the dry run gives exactly the expected repairs, skips and `record` lines and writes nothing; `--apply` matches the expected files and records; a second run finds nothing; a rerun after an interrupted apply posts no second record. Red today for 94 of 176.
- Side by side with the app's script at the same version, same dry run, files and records.
- The repros on the three cards end with the comment recorded, or the file as written with a skip.
- Script writes (`compact_fm`, `union_labels`, the lane card defaults): existing cases green; a new one for a key the format does not name, left in its layout.
- [The script-write drop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2d46e2e9-b8e7-452e-87cf-591380d25dd7)'s shapes stay refused, nothing written, its `found-board.sh` template case included. The compaction controls and pins beside them use keys the format does not name (`y1`, `pa`), which v16 leaves: they move to named keys and stay green, with the same values.
- The full `tests/smoke.sh`.

## Done when

- The port passes every app case and states v16; the `CLAUDE.md` stamp matches.
- The three cards' repros lose no text.

## Risks

- Every script that writes frontmatter loads this reader, and a wrong reading is written into files. Adversarial review.
- The app's healer may move again before the build. The build takes the version on `main` when it starts; anything later is a new card.
- Cases that check results with the validator need a newer one than the borrowed v6 may be. A check dropped for that reason is named in the closing record.

## Open calls

1. ~~What the port is checked against.~~ **ruled 2026-12-07: [A, build now](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/af8b67fd-2009-43c5-a6e7-bd29356889fa/bd38918b-2ff8-4718-b438-1d257f22f03f)**. Standing rulings, your answers in the threads of [the comment-drop card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7/80286e21-12da-4b29-8809-0a4ba5375105) and [the unread-frontmatter card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/72f0d476-55a7-4969-ac16-1489776ba87b) (which [the third card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) follows): the port waits until this board's healer states a later version. Only the app's source does, at v16; this board still carries v11, so the side-by-side cases would skip.
   - **A (recommended)**: build now, checked against the app's fixtures and its `main` script (smoke takes `SMOKE_BOARD_HEALER`). On 2026-12-06, after that second answer, [you asked to be told when the app's heal script is complete](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3249bd63-97a7-4a55-9612-ab6544080534/6f995353-1402-4b54-b2ba-df92382d6e00): read as the script itself being the trigger, and it is at v16.
   - B: wait until the new app has opened this board.

## Recommendation

Build, High as filed: on a board without a current healer of its own, a heal still deletes comments and rewrites lines it did not read. One worker, opus, adversarial review.
