---
schema: 1
kind: comment
created:  {at: 2026-12-06T07:13:22Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T07:13:22Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built on `fix-restamp` at `7b6d244c`: the seven restamp awks match `order` and `modified` through `fm_key`; red then green.**

- **Commits**: `7fe5ee5b` tests, `bd3ce6b1` fix and docs, `7b6d244c` one fixture correction. Tests were seen red on unchanged source before the fix.
- **Fail before** ([fail-before.txt](attachments/cbbd5679-7128-4a9d-933f-d7e6a7729a48/blob.txt)): `plan`, `discovery`, `board_writes` and `lease` fail on every spaced, quoted and block spelling, on the plain-plus-spaced `order` pair, on two `waiting` lines from `post-ask.sh`, on the plain block `modified:` through `resolve-ticket.sh` and `settle-question.sh`, and on a CRLF `--resolution` (2 lines with a CR). The CRLF-card refusals pass before and after.
- **Pass after** ([pass-after.txt](attachments/a4ef3bbe-13f6-478c-93c0-b0a2bac505eb/blob.txt)): `static, discovery, plan, board_writes, headers, lease`, 191 passed. `bash tests/scope.sh --check` exits 0. `tests/scope.sh main` names `full` (`lib.sh`); the full run is not done here.
- **Plain boards** ([plain-boards.txt](attachments/83034bb6-e355-45f7-8266-2f40df7efa4e/blob.txt)): the seven scripts write the same bytes before and after on plain boards, timestamps and uuids aside, and `read-board.sh`, `arm-pass.sh` and `frontier.sh` print the same. `FM_KEY_AWK` has the same checksum before and after.
- **Non-UTF-8 byte** ([bytes-and-comment-lines.txt](attachments/e1e3c6ed-d9be-4f22-91b8-2420d427ff48/blob.txt)): under `en_US.UTF-8`, a byte in the frontmatter or body gives the same exit code before and after for all five writers tried, so `fm_key` adds no failure. The old and new awks both stop on a bad byte in a frontmatter line.
- **One difference from a plain one-line card, measured**: an indented comment or blank line directly under a one-line `order:` or `modified:` is now dropped by `claim-ticket.sh`, and by `resolve-ticket.sh` and `settle-question.sh`, which share its rule. `move-card.sh` already dropped it. The cases are `comment-under` and `blank-under` in the attachment; `resolve-ticket.sh` and `settle-question.sh` are not run on them, only `claim-ticket.sh`.
- **Validator refusal**: the board validator refuses a quoted key with a blank before its colon (`"order" : 7`). The card's cases (`order : N`, `"modified": ...`, `modified : ...`) are all accepted, so the case stays reachable. The fixture uses `'order': 7` for the single-quoted form.
- **Owed**: the full smoke run, adversarial review, the closing record linking the two follow-up cards, `CHANGELOG.md`.
