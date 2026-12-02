# App-written fixtures

Bytes the Lanework app wrote, copied unchanged from this repo's own history of the Skills Pipeline board (`Boards/Skills Pipeline.lanework/`, `Lanework/Skills Pipeline.lanework/` before 2026-11-16). `tests/merge-case.sh <dir> appside` uses them as side B of a two-clone collision: each `*.before.md` is the base, each `*.after.md` is what the app left, and scripted edits to the same items are side A. What marks them as the app's: `modified: {at: …}` with no `by`, keys in the app's order (`kind` after `modified`, or `created` before `kind`), and a human `created` stamp with a quoted name.

Paths below are under the board folder of that commit. `git show <sha>:"<board>/<path>"` gives the bytes. Ids are commits on `main`.

| file | what the app did | before | after |
|---|---|---|---|
| `lane-rewrite.*.md` | rewrote the Shaping lane file with no `by`, adding `width: 3` | `aef92c7d`, `64531dfc-77d6-4c1d-b07f-214c4d0d7658/index.md` | `15435304`, `64531dfc-77d6-4c1d-b07f-214c4d0d7658/index.md` |
| `card-move.*.md` | the owner moved a card from Issues to Shaping under guide v120: new `order`, unstamped `modified` | `2df78e44`, `11a646f0-…/28c22261-3d84-4e72-8620-8cc2eb3c7cc2/index.md` | `d7b4f7ac`, `64531dfc-…/28c22261-3d84-4e72-8620-8cc2eb3c7cc2/index.md` |
| `card-title-edit.*.md` | retitled a card and moved it from Issues to Approved. The same commit also carries an agent's rewrite of its body, so the app's bytes and the body are one file | `3e233b24`, `11a646f0-…/4ff216a4-e8d1-4d7a-b5f4-ae4c34773e03/index.md` | `72b87dcc`, `f2d53041-…/4ff216a4-e8d1-4d7a-b5f4-ae4c34773e03/index.md` |
| `comment-posted.md` | posted an option-button answer: quoted `{name: "Rouslan Z", kind: "human"}` stamp, unstamped `modified`, `in-reply-to`, no final newline | none (new file) | `d1300afc`, `301eb20d-…/f322abdb-5f60-40c0-80df-da30b2a03b33/comments/2bbea8c7-8147-4bcc-aa8a-ce8dd41e9598/index.md` |

The `before` column is the parent of the `after` commit; each `before` file is its content at that commit, so `before` and `after` are one app write apart.

Not here: the app clearing `waiting`. Every `waiting` removal in the history was an agent's write.

Last re-copy, at guide v130: nothing replaced, all four kinds keep their bytes. The history since the v128 note (`614ff479`, 30 board commits up to `7242b80e`) holds one app write: an owner card move from Ideas to Shaping (`7ebe175b`, its removal half in `8a61c18a`), the `card-move.*.md` shape, split over two commits so not a clean copy. No committed comment carries an `ask` key or an answer to one. The app's new lane layout writes (list presentation, stack, icon colour) sit uncommitted in a working tree, so they are not a source yet; once committed they will warrant replacing `lane-rewrite.*.md`.

Earlier, at guide v128: nothing replaced, all four kinds keep their bytes. The history since the v127 note (`c1ecc2df`, 51 board commits) holds no app lane rewrite or retitle. Its app writes are owner comments (`01342c0c`, `0e42cf88`, `e8e2eda4`), the same shape as `comment-posted.md`, and one owner approval of four cards (`2fd96e40`): an unstamped `modified` on cards moved from Proposed to Approved, the same commit carrying an agent's body edits and keeping each card's `order`. A card move of the `card-move.*.md` kind, in a mixed commit, so not a clean copy and not a new shape worth pinning. Copying them would only churn the diff and the ids in `tests/merge-case.sh`.

Earlier, at guide v127: nothing replaced, all four kinds keep their bytes. The history since the v125 note (`cf77db7a`, 36 board commits) holds no app lane rewrite, unstamped card move or retitle (owner moves in that range sit inside agent commits, restamped). Its only app writes are owner comments (`c6da87dc`, `0ad4efc1`, `1e95a302`), each the same shape as `comment-posted.md`: quoted human stamp, unstamped `modified`, no final newline. Copying them would only churn the diff and the ids in `tests/merge-case.sh`.

Earlier, at guide v125: nothing replaced, all four kinds keep their bytes. The history holds no app lane rewrite or retitle after the v120 copy. It does hold newer owner card moves (`0936f00e`, `2e5855a0`, among others) and owner comments (`f1756101`, `cbf4d80b`, `25feb175`), each checked against the fixture of its kind: the same keys in the same order, an unstamped `modified`, a quoted human stamp, no final newline on a comment. Same shape, so copying them would only churn the diff and the card ids in `tests/merge-case.sh`. Uncommitted app writes in a working tree are not a source.

Re-copy at each guide-version bump (the repo `CLAUDE.md` names the step): find fresh app writes with `git log -p -- "Boards/Skills Pipeline.lanework"` and look for `modified: {at: …}` with no `by`, then replace these files and the ids at the top of the `appside` case in `tests/merge-case.sh`.
