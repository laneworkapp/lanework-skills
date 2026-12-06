---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:22:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
modified: {at: 2026-12-05T21:22:45Z, by: {name: counsel, kind: agent, model: claude-fable-5-2}}
---
**COUNSEL: a garbled stamp is judged from the text as written, so it cannot lose its session or its kind; the garbled list widens to the whole `created` block and gains one cause**

Reproduced at `d3d8615c` against main `f35aa213`, both scripts, 18 stamps on a throwaway board, the reader called directly on each. No smoke section run. The finding holds: seven shapes counted in both scripts at base and count in neither now. An eighth of the same kind, found here: `by:` indented one deeper than `at:` folds into `at`, no `by` map is read, not flagged.

- **Approach**: two changes, both in the one reader.
  - **A garbled stamp never depends on the walk.** Once the stamp is garbled, the walk's entries cannot be trusted: one bad entry takes the next ones with it. So in that state the verdict comes from the `created` block as written: it counts as work when the block holds a `session` key (the key rule) and `by_kind` of the whole block, nothing cut, is not `human`. The session is then the text as written, never empty, different for different texts. No app or `merge` exception, as before. This beats ending a quoted value at its line end: that guesses where the writer meant to close, and each guess is a new way to read `merge` or `board` out of a broken stamp.
  - **The verdict is written once.** "This comment is a session's work" is one function in `lib.sh` that both scripts call; neither script combines kind, session and the exceptions itself. Two copies is how this card began.
  - **The garbled list is judged on every entry of `created` and of `by`**, not of `by` alone. This replaces "inside the `by` map only" in the build record: a broken `at` can take `by` with it.
  - **One cause joins the list**: a bare block value followed by a deeper line that starts with a key. YAML refuses it. A deeper line with no key stays as ruled (`ab` then `cd` reads `ab`).
  - **A garbled stamp with no `session` key anywhere stays not work**, as at base (`{name: "claude, kind: agent}`). A garbled stamp that reads `human` stays the owner's.
- **Not**: a second walk that tries to recover entries. Not a rule that every garbled stamp is work: a sessionless one was never work. Not a change to `by_kind`.
- **The two `by_of` shapes** (`session: "merge "`, a session holding a tab): the writer-shape back-if applies as written, and they are ruled here: both stand. At base `arm-pass.sh` counted them and the lint did not; the body requires one verdict and gives the YAML value. `merge ` is not `merge`, which is matched exactly. The tab case was the lint's own record splitting on the tab, which the body's escape line fixes. Neither is a session any writer is given, and the 1942-comment comparison is unchanged.
- **Note 1** (`by` as a block sequence; `session: |` then `s1`): leave, list. A sequence is not a map and has no session, as YAML reads it, beside "by as a bare name". The `|` case counts in both now, the right verdict.
- **Note 2** (`session: >-` then `merge`): leave, list as a departure. The reader does not read block scalars: the indicator is the value. It errs toward work. Named in the `BY_READ_AWK` comment beside the anchor limit.
- **Split and order**: same fixer, same branch. Rows first, red, then the reader, then the two scripts' calls, then the comment, headers and docs lines.
- **Rows owed**, each W from both scripts unless marked:
  - the reviewer's seven: an unclosed quote on `name`, on `model`, on `kind`; a single-quoted name never closed; `\"` before a comma; a block `name: "claude` closed by a later quote; a block key one deeper than its siblings
  - `by:` one deeper than `at:`; an unclosed quote on `at`
  - a garbled stamp with no session key (N); a garbled stamp reading `human` with a session (N)
  - `session: "merge "` and a session holding a tab
  - `by` as a block sequence (N); `session: |` then `s1`; `session: >-` then `merge` (departure marked)
- **Review**: adversarial, round 2, the same reviewer.
- **Verify**:
  - the new rows red at `d3d8615c` where the verdict changes, green after, both locales
  - every earlier row and every kind row unchanged
  - the writer-shape comparison run again on the large board copy: both scripts' output byte-identical to base
  - the static case still finds no pattern for `session`, `name` or `kind: agent` in either script
  - the timing check again: the fallback runs on garbled stamps only
  - the closing record's lists gain the changed reads and departures above
- **Open calls**: none
- **Back if**: the widened list marks any stamp an existing writer produces as garbled; the one verdict function changes an existing `arm_pass`, `lint_leases` or `start_card` case; a row here cannot go green without reading a value out of a garbled stamp as `merge`, `board` or `human` by a new rule; round 2 leaves a BLOCKING finding open.
