---
schema: 1
kind: card
title: "heal-descriptors adds a second Agent lanes bullet beside a renamed one"
order: 1024
labels:
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:57:34Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:20:21Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`heal-descriptors.py` will treat the permission bullet as present when the sheet already carries its text under another bold label, so a renamed bullet is no longer doubled.

## What is wrong

Presence is decided only by the opening `- **Agent lanes**` (`PERMISSION_MARK`, tested in `find_changes`). Run on throwaway pipeline boards, with the working tree over `main` at `3fe31c55`:

| Sheet | Run reports today |
|---|---|
| Bullet renamed `- **Unasked lanes**`, text intact | `insert-permission`; after `--apply` both bullets, same text |
| Renamed, text wrapped onto a second line | `insert-permission` (dry run) |
| Renamed and reworded | `insert-permission` (dry run) |

To reproduce: found a pipeline board, rename the bold label, run `skills/heal/scripts/heal-descriptors.py <board>`.

## Proposal

As counsel ruled on the thread.

- `PERMISSION_MARK` stays the first check.
- Otherwise a sheet bullet counts when its text after the bold label equals, word for word, the text after the label in the line `compose_permission` builds for this board, or in the full template line. Same normalisation as `says()` (case and blank runs). The full template line is kept in its own variable: `find_changes` overwrites `perm` with the composed one.
- A bullet is its `- **...**` line plus its indented continuation lines, so a wrapped bullet matches. The colon after the label is dropped whether it sits inside or outside the bold.
- A match means no `insert-permission` and no `skip` line.
- A reworded bullet still gets the insert. The dry run shows it, and `--skip "board sheet"` leaves it out.

Not in this card: fuzzy matching; the `Two human gates` and `Flow` anchors (inventory rows 44 and 45, with [the names question](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc183865-8cc8-454c-9ed1-33c77d69d493)).

## Files

- `skills/heal/scripts/heal-descriptors.py`: the presence test in `find_changes`; the module docstring's `insert-permission` line.
- `skills/heal/references/descriptors.md`: the `insert-permission` paragraph says what counts as present.
- `docs/scripts/heal.md`: the `insert-permission` row, including that a reworded bullet still gets the insert.
- `docs/skills/heal.md`: the sentence on adding the `Agent lanes` bullet if it is missing.
- `README.md`: the Sizes counts for `descriptors.md`.
- `tests/smoke.sh`, `sec_heal_descriptors`: the cases below.

## Verification

Cases first, in their own commit.

| Case | Before | After |
|---|---|---|
| Renamed bullet, template text intact, `--apply` twice | A second bullet | No `insert-permission`, sheet digest unchanged, both runs |
| The same, wrapped over two lines | `insert-permission` | None |
| A board with fewer agent lanes whose renamed bullet carries the narrowed text | `insert-permission` | None |
| No such bullet | One insert | One insert |
| Renamed and reworded | Insert | Insert |

`bash -n tests/smoke.sh`; `tests/smoke.sh --only` the line `tests/scope.sh main` names.

## Done when

The cases pass, the existing `heal-descriptors` cases pass unchanged, and the header, reference and both docs pages say the same.

## Risks

- A sheet carrying an earlier released wording of the bullet under a renamed label still gets a second one: only today's text is compared.
- The same holds for a narrowed bullet whose board's lanes have changed since it was written.

**Order**: one worker, one commit pair, sonnet, standard review. Land on one landing branch with [the title and order spellings card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3) (same script and smoke section), which itself builds after [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711). An uncommitted `OLD_BODIES` line for this script sits in the main checkout and must be committed first. [Guide v131](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/80540138-9a8b-4463-b389-d7055304e2ad) also edits this script (`BOM_SKIP`, other lines). None of the five fixes in flight (`fix-heal-bom`, `fix-label-read`, `fix-restamp`, `fix-side-note`, `fix-utf8`) changes this check.

Back to counsel if the fix needs to recognise a reworded bullet, or touches how anchors are found.

## Open calls

None.

## Recommendation

Build: a small, exact test that removes the doubled bullet without guessing at reworded ones.

## Source

[The inventory](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/32479a0e-1686-4c37-bec2-dad80223b371/b051270d-b691-4b39-b933-f7aedbb95faa), row 43 of its table.
