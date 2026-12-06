---
schema: 1
kind: comment
created:  {at: 2026-12-05T22:23:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T22:23:34Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: the reader reads a comment inside a `{…}` or `[…]` value as a comment, as the app does; no refusal; the app's healer first, as ruled for the comment cards; the merge script's own reader goes to a card of its own**

- **Measured**: committed `heal-board.py` (heal v10), dry run then `--apply` on a throwaway board; the reader alone also on a copy of this board's healer (v11), same readings.
  - `icon: {glyph: star, # why` with `tint: x}` under it: H17 writes `icon: {glyph: "star", "# why tint": "x"}`.
  - The body's list claim is wrong. `tags: [a, # why` with `b]` under it does parse, and H17 writes `tags: ["a", "# why b"]`.
  - A comment after the last entry joins the value: `tint: "x # why"`.
  - `labels: [{text: a, # why` with its `kind` on the next line: H09 writes a `"# why kind"` key into the entry, with no record.
  - Any key is reached, unknown ones included, because H17 runs on every key.
  - A value whose brace then fails to parse leaves the whole file unhealed with a skip line.
  - `label-card.sh` on the commented `labels` value came out right in one run. `compact_fm` runs on newly staged files. The body's line on script writes is cut down to what the shaper measures.
- **Approach**: read it rightly. Inside a flow value, a `#` at the start of a line or after a blank, outside quotes, opens a comment that runs to the end of that line. This holds in `{…}` and `[…]`, nested, after the last entry, on a line of its own, and in a flow value under a block list item. The app reads frontmatter with a YAML library (its `project.yml`; by reading, not run), so this is the reading the app already has, and the healer is what disagrees with it. Both comment cards are written to count such a comment once it is read.
- **Not**: refusing the value. It leaves a value the app reads well unhealed for good, turns a card `label-card.sh` handles today into one it must refuse, and makes the two-line `icon` case on [the other-collections card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) end as a skip. The body's "or refuse" and "or is left byte for byte as written" come out. Not deciding here what a rewrite does with the comment once it is read: record, skip, and H17 leaving the key alone belong to the two comment cards.
- **The app-first ruling bears, and governs**: same question, same script. On a board the app has opened, only the app's healer runs, so the wrong key is fixed there or nowhere. A port that reads rightly ahead of it would differ from the app's healer at the same heal version, which is what was declined on [the labels card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7). What porting ahead would buy is small: heals on boards the app never opened, and script reads. The body states this order as following that ruling, for the owner's gate to read.
- **Split and order**: one shaper. Two parts, as on the comment cards.
  1. The app's healer reads the shape rightly. It gets a card of its own on the app's board, apart from [the app card for the comment change](lanework://6c887de3-eb25-4b83-8750-31f1b8743f05/7afbb903-c3ad-407c-9cf1-7075cf7384be): it is a wrong write, needs no ruling on comments, and can ship first.
  2. Here, the same reading in `skills/lanework/scripts/heal-board.py`, at the heal version this board's healer then states. Gate a reader can test: this board's healer, run on a throwaway card holding the first shape above, writes no `# why tint` key.
  - It lands before the labels port, or with it. Where one heal version carries both, one fixer takes both, this one first.
  - Accepted, and stated under Risks: if it lands before the labels port, H17 compacts such a value and the comment goes without a word, like any trailing comment today. That loss is the labels card's.
  - `skills/merge/scripts/lanework-merge.py` has a reader of its own with the same misreading (its reader probed directly: the same `# why tint` key; no merge was run). It is no port of the app's and waits on nothing, so it is filed as its own card in Issues under `merge`, linked from this body, not built here.
- **Tier**: sonnet
- **Review**: adversarial. The reader is loaded by every script through `lib.sh`, and a wrong reading is written into files.
- **Verify**: cases that fail today, the heal ones as `heal_pair` so they run beside the board's healer once it passes the gate.
  - Each shape under Measured reads with its real keys and items only, and a heal writes no key or item holding a `#`.
  - A `#` inside quotes, and one with no blank before it (`color: #ff0000`), stay part of the value. A quoted scalar that runs over two lines and holds ` #` is unchanged. These pass before and after.
  - A flow value left unclosed because a comment ends its only line (`icon: {glyph: star, # why tint: x}`) does not parse and the file is left as written.
  - `label-card.sh` on the commented `labels` value still ends right.
- **Open calls**: none. The order against the app is taken from the ruling on the labels card.
- **Back if**: the app's reading of such a value turns out to differ from the one above; the app's healer lands a refusal or a different reading; the shaper measures a script write that puts a wrong key or item into a file with no heal run, which would make the wait cost more than stated here; the fix cannot keep a quoted scalar over several lines reading as it does today.
