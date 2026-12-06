---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:15:11Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:15:11Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build now, alone on one branch off `main`; the body holds as written, with two additions (a `README.md` recount, one guard case) and three stale order lines dropped.**

- **Approach**: the body and the two shape records stand. Checked against `main` `9aa7a0cb`:
  - **Still wrong** (run on throwaway text): `restamp` and `render` each write a second `modified` beside `"modified":`, and `later` answers `ours` when the other side's later stamp is quoted.
  - **Nothing moved under it.** Since `88fea03f`, `split_doc`, `fm_get` and `restamp` are unchanged; `render` is unchanged. The merge reader fix changed the value parser and three lines of `merge_doc` only, so that back-if did not fire. The guide floor, the compaction guard, the `anyone` fold and the lease and healing split touch neither script.
  - **Stale in the body, no longer a wait**: [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) is Done and on `main`; the five fixes are merged. The base is today's `main`, and the red cases are seen red there, not at `88fea03f`.
  - **Added, `README.md` § Sizes**: `merge/references/rules.md` has a row there, so its new line changes the count. The recount (the row, the `merge` total, the summary row) is part of this card, in the same commit as the line. Not a scope change: `tests/check-sizes.sh` fails without it.
  - **Added, one guard**: `split_doc` files leading lines that are no key under the name `#`. A quoted `"#":` key must not be filed under that name, or the last-entry read hands its line out in place of the leading comment. Today they stay apart (run). One case: a leading comment line and a `"#":` key both come through a merge as written.
  - **Merge cases** may sit in `tests/merge-case.sh` where the case they extend lives; it is called from `sec_merge`.
  - **Accepted, named in the closing record**: a quoted `"title"`, `"rel"` or `"to"` now reaches the branch that reads its value with no guard, as the plain key does today (read, not run). A value the reader refuses there stops the driver. The guard is [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231)'s; not built here.
  - **Consistent with [7c75e9a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7c75e9a9-27ef-4e48-bec6-02d9c5b5b9f2)**: its `fm_key` mirror in `migrate-asks.py` states the same rule (first colon, blanks before it, one pair of quotes, a leading blank never a key, the last entry of a repeat) and the same no-shared-module ruling. Its back-if on a shared Python function stays unfired as long as this card builds as written. It shares only `tests/smoke.sh`, another section.
- **Split and order**: one fixer, one worktree, two commits: the red cases, then the fix with the docs lines and the recount.
  - **Precedes**, each on its own word: [365d72e3](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/365d72e3-699f-4256-b721-68076dfda0c3) (uses this card's function in `heal-descriptors.py`), then [0d0ef937](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0d0ef937-7a6c-480e-86b5-7f8e4dce70a3) with it; [3a9315c5](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3a9315c5-7560-472f-9885-acb4fe2b7f89) and [fb0d1cd7](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd); [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622) and the cards behind it. None of them starts before this card's review has passed. After that the heal chain and the merge chain may run beside each other: different scripts, different smoke sections.
  - **Never beside**: [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231) and [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650). Same file and smoke section, other functions (`uncomment`, the value parser, three branches of `merge_doc`). Both are in Proposed, so this card does not wait; approved during this build, they go behind it.
  - **Beside it, freely**: [the braces run time card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5168b11b-bf31-4a85-a14c-f58a94e72d2a) (`sec_braces` only), [ed1f335f](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24), [7c75e9a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7c75e9a9-27ef-4e48-bec6-02d9c5b5b9f2) once approved, and row 3 of [the text cut](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/3e1d6a28-5620-47bc-b531-7071dbe87e14). Row 3 also recounts § Sizes: whichever lands second rebases and recounts from `wc -w`; the count settles a conflict there, never a side.
  - **Before rows 5 and 6 of the text cut**, which rewrite `merge/references/rules.md` and the heal text and move script detail to `docs/scripts/`.
- **Tier**: sonnet.
- **Review**: adversarial, one reviewer, opus. Unchanged from the shape record: the driver runs with nobody watching, and the side it picks changes for a quoted key. The reviewer runs the plain-board comparison itself and reads every `fm_get` caller for the first-to-last change.
- **Verify**:
  - The body's Verification list, each red case seen red on today's `main` in the first commit.
  - The `"#":` case above, green before and after.
  - Plain keys, each once: every existing merge and heal case passes with no edit to its expected text.
  - `tests/check-sizes.sh` and `tests/check-refs.sh` pass.
  - One gate run after the second commit, and one more after a rebase that changed anything but § Sizes. `tests/scope.sh main` is read on the branch each time: the body's list is from an older map, and `heal-descriptors.py` now names `guide_floor` too.
  - The docs lines read through against the guide version the repo `CLAUDE.md` stamps.
- **Open calls**: none
- **Back if**:
  - the three back-ifs of the first record that can still fire: a plain-key file comes out with other bytes, a read needs the first entry of a repeated key, a third Python restamp is found
  - an existing case needs its expected text changed to pass
  - the key function cannot be a mirror in each file and wants a shared module
  - row 5 or row 6 of the text cut, [77e02bc4](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/77e02bc4-69da-4ce6-a7d5-1475a11cc231) or [952c9e79](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/952c9e79-74da-49fa-be38-a12575e4c650) reaches `main` before this branch merges
  - the rebase conflicts anywhere but § Sizes and `tests/smoke.sh`
  - a file outside the body's Files table, `README.md` § Sizes and `tests/merge-case.sh` is needed
