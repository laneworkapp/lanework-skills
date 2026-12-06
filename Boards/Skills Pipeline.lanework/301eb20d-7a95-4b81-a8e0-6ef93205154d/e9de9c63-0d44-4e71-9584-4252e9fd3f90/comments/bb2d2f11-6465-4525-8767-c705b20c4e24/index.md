---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:55:14Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T14:55:14Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: `lint-stamps.sh` takes the shared key rule for all three keys at once; its own change beside the shell card, not merged into it, and the body gains a wrong-field case**

- **Approach**:
  - **Reproduced on a throwaway board, main `4cbe68b5`.** Five cards with stamps in 2099; the board validator passes all five. Plain keys: both findings print. `modified : {...}` with `"waiting": {...}`: nothing. `"created":`, `'modified':` and `waiting :`, all three in 2099: nothing. Block `"waiting":` after `"labels": []`: nothing. Exit 0 with those three cards alone.
  - **One more shape, for the body.** A block `"modified":` under a plain `created:` prints its `at` as `created.at`: the unseen key line leaves the block open under the key before it. So a missed key is also a wrong field name, not only silence.
  - **The key is `fm_key`, spliced as `FM_KEY_FN`.** Every top-level key line, whatever its spelling and whatever the key, sets the current key. That closes the block before it, which is what stops the wrong field.
  - **The value follows the key.** Flow form is tested on what follows the first colon, not on `^key:`. The `top` scan and the block-line read stay.
  - **Output unchanged**: the finding names the field in its plain form (`modified.at`, `waiting.since`), whatever the file's spelling.
  - **Line ends stay as the program has them.** It drops the CR itself, so `FM_KEY_FN` alone, not `FM_KEY_AWK`.
  - **Docs in the same change**: the script header and its section in `docs/scripts/work.md` say a key is found in any spelling the validator passes.
  - **A follow-up, in Issues, linked from the body.** Four more programs take a comment's `created` key with the same plain pattern: `newest` in `post-ask.sh`, `lint-waiting-clears.sh`, `arm-pass.sh` and one reader in `lib.sh` (read, not run). [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) leaves them out by name.
- **Not**:
  - Not merged into [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24). Its record leaves `lint-stamps.sh` out, it is approved as shaped, and its adversarial review is for the lease reader and its drop. A lint that writes nothing adds lines to that diff and nothing to that review.
  - Not one key of the three. One pattern serves them, so they move together.
  - Not a second pattern beside `fm_key`.
  - Not the four comment readers above. Other files, and the comment's key, not the card's.
- **Split and order**: one worker, one branch, the red cases in their own commit first. It needs nothing from [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24): `FM_KEY_FN` is in `lib.sh` on main. The two share `docs/scripts/work.md` and `tests/smoke.sh` and no script, so they may land in one batch; the second is rebased on the first. Never on one branch.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: standard. The lint writes nothing.
- **Verify**, on a throwaway board, in `sec_lint_stamps`:
  - Red today: a stamp over the slack under `modified :`, `"modified":`, `'modified':`, `"created":`, `waiting :` and `"waiting":`, flow and block, is one finding each, named `modified.at`, `created.at` or `waiting.since`, exit 1.
  - Red today: block `"modified":` under a plain `created:` prints `modified.at`, and no `created.at`.
  - Green before and after: a stamp in the past under each spelling is silent; an empty `waiting :` is silent; a CRLF file and a marked file read as today; every existing case; plain boards print the same bytes.
  - `bash -n`, and the sections `tests/scope.sh main` names.
- **Open calls**: none
- **Back if**:
  - the change needs an edit to `lib.sh` beyond a comment
  - a plain board prints a different line
  - the key reset cannot be had without changing how a block line is read
