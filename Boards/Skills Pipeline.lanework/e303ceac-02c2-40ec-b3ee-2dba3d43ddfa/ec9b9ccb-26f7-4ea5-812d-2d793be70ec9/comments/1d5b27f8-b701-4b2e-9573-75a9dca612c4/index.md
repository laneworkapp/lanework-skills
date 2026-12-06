---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:32:51Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T21:32:51Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Round 2 built as counsel 22a48d8f decided: a garbled stamp is judged from its text as written, and `by_work` is the one verdict both scripts call. 154 passed over the 8 sections; 70 shapes agree in both scripts and both locales.**

- **Head**: `b5a76b1c`, on main `f35aa213`. Two commits: rows (red), then reader, calls, comment, headers and docs.
- **Red first**: at `d3d8615c`, the verdict is red on rows 43-51 (the nine garbled shapes) and row 41, under C and en_US.UTF-8. Raw: [rows-red-d3d8615c.txt](attachments/610c9e2f-b0e7-4d76-a1d5-0bce9611b19a/blob.txt).
- **Green**: `--only static,lint_leases,lint_waiting,lint_symlinks,watch,arm_pass,by_read,start_card`: `smoke: 154 passed`. by_read 4, arm_pass 61, lint_leases 14, lint_waiting 25, start_card 19. Every earlier row and every kind row is unchanged, except row 41 (below). Raw: [smoke-sections-r2.txt](attachments/07738713-4daa-499f-b6a2-d448f30658af/blob.txt), [rows-after-r2.txt](attachments/e91db45b-996d-4e72-94e6-e2fe1f19a212/blob.txt).
- **Reader** (`lib.sh`):
  - The garbled list is judged on every entry of `created` and `by`.
  - One new cause: a bare block value followed by a deeper line that starts with a key.
  - When garbled, `by_rest` is the whole block, nothing cut. A session the walk lost is the line of the first `session` key, from the key on.
  - `by_work()`: clean = by_kind agent, a session, not by_app. Garbled = a session key written, and by_kind of the whole block not human.
  - `arm-pass.sh` and `lint-leases.sh` call `by_work()`. The static case still finds no pattern of their own.
- **Writer shapes**, on a throwaway copy of a pipeline board (1958 comments), base `cd9f472a` against head:
  - output lines byte-identical from both scripts in both locales, minutes and seconds aside
  - arm-pass row lines: 135, 0 different
  - lint stage-1 records: 425 differ, all session-less comments whose internal agent flag went from 1 to 0; stage 2 reads it only with a session
  - stamps garbled: 0
  - Raw: [writer-shapes-r2.txt](attachments/57d1c22d-281c-4001-aec5-471ce76a97e7/blob.txt).
- **Timing**: arm-pass 3.5 s and lint 1.2 s at both base and head.
- **Row 41 changed**, reported for ruling: `by: &b {...}` was N, a departure. Under the widened list, the bare value `&b {name: claude` holds a key end, so the stamp is garbled and the block decides: W, as YAML reads it. No new rule reads `merge`, `board` or `human`. A new row 42, `created: &a {...}`, keeps the anchor limit (N, departure).
- **Changed reads, base to head**:
  - flow `kind:agent`. Work at base, not now.
  - `kind: Agent`, `AGENT`. Not work at base, work now.
  - `session: ~`, `null`, `Null`. Work at base, no value now.
  - a name holding `kind:`. Same verdict; arm-pass.sh's author column no longer reads `human` from inside it.
  - `created` written twice. Both scripts now read the last.
  - a value on the line below `session:`. Both scripts count it now; `merge` there is the exception.
  - a session written as a list or a map. Work at base, no value now.
  - an anchor or tag before `created`. No session now.
  - an anchor before `by`. Work, as at base: garbled, judged as written.
  - `by_of`'s `session: "merge "` and a session holding a tab. The lint said N at base, both W now, as ruled.
  - `by` as a block sequence. Work at base, not now.
  - block `session: |` then `s1`. arm-pass.sh said N at base; both W now.
  - the seven reviewer shapes, `by:` one deeper than `at:`, and an unclosed quote on `at`. Work at base and work now; not work at `d3d8615c`.
  - a garbled stamp with no session key, or reading `human`. Not work, as at base.
  - the body's table, as its "after" column says.
- **Departures from libyaml**, each on purpose:
  - row 14, a bare value over two lines: first line only.
  - row 30, a byte that is not UTF-8: read as bytes.
  - rows 31-32, a key written twice: garbled, counts (the parser keeps the last).
  - row 42, an anchor before `created`: no session.
  - row 58, `session: >-` then `merge`: reads `>-`, counts.
  - row 64, `kind: Agent`: lowercased, counts.
  - the shapes the parser refuses (rows 8, 25, 33, 43-53): judged as written. Work with a session key and not human (rows 52-53: not work).
  Raw: [yaml-check-70.txt](attachments/88e81898-5e1a-4959-ab89-5e456e8eb591/blob.txt).
- **Owed**: the full run on the landing branch (scope says `full`), and review round 2.
