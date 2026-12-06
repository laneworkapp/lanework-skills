---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:35:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:35:56Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: one rule for a value the merge cannot union (later side's lines, the earlier side's key kept on the board, a stop), comments stay in the rewritten key, and the reader does not grow**

- **Approach**:
  - **Cannot be read, one definition**, for base, ours and theirs: the value does not parse; or is not the type its key takes (`labels`, `reactions`, `config.labels`, a kind's `values`: a list; `config`: a mapping); or holds an anchor, alias, tag or block scalar anywhere. Today the last is rewritten as a string (`kind: "*k"`).
  - **Then**: no union. The later side's lines byte for byte, ties ours. The earlier side's key lines whole in the merge comment, in a fence, as `ask` has it, and the merge stops. A board's `config` has no thread: inline under the body's merged-from heading, as a board title, no stop.
  - **An absent key reads as empty**, for `labels` and `config` as for `reactions` today, so the union runs. Measured: a side that removes its last label loses the other side's addition, or gets its removal undone.
  - **Comments in a key the merge rewrites stay in the file**: own lines straight under the rewritten key, 3-way by text as labels are. No loss line, no stop. They beat a loss line because a board has no thread, and a stop for a comment would put every merge of an annotated key through the pass.
- **Not**:
  - Teaching the reader the dash-line and line-below shapes. The guide's writer forms hold neither, the board's heal rewrites both, and the rule above keeps their text.
  - A loss line for `order`, `waiting` or any other key: state, later wins, by `rules.md`.
  - Changing `--quiet`: the inner merge drops losses by design.
- **Split and order**: one shaper, one worker. Third on `lanework-merge.py` and `sec_merge`, never beside the other two: after [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) (its comment pass says what a comment is; its `rules.md` line on an unreadable value is the one amended here) and after [the restamp card for the Python scripts](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) (`fm_get`, key names). Depends on none of the five fixes in build; four hold `tests/smoke.sh` edits, so the branch starts from main after them. Files: the script, `merge/references/rules.md`, `docs/scripts/merge.md`, `tests/smoke.sh`. The body's What is wrong takes the attachment's first block.
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial. The driver runs with no agent present, and this changes when it stops.
- **Verify**, red first, on `merge_doc` and the driver:
  - Every case in the attachment: each label, reaction, kind and comment either side added is in the merged file or in a loss text. None is gone.
  - A value that cannot be read: later lines byte for byte, the earlier key in the loss text, driver exit 1. No alias, tag or block scalar written as a string.
  - A board `config` that cannot be read: the earlier lines under the merged-from heading, and the validator passes.
  - A commented key, both sides adding: comments kept, exit 0, a second merge writes the same bytes, the validator passes.
  - Green before and after: files the app wrote merge to the same bytes.
- **Open calls**: none
- **Back if**: the definition makes a value the app writes unreadable (a stamp, a label entry, a `config`); a comment under a rewritten key changes how the validator or a reader takes the file; the merge reader card lands a different comment rule or path for an unreadable value; a loss is found on a key outside these three.

Evidence: [the runs](attachments/57bbe615-8d83-4a45-8651-50897d76ef97/blob.txt).
