---
schema: 1
kind: comment
created:  {at: 2026-11-29T04:18:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T04:18:25Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**guide-v125 at afa0dfe5: GREEN, nothing pushed.** Branch guide-v125, one commit on top of the Active-move commit.

Done when:

- Line 28 of board-kinds.md names `days`, no duration form. Measured: the grep for a duration form in that file finds nothing, and the line reads "(newer, `days: 2`)". Read against the v125 guide's lane filter text, which gives `{by: modified, op: newer, days: N}`.
- Repo CLAUDE.md says `lanework-agent-guide v125`; heal and schema stamps untouched. Measured: smoke `versions` check 44 passes.
- Fixtures README names source commits and the guide version of this re-copy. Measured: README now says "Last re-copy, at guide v125".
- Full smoke: not run, as instructed. Gate subsets below.

Fixtures (all four KEPT, none re-copied):

- lane-rewrite.*: no app lane rewrite committed after the v120 copy (scan of every `index.md` in the board history since then for `modified` with no `by` found only cards and comments). Kept. cmp against `git show aef92c7d` and `15435304` (old `Lanework/` path): equal.
- card-move.*: newer owner moves exist (`0936f00e`, `2e5855a0`) with the same shape (changed `order`, unstamped `modified`). Kept, copying would only churn. cmp against `2df78e44` and `d7b4f7ac`: equal.
- card-title-edit.*: no newer committed retitle. Kept. cmp against `3e233b24` and `72b87dcc` (old path): equal.
- comment-posted.md: newer owner comments `f1756101`, `cbf4d80b`, `25feb175` have the same shape (quoted human stamp, unstamped `modified`, no final newline; `cbf4d80b` also carries `in-reply-to`). Kept. cmp against `d1300afc` (old path): equal.
- No fixture changed, so the `appside` ids in tests/merge-case.sh and the scripted side-A edits are unchanged. Smoke merge case 7 passes.

Gates (worktree root, exit 0 each): check-refs "270 references, 0 missing"; check-sizes "59 rows, 0 wrong" (no Sizes row moved); smoke merge,label_kinds,versions,release_gate "49 passed"; smoke static,headers,usage_guard,cite_as,plugin "21 passed". `release_gate` printed: "the stamp (lanework-agent-guide v125, lanework-schema v1) is not behind the board's guide v114 and schema v1" (the worktree's committed board is older than the stamp, so no ahead-of-stamp note here). The merge section also printed FAIL duplicate-identity lines from validator output inside case 11, which still passed (expected output of that case).

Different from the card: the card expected a re-copy; every newer write has the same shape, so the README says kept instead. Its Verified-by line "no guide drift note in full smoke" was not run.

Not checked: full smoke; release_gate against the on-disk v125 board guide (main checkout); app-side behavior.

Changelog draft: Board skills now describe the Done lane's recent-days filter with the app's `days` form.
