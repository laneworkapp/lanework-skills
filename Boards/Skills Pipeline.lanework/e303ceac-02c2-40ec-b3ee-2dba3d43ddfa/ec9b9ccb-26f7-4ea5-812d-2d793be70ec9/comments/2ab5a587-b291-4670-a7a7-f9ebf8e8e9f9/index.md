---
schema: 1
kind: comment
created:  {at: 2026-12-05T16:02:57Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T16:02:57Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: build as the body says, third on the readers branch; the reader walks the entries of the `by` map, and three points the body leaves open are settled here**

Read: the two scripts and `lib.sh` as they stand with the `by_kind` change applied. Checked 36 hand-written maps against a libyaml parser, the family the app's parser belongs to.

- **Approach**: one reader in `lib.sh` that walks the `by` map entry by entry (key, value, next key), in place of a search for the text `session:`. A search cannot tell a key from the same text inside a quoted name, cannot see a key written twice, and cannot tell `by` from the map around it. Delivered:
  - **The result has three states**: a value, no value, garbled. The `merge` and app-name exceptions apply to a clean value only. Garbled gives the text as written, so two garbled sessions stay different and the comment counts as work.
  - **Garbled is a closed list**, judged inside the `by` map only: a bare `: ` in a value, a quote never closed, a key written twice, and text after a closing quote that is not a blank, a comment, `,`, `}` or the line end (`"merge" x`). The last is this record's reading of the body's "cannot parse" line: the parser refuses it, and read as `merge` it would hide work. The reader is not a YAML validator: anything else the parser refuses reads by the body's rules.
  - **Only entries of `by` count.** A `session` or `name` beside `by` under `created`, or inside a map nested under `by`, is no value. A `by` written as a bare name has no session. This follows from the body's first sentence; today both scripts count the first shape.
  - **One join, kept in `lib.sh`**: both scripts hand the reader the `created` block with its line ends kept. The block for `by_kind` (session and name entries cut, line ends turned to blanks, as its callers join today) comes from `lib.sh` too, so neither script builds it.
  - **The key rule is written once.** `by_kind` may be edited to use the shared piece; its results on every kind row stay the same.
  - **Comparisons stay as today**: `board` for the author column exact, the app-name list in any case, `merge` exact.
  - **`row()`'s record**: the session field must hold no `|` and no line end, be empty only for no value, and differ for different values. The loop that reads it splits on every `|`, so a backslash before one does not protect it.
  - **The `at` reads are not this card's.** Both depend on today's joins; they give the same output on every existing case.
- **Not**: a search-and-cut built from `by_val`. Not a YAML check of the whole front matter. Not a change to what `by_kind` returns: it still finds `kind:` inside a quoted `model` value, and a quoted key with no blank after its colon in flow form (`"session":"s1"`, which the parser reads as a key) stays no key, both the key rule's. Not `lint-waiting-clears.sh`, `settle-question.sh`, `lease.sh` or the merge script. Not a parser dependency in smoke.
- **Split and order**: one worker. On the shared branch after [by_kind misses kind:human with no blank, a quoted next key and a second kind key](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/50f76617-8ced-40a6-b0b0-c6d8c9bee093) and [A carriage return, a second cite-as and a spaced title colon still split the shell readers from read-board](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ce625d62-27b8-4e94-854c-fee683331ef2), which stands in for "after the merge" on these terms:
  - both are committed and their reviews closed before this build starts; a later change to the key rule sends this card back
  - this card's commits come last and are its own, so the first two can merge without it
  - the baseline for "before" is the branch tip at that point, not main
  - inside the card: reader, `arm-pass.sh`, `lint-leases.sh`, cases, then headers and the three docs pages
- **Tier**: opus.
- **Review**: adversarial. Trigger: a byte-level reader every lint line depends on, changed reads beyond the body's table, and the opus fixer.
- **Verify**:
  - one table, defined outside both smoke sections, three checks a row: the value from the reader called directly, the `unstaked` line from `arm-pass.sh`, the `worked without a lease` line from `lint-leases.sh`. Neither script prints a session, so the value can only be checked at the reader
  - expected values are literals. Each is checked once at build against a real YAML parser, and every row where the expectation departs from the parser on purpose is named in the closing record with its reason (a bare value over two lines, flow `merge x:y`, an escape other than the two)
  - rows beyond the body's table: text after a closing quote, `session` beside `by`, `session` in a nested map, `by` as a bare name, the many-line block form of the stamp, a byte that is not UTF-8 in a session
  - two sessions that differ only in `|` against `/` pair as two STARTs in the lint
  - the table runs under `LC_ALL=C` and `en_US.UTF-8`, as the kind rows do
  - writer shapes (`by_of`, the merge comment, the app's flow form): both scripts' output lines captured at the baseline and compared byte for byte after
  - a static case: no code line of either script matches a pattern for `session:`, `name:` or `kind: agent`
  - the put-the-old-pattern-back check is run once by hand and quoted in the closing record
  - `tests/smoke.sh` whole
- **Open calls**: none
- **Back if**: a writer's shape changes an output line; a changed read turns up that is in neither the body's table nor the rows named here; the reader cannot stay one awk function set spliced like `BY_KIND_AWK`; sharing the key rule changes a kind row; an existing stamp or ordering case turns red; either earlier card's review reopens the key rule or `row()`; the read costs enough to slow `arm-pass.sh` on a board of a few hundred comments.
