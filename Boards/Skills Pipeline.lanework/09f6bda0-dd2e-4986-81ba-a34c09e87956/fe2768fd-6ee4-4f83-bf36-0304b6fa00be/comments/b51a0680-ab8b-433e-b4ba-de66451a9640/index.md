---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:23:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:23:31Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the merge's own reader takes comments out as the app's parser does; nothing waits**

- **Measured**: main's `lanework-merge.py`, `parse_value` and `merge_doc` called directly on strings. No git, no driver run.
  - A merge does write the wrong key. Each side adds a label to a card whose entry reads `{text: a, # why` with `kind: …}` under it: the merged `labels` holds `{text: "a", "# why kind": {…}}`. The entry has lost its `kind`.
  - The same on a board's `config`: `{type: prio, # the scale` with `single: true}` under it is written as `"# the scale single": true`. `board_singles` reads the same value, so the kind stops counting as single.
  - A `#` straight after `,` or `{` gives the same wrong key. `reactions` too.
  - `{a: 1 # why` with `b: 2}` under it reads as `a` alone: `b` is dropped. libyaml refuses the value.
  - A second fault in the same reader, on one line: a quoted scalar with a comment after it. `type: "skill" # c` under a block `config` is written as `type: "skill\" # "`. `title: "abc" # note` reads as `abc" # not` in a loss line and in the report.
  - A comment holding `}` or a comma: the value does not parse, and the later side's lines are kept whole.
  - A comment on a line of its own, and one after a one-line value, are read rightly.
- **Approach**: read it rightly, by the rule ruled on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc). Inside a flow value a `#` outside quotes opens a comment at the start of a line, after a blank, or straight after `{`, `[` or `,`. The comments come out line by line, before the lines are joined. A plain value holding `: ` inside `{…}` is refused. A comment after a quoted scalar is read as a comment. All measured against libyaml 0.2.1 through Ruby.
  - Both faults are this card: one reader, one set of cases. The title and the first line widen to "a comment in a value" to cover the quoted scalar.
  - A value that cannot be read after that takes the path it takes today: the later side's lines, byte for byte. No wrong key is ever written.
  - The reader stays inside the merge script, as a second copy of the rule. The script is copied alone into the clone's git dir and can load nothing beside it.
- **Not**:
  - Calling `uncomment` in `lib.sh` or `heal-board.py`: the installed copy has neither.
  - Refusing every commented value: a value the app reads well would lose the union of both sides' labels.
  - Waiting on the app's healer or on the heal port: this reader is no port, and a merge writes the wrong key by itself.
  - Deciding here what happens to the comment once the key is rewritten. See Split and order.
- **Split and order**: one shaper, one worker.
  - Depends on none of the five fixes in flight: none touches `lanework-merge.py`. Two of them edit `tests/smoke.sh`, so this branch rebases.
  - Before or after [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc), in either order.
  - A new card in Issues under `merge`, linked from this body, not built here: a merge loses text from `labels`, `reactions` or `config` with no merge comment. Two measured cases. A merge that rewrites the key drops every comment in it, trailing or on its own line, today. A value that cannot be read keeps the later side's lines, and a label the earlier side added is gone with no loss line and no stop. Both break the stop-on-loss rule in `merge/references/rules.md`.
  - Accepted, and stated under Risks: once read rightly, the comment inside the value is dropped by a rewrite like the others, until that card lands.
  - Files: `skills/merge/scripts/lanework-merge.py`; `skills/merge/references/rules.md` (one line: what a value that cannot be read gets); `docs/scripts/merge.md`; `tests/smoke.sh`.
- **Tier**: sonnet
- **Review**: adversarial. The driver runs on every pull with no agent present, and what it reads wrong it writes into the board.
- **Verify**: cases on `merge_doc` or the driver, on throwaway files. The expected readings are written out in the case, as libyaml gives them. They are not taken from `heal-board.py`, which reads these shapes wrong until its own port.
  - Fail today: each wrong-key shape under Measured, where both sides change the key, ends with the real keys and items only, no key or item holding a `#`, and both sides' additions kept.
  - Fails today: the `config` shape leaves the kind single in `board_singles`.
  - Fail today: `type: "skill" # c` and `title: "abc" # note` read as `skill` and `abc`.
  - Fail today: `{a: 1 # why` then `b: 2}`, `{color: #ff0000,` then `b: 1}`, `{a: b: c}`, and `{glyph: star, # why tint: x}` on one line do not read. The key keeps the later side's lines, byte for byte.
  - Pass before and after: a `#` inside quotes; `a#b` and `x#c`; a quoted scalar over two lines holding ` #`; a comment on a line of its own; a comment after a one-line value.
  - The `merge` rows `tests/scope.sh main` names pass.
- **Open calls**: none
- **Back if**: a merge can write a key or item holding a `#` by a path not measured here; the fix cannot keep a quoted scalar over several lines reading as it does today; the refusal of a plain value holding `: ` turns a value boards carry today (a stamp, a label entry, a `config` the app wrote) into one the merge cannot read; the rule lands differently on [the heal card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc) or in the app's healer.
