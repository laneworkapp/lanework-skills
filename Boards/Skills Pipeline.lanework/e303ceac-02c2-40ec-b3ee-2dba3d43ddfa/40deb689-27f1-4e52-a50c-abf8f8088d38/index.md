---
schema: 1
kind: card
title: "post-ask writes the reserved handle as typed, so --for Anyone lands as Anyone"
order: 227328
labels:
  - {text: "work", kind: {type: "skill", text: "Skill"}}
  - text: "High"
    rank: 1
    color: "#E07A1F"
    icon: {glyph: "exclamationmark"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-04T22:35:41Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T13:02:51Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
`post-ask.sh` writes the reserved handle as `anyone`, whatever case `--for` was typed in.

## What is wrong

The script recognises the handle ignoring case but writes it as typed. Reproduced on throwaway boards with `main`:

| Call | Board guide | Written |
|---|---|---|
| `--for Anyone` | v130 | `waiting: {for: Anyone, ...}` and the key's `for: Anyone` |
| `--for ANYONE --for anyone` | v130 | `ANYONE` in both (first spelling kept) |
| `--for Anyone --option ...` | v129 | `for: Anyone` in `waiting`, `@Anyone` opening line 1 |

The guide reserves one spelling, `anyone`.

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/40deb689-27f1-4e52-a50c-abf8f8088d38/68e5139d-c166-40a7-904f-3cead2287c12): fold, do not refuse.

- In the shape loop over `FORS`, where `ANY` is set, replace a value that equals `anyone` ignoring case with `anyone` in the array itself, ahead of the dedupe. The key, `waiting.for` and the old form's `@anyone` all read that array.
- People's handles keep the spelling typed. `human` and `operator` stay as given.
- A body's own `@Anyone` (old form, no `--option`) is not rewritten: the body is written byte for byte.
- `ask-key.py` is unchanged.

Build after [the non-UTF-8 guard](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) and [the restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) land, or batch onto their landing branch: same script, same smoke file. Neither proposal changes the shape loop or how `FORS` reaches the key or `waiting`. One worker, sonnet, standard review.

## Files

- `skills/work/scripts/post-ask.sh`: the fold; the header sentence on a repeated `--for` handle adds that `anyone` is written in lower case.
- `docs/scripts/work.md`: the same in the `post-ask.sh` `--for` row.
- `tests/smoke.sh`: the cases below, in `sec_post_comment`.

## Verification

| Case | Before | After |
|---|---|---|
| `--for Anyone`, and `--for ANYONE`, board at the key gate | typed spelling written | key `for: anyone`, `waiting: {for: anyone,`, neither file holds the typed spelling |
| `--for Anyone` with two `--option`, board below the key gate | line 1 opens `@Anyone` | line 1 opens `@anyone`, `waiting` says `anyone` |
| `--for Anyone --for anyone` | one handle, `Anyone` | one handle, `anyone`, exit 0 |
| `--for Anyone --for kim` | exit 2, nothing written | the same |
| `--for Kim` | `Kim` | the same |

Red and green with `tests/smoke.sh --only post_comment`; the sections `tests/scope.sh main` names before merge.

## Done when

- No `--for` spelling of `anyone` reaches a comment key, a `waiting` or an added `@` handle in any case but lower.
- The cases above pass, the first three seen red.
- The header and `docs/scripts/work.md` say so.

## Risks

- Questions already written with `Anyone` stay as they are.
- A direct `ask-key.py emit --for Anyone` still writes it as typed.
- Back to counsel if the fold cannot sit in the shape loop without changing the dedupe or the give-it-alone rule, or if either card above changes how `FORS` reaches the key or `waiting`.
- Near, not folded: [the waiting and claimed keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) also edits `post-ask.sh`, in the restamp.

## Open calls

None.

## Recommendation

Build: a few lines in one script, ruled by counsel; land it with or after the two cards above.

## Source

A note from the review of [post-ask refusal misplaces the fault and a repeated --for handle is not removed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7).
