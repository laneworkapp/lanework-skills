---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:26:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-06T01:26:48Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a frontmatter line the reader does not consume means the file does not parse, so the heal leaves the whole file as written with a skip; wider than `labels`; the port follows the app's healer, with one wording guard that lands now**

- **Measured**: scratch boards, main's `heal-board.py` (v10) and this board's healer (v11), same dry run and files.
  - Lost under H17 as well as H09 and H13: a short-indented line in a card's `labels`, `icon` and `waiting`, a lane's `filter`, the board's `config`, and a block `created` stamp, which lost its `by`.
  - Record: none under H09 or H17. Under H13 the record quotes the `labels` lines, so the line survives there by accident.
  - The validator fails every such file as `unparseable-yaml` before the heal and passes it after. Exit 0, no skip line.
  - Cause, same in both copies: `Doc.get` and `Doc.last` ignore how far `block` read.
- **Approach**: the catalog already leaves an unparseable file as written. These files are unparseable and the reader does not notice. So: any key's value with an unread line → no rule runs on that file, nothing is written, no record, one `skip` line naming the file and the first unread line. The title and "What is wrong" widen from `labels` to any key.
- **Not**:
  - Not record-then-rewrite, the ruling on [the labels comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7). A comment is text the reader understood. Here the reader cannot say what the line is, a board or lane has no thread, and the rewrite makes a broken file pass the validator.
  - Not leaving only that key and healing the rest: the app still cannot read the file.
  - Not a re-indent or a guessed entry.
  - Not a change to `block`, `Doc.get` or `Doc.last` in `heal-board.py` ahead of the app, unless the open call is ruled B.
- **Split and order**: one shaper. Three parts.
  1. Now, no wait: `skills/lanework/references/writes.md` § Healing and `docs/scripts/lanework.md`. A file the validator fails as `unparseable-yaml` is fixed by hand before any `--apply`. Today § Healing sends such a file to the heal first. Prose only, haiku.
  2. The app's healer: the behaviour above, its catalog wording, a heal-version move. Filed on the app's board as its own card.
  3. The port in `heal-board.py` at that version, with `HEAL_VERSION`, the `CLAUDE.md` stamp, the docs page and `heal_pair` cases. After [the byte-order-mark port](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91): same script, stamp and smoke section. Against [the labels comment card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/72c8a071-5f46-4ae1-af29-51756305b6c7), [the other-values card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/4f232d8b-64ed-4784-88e2-0f666677bc81) and [the brace-value card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f5a75f7f-ab0f-47e8-ab34-c6d87e9389dc): in the order of the heal versions that carry them; one version carrying several → one fixer.
  - No dependency on the label-card read, restamp, bare stderr or non-UTF-8 fixes. [The label-card drop](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/7659d3f3-db52-4194-a10b-a2f619c594ba) keeps its own check in `union_labels` and does not wait on this.
  - The shaper also states, measured: whether a script's own write loses the same line through `compact_fm` on a board with no validator (it calls `heal_layout`; by reading, yes), and whether `skills/merge/scripts/lanework-merge.py` does (its `block` call also ignores the index; not run). Each one reproduced → its own Issues card, fixed outside `heal-board.py`, not waiting on the app.
- **Tier**: sonnet for part 3.
- **Review**: adversarial for part 3: the reader feeds every rewrite of persisted board files. Standard for part 1.
- **Verify**:
  - Each shape measured above, plus a stray line among `labels` entries and a short-indented key of a block-map entry: the dry run prints a skip for the file and no repair line; after `--apply` the file is byte for byte as written, no record is posted, and the validator fails it as before. Each fails before the change.
  - Still healed as today: block lists at 2 and 4 spaces and at column 0 under the key, block-map entries, comment and blank lines inside a value, a flow value over several lines.
  - Side by side with a board healer at the same version.
- **Open calls**:
  - **Order against the app.** The ruling on the labels comment card was given for comments on that card and its sibling; the same reasons hold here, but this loss is a label, a setting or a stamp, so it is asked once more. A (recommended): the app's healer first; part 3 waits until this board's healer states a later heal version and skips such a file. B: port ahead in `heal-board.py` now. It reaches only boards with no healer of their own or an older one, and the port differs from the app's healer at the same heal version until it catches up. The body is written for A. Part 1 lands under either.
- **Back if**:
  - The strict read refuses a value the app reads.
  - The app's healer lands another behaviour, a record and a rewrite included.
  - An unparseable board `index.md` under the strict read changes how the board's cards heal.
  - The ruling is B.
