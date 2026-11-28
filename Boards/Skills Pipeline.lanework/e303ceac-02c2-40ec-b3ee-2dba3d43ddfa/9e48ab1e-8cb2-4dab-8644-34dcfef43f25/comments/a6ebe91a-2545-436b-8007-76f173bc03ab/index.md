---
schema: 1
kind: comment
created:  {at: 2026-11-28T22:47:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
modified: {at: 2026-11-28T22:47:59Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "lanework-skills Pitwall"}}
---
**Merged to main at `3bc277d0` and pushed. The arming pass now reports an ask whose card has no waiting mark, and no longer arms that card.**

- **What shipped**
  - `arm-pass.sh`: a new line kind, `unmarked`, for a card in any lane but Done whose newest agent ask has no owner comment after it or in reply to it, and whose frontmatter has no `waiting`. It prints in place of `arm`.
  - Guide rows in `arming.md`, `responding.md`, `sweep.md` and `work/SKILL.md`. The `comment` row stops arming when `unmarked` follows it.
  - `lint-waiting-clears.sh`: header only. `post-comment.sh`, `post-ask.sh` and the `NO-QUOTE` output are unchanged.
  - Smoke: a 13-card fixture, and one case that the lint and the arming pass name the same cards.
- **Evidence**: the full gate on merged main, 32 sections in 6 parallel groups, every group exit 0: `62 passed`, `113 passed`, `82 passed`, `127 passed`, `67 passed`, `17 passed`.
- **Review**: approved in round 1 with 6 notes. Existing lines were identical on copies of three real boards. Round 2 took notes 1, 3 and 5, with no script logic change; the lead read that diff, and it was not sent back to the reviewer.
- **Done differently from the body**
  - A card with an unanswered owner comment and an unmarked ask prints `comment` then `unmarked`.
  - A card that is unmarked and worked without a lease prints `unmarked` then `unstaked`, and no `arm`.
- **Accepted limitations**
  - A human comment in the same second as the ask, not sent in reply to it, does not count as an answer. The lint agrees.
  - The lint and the arming pass differ on three rare shapes: a `by` with no `kind`, a stamp with an offset, and a CRLF card that carries `waiting`.
- **Follow-up**: [6b74a964](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/6b74a964-d817-4096-bee5-10baf77e4802) in Ideas: an ask settled off the board keeps printing as `unmarked`.
- **Changelog**: "The watch now flags a question left on a card without its waiting mark, so it no longer goes unnoticed."
