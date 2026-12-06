---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:48:39Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:48:39Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done: the `migrate-asks.py` gate verdict no longer depends on what `lib.sh` prints, and a `lib.sh` lacking `guide_version` or `key_only_asks` is refused as a broken install, merged to main as `a7a461dd` (reviewed as `3b270f68`), cases red first as `57efd75f`.**

- **Evidence**: [the build record, fail-before and pass-after](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/cae00a28-0a65-402b-bcc7-fa97f8298b02), [the verdict](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ef63fe29-fb6d-417b-bd15-a4ab5a54f399/257668fa-7779-4d0f-9540-b2985d539099)
- **Since the verdict**: rebased onto main with the rest of the batch; one full smoke run on it, `smoke: 647 passed`, rc=0, [the run log](attachments/ee8c2344-eccb-46ac-ad03-2842a292527d/blob.log). The first attempt failed only in `commit_board` because it ran under `nohup` (follow-up [23cf8bee](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/23cf8bee-4d5a-41f5-9950-68176f1c6428)); the closing run is the third and is not under `nohup`.
- **Follow-ups**: the reviewer's notes, left as sentences, no cards. A guide stamped with a number at or over 2^63 gets the `lib.sh` refusal instead of the below-the-gate line, because bash 3.2 cannot compare it; both refuse and write nothing. `int()` raises where `isdigit()` passed, so a hand-edited `ASK_KEY_ONLY_GUIDE=²` gives a traceback; `isdecimal()` or an ASCII check would close it. No smoke case pins a `lib.sh` lacking `guide_version` on a board with no guide file, which now refuses where it used to convert. The cause list at `rules.md` line 57 does not name every case the refusal covers.
- **Not verified**: none
