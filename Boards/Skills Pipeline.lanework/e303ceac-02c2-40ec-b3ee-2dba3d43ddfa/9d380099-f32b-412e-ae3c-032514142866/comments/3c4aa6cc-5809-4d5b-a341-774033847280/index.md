---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:19:06Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:19:06Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Plan** (fixer, branch `card/guide-gate`):

- Tests first, one contiguous block per section: `sec_lint_ask` (the three gates on four boards: no guide, numberless, both files mode 000 at 130, AGENTS.md at 130 behind an unstamped CLAUDE.md; `file-question.sh` on a numberless guide), `sec_post_comment` (`post-comment.sh --ask` and `post-ask.sh` one and two `--for` on a numberless board; the v100 list refusal names the older build), `sec_discovery` (settle-question on unreadable guide files: the record answers the newer key-less `@` ask). FAIL-BEFORE at the merge-base, raw output kept.
- `lib.sh`: `guide_absent`, `guide_gate <board> <min>`, `guide_words <board>`; `key_only_asks`, `waiting_lists_ok`, `ask_handle` call `guide_gate`.
- `post-comment.sh`, `post-ask.sh` refusals print `guide_words`; the post-ask list refusal names the older build (folded wording).
- `settle-question.sh`: a guide file that exists and cannot be copied is staged empty.
- Wording: `writing.md` Older boards, `post-comment.sh` header, migrate `rules.md` and `migrate-asks.py` docstring; README Sizes rows.
- Decided: the folded card's repeated-`--for` dedupe stays out; this card's Files and the START scope name only the refusal wording.
