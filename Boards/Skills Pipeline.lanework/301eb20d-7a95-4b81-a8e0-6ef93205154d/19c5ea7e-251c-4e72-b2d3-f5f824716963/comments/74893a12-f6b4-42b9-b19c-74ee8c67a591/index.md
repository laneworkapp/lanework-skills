---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:23:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:23:44Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build it, small, on top of the outer-keys change: the inner keys `at` and `since` are read by the shared key rule in flow and block form; not moot**

- **Approach**:
  - **Reproduced on throwaway single-file cards, main `9aa7a0cb`.** A stamp in 2099 under `{"at": ...}`, `{at : ...}`, `{by: {...}, "at": "..."}`, a block `"at":`, a block `at :` and `waiting: {..., 'since': ...}` prints nothing, exit 0. The board validator passes all six. The plain flow and block forms print as they should.
  - **The check the body asks for.** Neither the app nor the heal writes such a spelling: the app writes a stamp on one line with plain words, and the heal's H17 keeps a stamp's words plain. No app-written fixture under `tests/fixtures` holds one.
  - **Still worth fixing.** H17 also says quoting and spacing never fire it, so the heal leaves such a stamp as written, and the validator passes it. The lint is then the only check on that stamp, and it exists for stamps another writer made. A JSON-style writer is the likely one: `{"at": "..."}` is what `json.dumps` emits.
  - **One key rule.** The inner key is compared by `fm_key`, already spliced by [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90). In flow form: the key at a key slot of the outermost mapping, quoted or spaced. In block form: the indented line's key, and its value is what follows the first colon.
  - **Both inner names, all three stamps**: `at` under `created` and `modified`, `since` under `waiting`.
  - **Output unchanged**: `created.at`, `modified.at`, `waiting.since`, whatever the file's spelling. A plain board prints the same bytes.
  - **Docs in the same change**: the script header and the `lint-stamps.sh` section of `docs/scripts/work.md` say the inner key is found in any spelling the validator passes.
- **Not**:
  - Not closed as moot. No writer of ours makes the spelling, but nothing else catches it either.
  - Not a second pattern beside `fm_key`, and no edit to `lib.sh`.
  - Not a wider reader. A quoted string in a value slot is never a key. A key one level down (`by: {"at": ...}`) is not the stamp's. A key that only starts with the name (`"attic":`) is no match. A complex key (`? at`) fails the validator and stays unread.
  - Not folded into [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90): it is approved as shaped, and its record keeps the block-line read.
  - Not the other readers of an inner `at` in its plain spelling (read, not run): `lease.sh`, `post-comment.sh`, `post-ask.sh`, `lint-waiting-clears.sh`, `lint-leases.sh`, `arm-pass.sh`, `settle-question.sh`. Other files, and some of them gate a write. The proposal names them as left out. Where they belong is a note on [the four readers of a comment's created key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99), which touches four of the same lines.
- **Split and order**: one worker, one branch, the red cases in their own commit first. It lands after [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90), never before: the same lines of `lint-stamps.sh`, the same smoke section, the same docs section. In one batch, its branch starts from that card's branch.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: standard. The lint writes nothing.
- **Verify**, on a throwaway board, in `sec_lint_stamps`; every fixture card passes the board validator:
  - Red today, one finding each, exit 1: a stamp over the slack under `{"at": ...}`, `{'at': ...}`, `{at : ...}`, a quoted inner key after `by` in the same mapping, a block `"at":`, a block `at :`, and `since` in the same spellings under `waiting`. Named `created.at`, `modified.at` or `waiting.since`.
  - Green before and after: each spelling with a past stamp is silent; a future stamp inside a quoted value (`name: "at: 2099-..."`) is silent; a future `"at":` one level down under `by` is silent; a key that only starts with `at` is silent; a CRLF file with a quoted inner key reads as the plain one; every existing case; a plain board prints the same bytes.
  - `bash -n`, and the sections `tests/scope.sh main` names.
- **Open calls**: none
- **Back if**:
  - [the outer-keys change](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e9de9c63-0d44-4e71-9584-4252e9fd3f90) has not landed, or landed in another shape than its body
  - the change needs an edit to `lib.sh` beyond a comment
  - a plain board prints a different line
  - a green case above cannot be kept silent without a second key pattern
