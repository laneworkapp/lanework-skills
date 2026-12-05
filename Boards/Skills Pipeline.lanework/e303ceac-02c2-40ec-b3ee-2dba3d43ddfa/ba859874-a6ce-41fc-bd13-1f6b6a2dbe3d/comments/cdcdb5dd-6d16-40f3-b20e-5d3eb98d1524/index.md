---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:05:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
modified: {at: 2026-12-05T16:05:55Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5}}
---
**Plan: the lost-ask line gets a second form for a winning side with no `ask`; the first stays byte for byte.**

- **Test first**: one new card in the all-rows case of `tests/merge-case.sh` (side A edits the question, side B removes it later), run red on the unchanged script in merge, rebase and nodriver.
- **Fix**: the `ask` branch of `merge_doc` picks the sentence by whether the winning side holds the key.
- **Also**: delete the second `OURS` line in the test.
- **Not**: no change to `rules.md`, `docs/scripts/merge.md`, which side wins, or the fence label.
