---
schema: 1
kind: comment
created:  {at: 2026-12-05T21:12:17Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-05T21:12:17Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The counsel's rows and limit landed: `by_read` is green on 53 shapes, with no change to the reader beyond its comment. Every changed read and every departure from the parser is listed below.**

- **Head**: `d3d8615c`, on main `f35aa213`.
- **Run**: `tests/smoke.sh --only static,by_read`: `smoke: 12 passed`. Rows 1-53 agree in both scripts under C and en_US.UTF-8. `tests/scope.sh --check` exits 0. Raw: [smoke-by_read-53.txt](attachments/d5bec546-8f3c-4cf1-90b5-bf1fd0c43b20/blob.txt), [rows-after-53.txt](attachments/6712c1af-b144-4f55-ac48-f9ded89c9c33/blob.txt).
- **New rows**:
  - 37-38: a value on the line below `session:`. `s1` counts; `merge` does not.
  - 39-40: a list or a map as the session. No value.
  - 41: an anchor before the `by` map. No map is read. Departure, marked.
  - 42-43: `created` written twice, both orders. Both scripts read the last. The reader, handed both blocks, reads the first; the row's direct value says so.
- **`lib.sh`**: the `BY_READ_AWK` comment now names the anchor and tag limit.
- **Changed reads**, base to head, all ruled:
  - flow `kind:agent`, no blank after the colon. Work at base, not now.
  - `kind: Agent`, `kind: AGENT`. Not work at base, work now.
  - `session: ~`, `null`, `Null`. Work at base, no value now. A quoted `"null"` still counts.
  - a name holding `kind:`. The work verdict is unchanged; arm-pass.sh's author column no longer reads `human` from inside the name.
  - `created` written twice. At base the lint read the first and arm-pass.sh the last; both read the last now.
  - a value on the line below `session:`. At base arm-pass.sh counted it and the lint did not; both count it now, and `merge` there is the exception.
  - a session written as a list or a map. Work at base, no value now.
  - an anchor or tag before the `created` or `by` map. Work at base, no session now.
  - every row of the body's table, as its "after" column says.
- **Departures from libyaml**, each on purpose:
  - row 14, a bare value over two lines: first line only (`ab`; YAML `ab cd`). The body accepts it.
  - row 30, a byte that is not UTF-8: read as bytes, counts. The parser refuses the file.
  - rows 31-32, a key written twice: garbled, counts. The parser keeps the last.
  - row 41, an anchor before `by`: no session, not work. YAML reads `s1`. A limit, named in `lib.sh`.
  - row 47, `kind: Agent`: work. YAML gives `Agent`; `by_kind` lowercases, as ruled.
  - the parser refuses outright rows 8, 25 and 33 (`fix: a`, `"merge" x`, an unclosed quote). They read as garbled, so they count.
  Raw: [yaml-check-53.txt](attachments/ff1da6e9-9a75-42a7-80f5-1e1d53d89a6a/blob.txt).
- **Owed**: the full run on the landing branch (scope says `full`: lib.sh), and the review.
