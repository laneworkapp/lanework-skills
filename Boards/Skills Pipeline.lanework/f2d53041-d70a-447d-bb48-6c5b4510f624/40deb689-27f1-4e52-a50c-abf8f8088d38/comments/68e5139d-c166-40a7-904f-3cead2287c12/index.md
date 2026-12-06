---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:30:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:30:04Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: write the reserved handle as `anyone` whatever case was typed; do not refuse**

- **Approach**: in `skills/work/scripts/post-ask.sh`, fold a `--for` value that equals `anyone` ignoring case to `anyone` in `FORS` itself, in the shape loop where `ANY` is set and before the dedupe. One fold then reaches every place the handle is written: the ask key's `for`, the card's `waiting.for`, and the `@anyone` the old form puts on line 1. The script already reads `Anyone` as the reserved handle (the give-it-alone rule), so the meaning is not in doubt and a refusal would only cost a retry; the guide spells the handle one way, `anyone`, and what is written should not rest on a reader ignoring case. The header line on `--for` says so.
- **Not**: refusing other spellings. The signer-name refusal (`RESERVED_NAMES`, any case) is no precedent: it refuses a misuse, this is a correct use spelled differently. Not lower-casing people's handles: the first spelling is kept, as [post-ask refusal misplaces the fault and a repeated --for handle is not removed](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/0e46e0a5-4bd0-4041-ba21-8a5996a17cc7) settled. Not folding `human` or `operator` to `anyone`: the guide gives them that reading in `waiting` only, and as `--for` values they stay handles. Not rewriting a body's own `@Anyone` (old form, no `--option`): the body is written byte for byte. Not `ask-key.py`: the fold belongs where the flag is read, so the key and `waiting` cannot differ.
- **Split and order**: one worker. No dependency on the five fixes in flight, but [a13bc5a9](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/a13bc5a9-9063-43b4-af04-680b557a5cdc) (non-UTF-8 post-ask) edits the same script and the same smoke section, and [ae1637dc](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) (restamp keys) may: build this after they land, or batch it onto their landing branch.
- **Tier**: sonnet
- **Review**: standard
- **Verify**: new cases in `tests/smoke.sh` `sec_post_comment`, failing before and passing after. `--for Anyone` and `--for ANYONE` on a board at the key gate: the comment holds `  for: anyone` and the card `waiting: {for: anyone,`, with no `Anyone` in either file. `--for Anyone --option ...` on a board below the key gate: line 1 opens `@anyone`. `--for Anyone --for anyone`: one handle, written `anyone`, exit 0. `--for Anyone --for kim`: still exit 2, nothing written. `--for Kim`: still written `Kim`.
- **Open calls**: none
- **Back if**: the fold cannot sit in the shape loop without changing what the dedupe or the give-it-alone rule do today; or a13bc5a9 or ae1637dc changes how `FORS` reaches the key or `waiting`.
