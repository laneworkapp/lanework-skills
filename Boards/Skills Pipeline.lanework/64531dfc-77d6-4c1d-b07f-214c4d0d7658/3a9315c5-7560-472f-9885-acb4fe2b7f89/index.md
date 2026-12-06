---
schema: 1
kind: card
title: "A merge restamp changes line ends and mangles bytes that are not UTF-8"
order: -3072
labels: [{text: "merge", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-06T01:24:05Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:51:20Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
claimed:
  by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}
  until: 2026-12-06T02:15:32Z
---
A merge restamp changes the lines of the `modified` entry and no other byte, whatever the file's line ends or encoding.

## What is wrong

`restamp` in `lanework-merge.py`, called on bytes ([counsel's runs](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89/f4acb431-4953-4cb9-abe9-69e4d22af9cd), run again by the shaper):

- CRLF and mixed files come out LF.
- `\xff` and `\xe9` come out as U+FFFD.
- A file ending at its closing `---` gains a line end.
- A column-0 comment or blank line after `modified` is dropped with it.

## Proposal

- **Byte for byte**: decode with `surrogateescape`, split on `\n`, each line keeping its `\r`. Locate the frontmatter and its entries with `split_doc` on a CR-stripped copy; the entries' line counts give the positions. `split_doc` and `join_doc` stay as they are.
- **Replaced**: the entry, from the `modified` key line to its last indented or `- ` line, by the one stamp line. A blank or comment line between two of those goes with it; only the ones after the last stay. A repeated `modified` is replaced entry by entry, as [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) leaves it.
- **No `modified`**: the line goes before the closing `---`.
- **Line end**: the new line takes that of the opening `---`.
- **Unchanged**: a file with a byte-order mark or no frontmatter is returned as it is.

## Files

| path | change |
|---|---|
| `skills/merge/scripts/lanework-merge.py` | `restamp` |
| `skills/merge/references/rules.md` | one clause in the trash-arrival row |
| `docs/scripts/merge.md` | the same, for the user |
| `README.md` | § Sizes: `rules.md` is counted, and `tests/check-sizes.sh` fails on a changed count |
| `tests/smoke.sh` | cases in `sec_merge` |

## Verification

Red first, on `restamp` and on one trash arrival through the pass (a card changed on one side only, so no merge touches its bytes):

- A CRLF file, CRLF frontmatter with an LF body, a body holding `\xff`, a file ending at `---`, each with and without `modified`: only the `modified` lines differ.
- A column-0 comment after `modified` stays.
- A block `modified` with a blank line inside and a comment after: one stamp line, the comment kept, the validator passes.
- The CRLF card passes the validator. The `\xff` card fails it, so `resolve` exits 1 there, as today.

Green before and after: an LF file in UTF-8 with nothing after `modified` but keys comes out as today, the timestamp aside.

## Done when

- The cases above pass, and the red ones were seen red.
- `rules.md` and `docs/scripts/merge.md` say a restamp keeps every other byte.
- The sections `tests/scope.sh main` names pass.

## Risks

- Same file as [the `kind: lane` card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd) (one branch, one smoke run), [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be), 388cb34b (both land first) and [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) (never beside it).
- Needs none of the five fixes in build; the branch starts from `main` after they merge.
- Two other writes also change line ends and are ruled out, with no card ([counsel's check](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89/3b97c2f6-309d-456d-bf56-00fa9db88e2f)): `post_losses` on the script's own uncommitted merge comment, and the `.log` union. Neither holds a person's bytes.

## Open calls

None.

## Recommendation

Build, after 388cb34b: the faults are reproduced and the change is one function.

## Source

[Counsel's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711/ba85f2b2-62c7-4c26-80e9-f7ab281f11af) on [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711).
