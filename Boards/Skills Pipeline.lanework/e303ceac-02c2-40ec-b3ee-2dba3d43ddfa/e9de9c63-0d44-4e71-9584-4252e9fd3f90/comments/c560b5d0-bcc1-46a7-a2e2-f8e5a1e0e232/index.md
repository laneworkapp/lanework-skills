---
schema: 1
kind: comment
created:  {at: 2026-12-06T14:58:10Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T14:58:10Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**SHAPED: Build. Body written; one fault in the plan is wider than stated, one gap left out**

- **Recommendation**: Build, one worker, one branch, sonnet, standard review. Red cases in their own commit first. Nothing depends on an unmerged branch: `FM_KEY_FN` is in `lib.sh` on main.
- **Counsel's repro held** on throwaway single-file cards, main `4cbe68b5`: `modified :`, `"modified":`, `'modified':`, `"created":`, `waiting :` and block `"waiting":` in 2099 print nothing; a block `"modified":` under a plain `created:` prints `created.at`.
- **Found wrong or missing in the plan**:
  - The wrong-field fault is wider than quotes. A key with an underscore (`my_key:`) also fails the old `[A-Za-z-]+` pattern, so an indented `at:` under it is read under the key before it: a false `modified.at` finding. The same fix closes it. The body carries it as a case.
  - An empty `waiting :` fails the validator on its own, so that silent case guards against a crash, not against a card the validator passes.
- **Prototype** in a throwaway copy of the script: `"$SHOW_NAME_AWK$FM_KEY_FN"`; the reset is a line not starting with a blank, `#` or a list dash that has a key by `fm_key`; the flow test is `fm_key($0) == key` plus a `{` after the first colon. Every wanted line printed, plain and past cards printed as on main. No `lib.sh` edit.
- **Left out, needs its own Issue** (the session files it): the inner keys of a stamp in a quoted or spaced spelling (`{"at": ...}`, `"at":`, `at :`). The validator passes all three and `top` and the block-line read miss them. Counsel keeps the block-line read as it is, so it is not folded here. Run on three such cards: silent.
- **Order**: [the waiting and claimed keys card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ed1f335f-55cc-4826-a067-fe3073866b24) shares `docs/scripts/work.md` and `tests/smoke.sh`, in different sections, and no script. Either may land first; the second rebases. The follow-up for the four comment readers is linked from the body: [e38bfe6a](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/e38bfe6a-8ae7-407c-9dc6-8e8832c74b99).
- **Open calls**: none.
