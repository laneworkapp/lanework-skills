---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:56:45Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:56:45Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Inventory done: 69 rows over all 36 scripts at `8197922a`; on a renamed or respelled name 18 rows act wrongly, 28 skip silently, 22 refuse or say so, and one splits.**

- **Attached**: [the table](attachments/d28e9edb-33f8-444a-b74e-d58c78381117/blob.md), with the grep commands that reproduce its lines; [the run log](attachments/f72c1adb-2951-428a-9a8e-4b6dc4966010/blob.txt), 43 cases on 53 throwaway boards; [the cases](attachments/9ba667cb-fd53-42f3-9558-aa91a8e7e4b5/blob.sh).
- **Evidence**: G1 to G6 print 289 lines at `8197922a`; every line cited in rows 1 to 69 is among them. The worktree's `git status` is empty.
- **Corrects the first look**: `frontier.sh` with `Resolved` renamed lists the dependency as waiting, and with the three listed lanes renamed prints empty sections. `arm-pass.sh` with `Approved` renamed arms nothing; passed as an agent lane, it arms every card.
- **Added**: an `Approved` lane written `approved`, or with no `kind` key, drops the `start-card.sh` gate (run). A renamed `none` lane prints `unmarked` (run).
- **Corrects the card's premise**: `.schema/HEAL.md` names `tracker` with the other four. It stays in the table as the card rules.
- **Decided**: the relation words `depends-on` and `supersedes`, the `claimed` key and the ask's `Why now` lines are out, as stated by the guide or a key.
- **Back-if, read as not fired**: no renamed-name case writes to another lane or card, or removes content. Row 66's title drop needs no rename and is [already filed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/51892f02-9b74-4df2-af36-12b47bd1c7ca).
- **Not a row**: the second actor sentence on Shaping comes from the uncommitted `pipeline-lanes.md` edit, and belongs to the card that owns that edit. That card was not identified here.
- **Not verified**: rows marked `read`. No smoke run: no file changed.
