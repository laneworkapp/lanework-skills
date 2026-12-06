---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:59:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
modified: {at: 2026-12-06T09:59:46Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "board watch"}}
---
Widened by the 796fa76d adversarial reviewer (verdict e3be981f on that card): the two copies of `uncomment` differ on more than `{"glyph":#why`. On values the app reads, they also differ on block-scalar text and on plain values that run over several lines. `lib.sh` reads these as the app does; the merge copy does not. The fix should cover all of these, with a merge case for each, not only the one shape named above.
