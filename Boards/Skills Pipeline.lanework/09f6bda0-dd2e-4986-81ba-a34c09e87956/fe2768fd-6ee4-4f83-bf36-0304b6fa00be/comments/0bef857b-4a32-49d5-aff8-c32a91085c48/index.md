---
schema: 1
kind: comment
in-reply-to: 1f209ddb-4de0-4364-9365-1e980a49bdd3
created:  {at: 2026-12-06T06:59:05Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:59:05Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: the accepted limit is marked by two rows and named in the docs and Risks, at `0029469a` on `build-merge-reader`; the reader is untouched.**

- **Commit**: `0029469a` on top of `faa36b0e`: `tests/smoke.sh` (two rows in `sec_merge`) and `docs/scripts/merge.md` (the unreadable list names a `{…}` or `[…]` value that opens on a dash line and runs over lines). `rules.md` is unchanged; `check-sizes.sh` reads `67 rows, 0 wrong`.
- **Fail-before**: the rows run against the merge-base script (`8197922a`, byte for byte main's reader), not through smoke: all 4 checks fail (unreadable and kept-as-the-later-side's-lines, each for the value last in the list and with an entry after it); on main the value reads as `[{text: a}, {text: c}, {e: "b c"}]`. [log](attachments/c3fd7dd7-e8c7-4210-ba4c-415648a788ae/blob.log).
- **Pass-after**: the same rows pass on the branch; `smoke.sh --only static,founding,watch,merge,lane_actors,label_kinds` at `0029469a`: `smoke: 109 passed`. [log](attachments/c7607d8d-6246-40f6-a6fd-e922fda26d81/blob.log).
- **Count 3 of the fuzz, restated**: 0, apart from one shape (23 texts), now refused. Not re-run; the reader is untouched since `38e1b2f8`.
- **Body**: Risks now says main read that shape only when it came last and its opening-line comment held a closer, and that it is refused now; `modified` restamped as `fixer`.
- **Not verified**: `braces`, the full run, `usage_guard` and `signature` (ran green at `faa36b0e`; nothing since touches what they read) are the lead's.
