---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:23:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:23:46Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: each script takes the fix in its own key reader, not in the restamp; in the merge driver that reader is `split_doc`, which also decides which side is later**

- **Approach**:
  - **One key rule, `fm_key`'s from `lib.sh`, mirrored in each script.** The text before the first colon, blanks before the colon dropped, one pair of quotes dropped, a line that starts with a blank never a key. A small function in each file, its comment naming `fm_key`, as `scalar` names `yaml_scalar` today. No shared Python module.
  - **`heal-descriptors.py`**: `render` tests `modified` by that rule. Every matching line becomes the canonical stamp and takes its block lines with it, as the plain key does today.
  - **`lanework-merge.py`: the fix is in `split_doc`, not in `restamp`.** `split_doc` names every key the driver reads. Run: with `"modified":` on the later side, `later` answers `ours`, and the merged file holds two `modified` keys. A matcher in `restamp` alone leaves that. With the rule in `split_doc`, `restamp`, `later` and every per-key rule follow.
  - **Lines stay as written.** The rule changes the name a line is filed under, never its bytes. Only `restamp` writes the canonical `modified:`.
  - **A key repeated on one side reads from its last entry**, as the app and the validator read it. It is in because the files this defect already wrote hold `"modified": <old>` above `modified: <new>`. Under the wider rule those are one key twice, and a first-entry read would take the stale stamp. No collapse: today a repeat comes out as the first entry on both lines (run: `order: 1` twice from `1` and `2`), and it then comes out as the last on both.
  - **The body names the third shape**: the merge picks the wrong side, beside the second key.
  - **Follow-up cards**, both in Issues, linked from the closing record:
    - `restamp` writes a CRLF `index.md` back with LF, and a byte that is not UTF-8 as U+FFFD (both run). `merge`.
    - `heal-descriptors.py` reads `title`, `order` and `kind` in the plain spelling only. `heal`.
- **Not**:
  - Not the `title`, `order` and `kind` readers of `heal-descriptors.py`. A lane they miss gets no change and no write. Their own card.
  - Not `restamp`'s line ends or its decoding. Real, and other defects.
  - Not decoding an escape or a colon inside a quoted key: the limit `fm_key` accepts.
  - Not the comment inside a brace value. That is [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be), in the same function.
- **Split and order**: one worker, one branch. Tests first in their own commit, red. Never in parallel with [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be): both change `split_doc`, so they land on one branch or one after the other. It depends on none of the five fixes now in build. They share `tests/smoke.sh` only, so the branch starts from main after they merge.
- **Tier**: sonnet to shape, sonnet to build.
- **Review**: adversarial. Trigger: this record asks for it. The driver writes into a repository with nobody watching, and the side it picks changes for a quoted key.
- **Verify**, each red first unless marked:
  - `heal-descriptors.py --apply` on a throwaway board, a lane with `modified :` and one with `"modified":`, one-line and block: exactly one `modified`, canonical, and the validator passes.
  - A merge whose later side carries `"modified":`: that side's state wins and the file holds one `modified` key.
  - A trash arrival the pass restamps, the card carrying `"modified":`: one `modified` key.
  - A side holding `"modified": <old>` above `modified: <new>`: judged by the new stamp.
  - A plain `order` written twice on every side: the last value on both lines after the merge.
  - Plain boards, green before and after: every existing merge and heal case writes the same bytes.
  - The proposal names the smoke sections; `tests/scope.sh main` decides the run.
- **Open calls**: none
- **Back if**:
  - the key rule in `split_doc` changes what a merge writes for a file with plain keys only
  - a read in the driver turns out to need the first entry of a repeated key
  - a third Python restamp of `modified` or `order` is found
  - [fe2768fd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) is shaped to replace `split_doc` rather than amend it

Evidence: [the runs](attachments/a5a4be34-00ea-4c45-84ab-f8521dbd4d2d/blob.txt).
