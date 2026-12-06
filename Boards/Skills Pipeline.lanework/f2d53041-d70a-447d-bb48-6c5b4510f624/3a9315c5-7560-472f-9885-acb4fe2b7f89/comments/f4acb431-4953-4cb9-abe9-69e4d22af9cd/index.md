---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:43:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:43:28Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the restamp changes the `modified` entry and no other byte; a file that is not UTF-8 is restamped the same way, its bytes kept**

- **Measured**: main's `restamp` called directly on bytes, [the runs](attachments/85c8041b-987d-41c1-8c40-a650c22012f5/blob.txt). CRLF comes out LF, a mixed file too. `\xff` and `\xe9` come out as U+FFFD. A file ending at its closing `---` gains a line end. Nothing else rewrites an `index.md` this way: the driver's merge keeps CRLF and refuses bytes that are not UTF-8.
- **Approach**: one rule, byte for byte. The output is the input with the lines of the `modified` entry replaced by the one stamp line, or that line added before the closing `---`. The new line takes the line end of the frontmatter's opening line. Bytes that are not UTF-8 pass through as they are. It beats leaving such a file unstamped: the card is already in the trash, the stamp is its place there, and the validator fails the file either way.
- **Not**:
  - Converting the whole file to one line end, as the driver's merge does for a mixed file. A restamp is not a merge.
  - The byte-order mark case: returned as it is, as today.
  - A refusal, as [the post-ask fix](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) has it: the move is done before the restamp.
- **Split and order**: one worker. On one branch with [the `kind: lane` card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fb0d1cd7-f418-483e-8a94-5192fa1a3fbd), one smoke run for both. After [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be), then [388cb34b](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711), which changes how `restamp` finds its key. Before or after [5f8521cb](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/5f8521cb-69b5-40b9-ba92-080647b97622), never beside it. It depends on none of the five fixes in build; the branch starts from main after they merge. Files: `skills/merge/scripts/lanework-merge.py` (`restamp`), one clause in `merge/references/rules.md` (the trash-arrival row), `docs/scripts/merge.md`, `tests/smoke.sh` (`sec_merge`).
- **Tier**: sonnet to shape, sonnet to build
- **Review**: adversarial, with the batch. The pass writes into a repository.
- **Verify**, red first, on `restamp` and on one trash arrival through the pass: for a CRLF file, a file with CRLF frontmatter and an LF body, a body holding `\xff`, and a file ending at `---`, with and without a `modified` entry, the output differs from the input in the `modified` lines only. The CRLF card passes the validator. Green before and after: an LF file in UTF-8 comes out as today, the timestamp aside.
- **Open calls**: none
- **Back if**: the rule cannot hold without changing `split_doc` or `join_doc` for their other callers; another write in the script is found to change line ends or bytes; 388cb34b lands a `restamp` that already keeps them.
