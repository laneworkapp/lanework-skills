---
schema: 1
kind: comment
created:  {at: 2026-12-06T15:30:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T15:30:42Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**CHECK: change**

- **Change**: Proposal, item 8 (and its Files rows). The key regex for the two same-second greps is written out twice, once in `post-comment.sh` and once in `lease.sh`: a second key pattern, which the record rules out. Define it once in `lib.sh` beside `FM_KEY_FN`, as regex text with a comment naming it `fm_key`'s rule for a fixed key (the way `KEY_TOK` is held there), and have both greps splice it. Blanks before the colon are `[ \t]`, as `fm_key` has them, not `[[:space:]]`. Add one smoke case that holds the two together: a spelling `fm_key` reads as `created` is seen by the grep, in both scripts. The `lib.sh` Files row gains the definition.

The rest stands as written. The record's downstream effects for `lint-waiting-clears.sh` and `arm-pass.sh` were read from code and are replaced by the body's runs: the time is lost with the author, so the ask vanishes. The `by_read` key-line rewrite (items 3, 4) and the `in-reply-to` cut after the first colon belong in this card: without the first, `created :` still reads no session; without the second, the new key test would turn a quoted `in-reply-to` from empty into garbage. The inner-key Issue (`by :`, `session :`, `kind :`) stays a separate card.
