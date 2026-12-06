---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:48:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:48:02Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the cost is the board snapshot helper in `sec_braces`, not the section's size: make the snapshot one hashing process, land it first, split nothing and narrow nothing**

- **Approach**: `bsnap` (`tests/smoke.sh`, in `sec_braces`) starts one `shasum` per file, twice per refusal check, on boards that only grow through the section. Four cases (ok 130, 132, 133, 134) took 3846 of the section's 3873 s: [per case](attachments/bb71e35c-ebe6-49c6-ae2a-a75ca82d0a92/blob.txt). The two refusal cases make about 480 snapshots around calls that take under 0.1 s. Measured on a throwaway board of 386 files: 11.9 s as written, 0.19 s as one process: [timing](attachments/baa377b7-e926-4d3e-ba2e-e963757d92ef/blob.txt). The same bytes are compared, so no case is dropped or weakened. The `sum` helper at the top of the file already has the one-process form.
- **Not**:
  - a split of `braces` by script family: the total stays, and every row would carry both halves, since both run the same scripts
  - a board per case: the boards are already shared; their growth is the cost, and it stops mattering once a snapshot is one process
  - fewer stamp values or fewer scripts in the loops, or loops run in parallel (lease timers, one comment per second)
  - narrowing `tests/scope.sh` rows: the `./references/*.md` rows do not name `braces`, so that saves none of it; a narrow row risks a false green for a few minutes. Off this card; the body's second way in goes
  - a change under `skills/`: `file-question.sh` slows with board size (1.3 s at 20 files, 7.2 s at 386, load 69), a product matter for a card of its own
- **Split and order**: one fixer, one commit, inside `sec_braces` only. It depends on none of the five fix branches. It lands before them where it can: `label-card.sh` and `post-ask.sh` rows name `braces`, so their scoped runs wait on it.
- **Tier**: sonnet
- **Review**: standard (a test helper, no product code)
- **Verify**:
  - `tests/scope.sh main` on the branch prints `static,braces`
  - `--only static,braces` under `time`, `uptime` before and after: the same 19 `ok` lines for `braces`, word for word; the seconds per case on the thread beside the table above
  - the snapshot still sees a changed byte, a new file and a removed file: a new case in `braces`, red with a snapshot that returns a constant
- **Open calls**: none
- **Back if**:
  - `braces` still takes over 10 minutes with the load average below the core count
  - an `ok` line of `braces` changes or goes
  - the change needs a line outside `sec_braces`, so `tests/scope.sh` prints `full`
  - a fix branch lands first with a change to the same lines
