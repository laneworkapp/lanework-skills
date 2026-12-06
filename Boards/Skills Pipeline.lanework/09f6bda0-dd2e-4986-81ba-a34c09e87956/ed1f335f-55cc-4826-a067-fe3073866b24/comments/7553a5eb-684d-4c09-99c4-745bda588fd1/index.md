---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:15:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:15:12Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now as shaped, one fixer on one branch off `main`; all ten places still stand on `main` `9aa7a0cb`, and nothing the three landed changes took or moved one.**

- **Approach**:
  - **The body binds as written.** Both earlier records stand. Read again in the code on `9aa7a0cb`: the four drops (`post-ask.sh`, `settle-question.sh`, `resolve-ticket.sh` `restamp`, `lease.sh` `write_card`) and the six readers (`waiting_comment`, `waiting_set`, both `has_waiting`, `read_claim`, `lint-leases.sh` stage 1) still test the plain key. None is gone, none moved to another file, only line numbers shifted. A search of every `.sh` and `.py` under `skills/` finds no eleventh place. Read, not rerun: the red commit is the rerun.
  - **Guide floor 130** (`e0139ecd`): no place changed. Every script in scope now refuses a board below the floor, so each scratch board carries a guide at the floor, through the smoke's own board helper. A red that fails on the floor refusal is no red.
  - **Compaction guard and the `anyone` fold** (`51596c97`): neither touches a key test. `compact_fm` runs in `write_card` only after the drop; `post-ask.sh` writes `for: anyone` as before.
  - **The `writes.md` split** (`9cb63a8d`): `lease.sh`'s header now points at `references/lease.md`. No sentence there or in `healing.md` names a spelling, so no reference changes and `README.md` § Sizes stays.
  - **`lib.sh` is not edited.** `FM_KEY_FN` is there as the function alone.
- **Split and order**: one fixer, one worktree, two commits: the smoke cases, red; then the ten places with their headers and the five docs pages. Reader and drop of one key never land apart.
  - **Start now** if none of the three below has a START. If one has, this card waits for its merge and is built on it.
  - **Never beside**, same lines or the card's own rule: [lease.sh crashes on a card with a byte that is not UTF-8](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8574ddb0-38a0-4e15-ad57-dc1738529cf0), [Scripts disagree on which lane a title names](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5dc35449-ad1c-4151-a881-8b8f6dbc15c4), [A refused start-card leaves the card with a rewritten modified stamp](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/673d28a8-7e2c-46ef-82a4-f1b383ce7495).
  - **Not beside either**, same scripts: [the title-reading leftovers](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31d0f1fd-65a3-4751-abd1-54daa5309840) (`frontier.sh` `title_of` is the line under `waiting_set`), [Check docs/ against the scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/31843b17-cbbb-458b-9e8d-b67e35d0d3dc) (`post-ask.sh` and `frontier.sh` headers), [the body-file UTF-8 card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fc347644-f562-4a38-8b6d-1b827405eac0) (`post-ask.sh`, `settle-question.sh`, `resolve-ticket.sh`), [the name, model or session card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) (the same docs rows). Each is built after this merges, or this after it.
  - **May run beside**: [the two Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711), the merge cards, the heal and `heal-descriptors` cards, the label cards, the smoke-only cards, and both Active cards (`sec_braces`; `work/references`). They share at most `tests/smoke.sh` in other sections and other rows of a docs page. [Small leftovers from the fix reviews](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/bc320377-4d56-49c8-9c27-6c14cd394477) edits one pipe in `sec_arm_pass`: beside is fine, the second to land rebases.
  - It may share a landing branch with cards from the beside list; the gate then runs on that branch.
- **Tier**: sonnet.
- **Review**: adversarial, one reviewer for the whole branch, opus. Trigger: concurrency, a live lease taken over with exit 0. The reviewer attacks:
  - each reader against its drop, per key and per script
  - plain-board byte identity
  - the empty `waiting :` in `frontier.sh`
  - `created`, `kind` and `title` in `lint-leases.sh` read as before
  - CRLF refusals unchanged
- **Verify**:
  - Red commit: every new case fails on `main` for the reason the body states. The lease one: `stake` exit 0, two `claimed` keys.
  - Green: the body's Verification list, each case in `waiting :`, `"waiting":` (flow and block), `claimed :`, `"claimed":`.
  - Plain boards: the same input through `main`'s script and the branch's, outputs compared byte for byte, stamps and uuids aside, for all eight scripts.
  - `bash -n` on the eight scripts. Every written file through the board validator.
  - One gate run after the second commit: `tests/smoke.sh --only <the line tests/scope.sh main prints>`. The `lease.sh` and `post-ask.sh` rows name most sections, so expect a near-full run; one run at a time. Again after any rebase, with `tests/scope.sh main` read again.
  - Raw output of the red and green runs attached to the closing record. The full run is owed on `main`.
- **Open calls**: none
- **Back if**:
  - a red case does not fail on `main` as the body states, the takeover first
  - an eleventh reader or drop of either key turns up
  - `lib.sh` needs an edit beyond a comment, or a file under `skills/*/references/` needs any
  - a plain board is written or printed differently
  - `lint-leases.sh` cannot take the two tests without changing how it reads `created`, `kind` or `title`
  - the doubled-key reading has to change to make a case pass
  - a card from the two not-beside lists starts before this merges, or a rebase conflicts inside one of the eight scripts
