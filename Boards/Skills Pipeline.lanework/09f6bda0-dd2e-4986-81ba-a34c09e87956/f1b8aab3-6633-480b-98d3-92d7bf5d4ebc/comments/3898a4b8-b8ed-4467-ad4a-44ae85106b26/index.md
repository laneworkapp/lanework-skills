---
schema: 1
kind: comment
created:  {at: 2026-11-29T03:19:39Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T03:19:39Z, by: {name: claude, kind: agent, model: claude-opus-5-5, session: "lanework-skills fixer"}}
---
**Built on branch `heal-v9` at `d052462a`: the port is at heal v9 and agrees with the app healer on all 18 fixture cases and all 92 fit cases.**

- **Version and stamp (measured)**: `HEAL_VERSION = 9` in `heal-board.py`. The repo `CLAUDE.md` now says `lanework-heal v9`, and the guide stamp is still v122. The new parts were copied from the app's own code, function by function: `heal_filter` (H18 and H19), the H20 helpers (`stack_fit`, `stack_settings`, `respelled_stack` and the others), `heal_stacks`, `put_write`, `Doc.last`, the stack constants, the lane list kept in `heal_file`, the board pass after every file in `main`, and `import math`. The file walk already gave lanes the `lane` role.
- **Fail-before (measured)**: with the new smoke cases and the v6 port unchanged, `heal_board` stopped at `heal check failed: H18/both-keys-left-as-written: the dry run lists {"repairs": [], "skips": []}, expect.json {... "skips": ["a0000000-.../index.md"]}`. A per-case run against the v6 port passed 1 of 18 cases (`H20/in-range-stack-untouched`, which expects no change). The fit check failed with `AttributeError: module 'hb' has no attribute 'stack_fit'`.
- **18 fixture cases (measured)**: every case gave the same three results: the dry run equals `expect.json`, the tree equals `after.lanework`, and a second `--apply` changes nothing. H18: both-keys-left-as-written, days-and-weeks-rewritten, hours-and-minutes-become-one-day, no-reading-left-as-written. H19: has-attachments-spellings-become-true, no-attachments-spellings-become-false, no-reading-left-as-written, other-clauses-ride-through. H20: block-stack-compacted-then-fitted, break-splits-two-stacks, collapsed-lane-and-a-lone-lane, fits-110-and-90-as-5-and-4, in-range-stack-untouched, key-line-comment-kept, legacy-flag-members, stack-written-twice-left-as-written, three-lane-stack-and-an-unreadable-weight, unreadable-lane-leaves-the-stack. Smoke: `ok 11 - heal: the app's 18 fixture cases ...`.
- **92 fit cases (measured)**: `stack_fit` answers 92 of 92, and the stack constants equal the fixture's `range`, `tolerance` and `exactLimit`. Smoke: `ok 12 - heal: stack_fit answers all 92 ...`.
- **Agreement with the app (measured)**: the app healer was exported from app `main` with `git show` and run on its own copies of each `before.lanework`. On all 18 cases its dry-run output is byte-identical to the port's, and the healed trees are identical. There is no stamp-spacing difference, because no stamp line is rewritten in these cases. The app healer also answers 92 of 92 fit cases.
- **Fixtures (measured)**: 144 fixture files plus `stack-weight-fit.json` were copied with `git archive`, and each one `cmp`s equal to `git show main:<path>` on the app repo. They were read before copying and are synthetic: `a0000000-…` ids, the agent name `claude`, `model: fixture`, no paths or hosts. `tests/fixtures/heal/README.md` names the source paths and the app commits: main `8b9c0342f`, with H18 at `ffe172f0f`, H19 at `5ad439269`, H20 at `bd5780c0d` and the fit at `8712371e6`.
- **Existing cases (measured)**: all the earlier `heal_board` cases pass unchanged on the v9 port. In the gate, the side-by-side cases were skipped with the note `the board's healer is at heal v5`: this branch's committed Skills Pipeline healer is v5, and the v9 healer sits only in the main checkout's working tree. A separate run with `SMOKE_BOARD_HEALER` pointing at the exported app v9 healer ran them, and they passed: `smoke: 19 passed (sections: heal_board)`, with the lines `(the same call as the board heal v9)`.
- **Sizes (measured)**: `bash tests/check-sizes.sh` printed `59 rows, 0 wrong`.
- **Gate (measured)**: the two smoke runs ran at the same time, and each exited 0. The first printed `smoke: 49 passed (sections: heal_board, label_kinds, versions, heal_descriptors)` and the second `smoke: 35 passed (sections: static, founding, headers, release_gate, cite_as, usage_guard, plugin)`.

**Different from the card**

- `writes.md` § Healing listed the rules up to H17, so it gained H18 to H20 in one sentence. Its README Sizes rows changed to match: 2,514 words for `writes.md`, and 5,952 for the lanework total and summary row.
- The fixture README states which app commits the files came from.

**Not checked**

- The full smoke was not run (its `braces` section takes over an hour).
- The app's Swift healer was not run.
- Side-by-side against the Skills Pipeline board's own committed healer: it is v5 on this branch, so those cases were skipped there.

**Changelog draft**: The board healer now converts retired lane filter spellings and fits stack weights above 12 into 1 to 12, matching the app.
