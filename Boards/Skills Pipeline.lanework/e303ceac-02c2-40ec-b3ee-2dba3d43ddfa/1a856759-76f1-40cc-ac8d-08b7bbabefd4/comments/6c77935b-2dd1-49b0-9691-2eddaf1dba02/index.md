---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:39Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:39Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the dead `combining(c) == 9` clause is gone from `inexact()` in `migrate-asks.py` and the docstring names the virama under `extends()`; behavior is unchanged, merged to main as `a332a10f` (reviewed as `a80eefd3`).**

- **Evidence**: [the build record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4/18167676-0a20-4e1a-9726-10ee5f59c6c2), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/1a856759-76f1-40cc-ac8d-08b7bbabefd4/d8683b50-5f5e-4db7-a3a1-b264938d3408). Nothing fails before, so the build record holds the proof: old and new `inexact()` give 0 differences over all 1114112 code points, and the reviewer repeated it on three other Python versions with a positive control.
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/29adda9d-bb79-4edf-922b-3805f8023162/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: none
- **Not verified**: none
