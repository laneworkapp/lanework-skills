---
schema: 1
kind: card
title: "Question readers disagree with the app on option labels"
order: 239616
labels: [{text: "work", kind: {type: "skill", text: "Skill"}}, {text: "lanework", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-07T11:34:54Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-08T11:59:19Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
The skills' question checker is brought up to the app's validator v13, so it judges every question as the app does, multi-part questions included.

## What is wrong

`ask-key.py` and `frontmatter.py` hold one copy of the validator's reader at v6. Run over the app's 82 vectors at `d9306258a`, `ask-key.py check` gets 24 wrong:

- **Labels**: composed and decomposed accents, and capital against small sigma, pass as different labels. A final sigma against a capital one is refused as a duplicate.
- **Whitespace**: a zero-width space counts as text in `for`, a label, a text. U+001C to U+001F count as blank.
- **Multi-part questions** (`parts`): none of the nine `ask-part*` codes exists here, so a broken one passes as well formed.

We hold 49 vectors, copied at `7ffdab57d`. The app has 33 more, not five, and `expected.json` is version 2 with 23 codes, not 14.

## Proposal

- **Re-copy the whole transcribed block** from v13, unchanged, into both files. No hand edit of the fold or the patterns: the copy's rule is "unchanged", and v13 already folds and trims as `ASK.md` says and checks `parts`. The two patterns go; eleven names come in, with `import unicodedata` outside the block.
- **Re-copy the whole vector folder**, not five files.
- **Close one gap the copy opens**: v13 refuses a raw control character in `parse_document`, but the gate (`recognize`) reads span by span and does not. Such a file would pass the gate and then raise out of `read_values`. The gate refuses it with a new rule, `raw-control`, naming file and line, using the validator's `refused_raw`.
- **Not in this card**: writing a multi-part question (`post-ask.sh` flags) and reading its multi-line answer. That is new behavior, to be filed as its own idea.

## Files

| path | change |
|---|---|
| `skills/work/scripts/ask-key.py` | block re-copied from v13; version and commit in header and marker; `import unicodedata` |
| `skills/lanework/scripts/frontmatter.py` | the same block, byte for byte; `raw-control` in `RULES` and `recognize` |
| `skills/work/scripts/lint-ask.sh` | header: "the 14 codes" becomes 23 |
| `skills/work/references/writing.md` | one line: `parts` is checked, the scripts do not write it |
| `tests/fixtures/ask-vectors/` | whole folder; README commit |
| `tests/fixtures/shape/refused/` | one fixture for `raw-control` |
| `tests/smoke.sh` | `lint_ask`: 23 codes, 24 accept, 58 reject; the `shape` and `migrate` cases below |
| `docs/scripts/lanework.md` | `frontmatter.py` § Refused list gains a raw control character |
| `docs/scripts/`, `README.md` | elsewhere, where a code count or a word count changes |

## Verification

- **Fail-before**: the new vectors with today's scripts fail on 24.
- **Pass-after**: all 82 through `lint-ask.sh`. A trial swap of the block in a scratch copy gave 82 of 82 through `ask-key.py` on Python 3.9 and 3.14.
- `frontmatter.py` has no ask command: its half is held by the byte-for-byte case in `shape`.
- A file with a raw U+0007 in a title: refused with `raw-control`, no traceback, nothing written. Today it reads; with the block swapped alone it raises.
- `migrate-asks.py` on an old-form question whose two labels differ only in composition: skipped, file untouched (its own duplicate test uses `lower()`; `ask_problems` is the backstop).
- Every `.md` under `tests/fixtures`, the new `raw-control` fixture included, through `frontmatter.py values`: no traceback. Today's 361 pass this.
- `tests/scope.sh main` names `full` (`frontmatter.py`): one run on the landing branch.

## Done when

- The vector folder equals the app's, and all 82 pass.
- Both copies of the block equal each other and v13.
- Every `.md` under `tests/fixtures`, the new `raw-control` fixture included, reads with no traceback.

## Risks

- **[The frontmatter reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/2f923020-3348-48c4-96d3-828360f18ced)** owns `frontmatter.py` and has unmerged work in `tests/smoke.sh`: build after its current batch lands. Its record says a newer validator that reads a fixture differently goes back to Shaping: v6 and v13 read all 361 `.md` files under `tests/fixtures` the same.
- **A new refusal**: a file with a raw control character is no longer read. The app's reader refuses it too. None found in the `index.md` files under this repo's boards (3289 walked).
- **[The .bin move](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0f1f231e-f445-4022-b1f8-22d9f7e8f4bb)** brings the newer validator and guide to boards. No shared lines expected; whichever lands second re-checks the version named.
- **[The unicode escape card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3439b409-8c94-4262-bb03-383e471af9a1)**: v13 already carries its `ask-key.py` half, so only its `heal-board.py` half stays.
- If the app's validator has moved past v13 at build time, copy the newer one and re-run the same checks.

## Open calls

None. Copying the block whole follows from its own "unchanged" rule. The new refusal follows from the reader card's bar that an accepted file reads as the validator reads it.

## Recommendation

Build, opus (the gate every script reads through), after the reader card's current batch is on `main`.
