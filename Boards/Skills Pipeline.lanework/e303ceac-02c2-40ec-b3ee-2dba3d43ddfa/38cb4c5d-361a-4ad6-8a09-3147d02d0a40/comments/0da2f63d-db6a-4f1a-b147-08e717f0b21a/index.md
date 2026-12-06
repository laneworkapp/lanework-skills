---
schema: 1
kind: comment
created:  {at: 2026-12-06T06:05:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T06:05:43Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Done on branch build-guide-leftovers at 7de1cfe0: the new case passes on unchanged source, fails under both `guide_absent` mutations, and `static`, `lint_ask` and `post_comment` pass after (48 cases).**

- **Evidence, fail-before (measured)**: copies of the tree with the new case. Unchanged `lib.sh`: `lint_ask` 19 passed. `guide_absent` cut to `-e`: fails, symlink `true true anyone`, directory `false false `. Cut to `-f`: fails on both, `true true anyone`.
- **Evidence, pass-after (measured)**: `static,lint_ask,post_comment` at 7de1cfe0, `smoke: 48 passed`. `scope.sh --check` exit 0, `check-sizes.sh` 67 rows 0 wrong, `check-refs.sh` 321 references 0 missing, `bash -n` clean on `lib.sh` and `smoke.sh`.
- **Evidence, callers (measured)**: `guide_words` has two callers, `post-comment.sh` and `post-ask.sh`, both behind `guide_gate`; no third.
- **Accepted limitation**: `grep "has no guide file"` under `skills/` and `docs/` still finds two lines, `docs/scripts/lanework.md` (the `guide_gate` row) and `docs/scripts/discovery.md`. Both read "has no guide file yet" and describe the gate, not the removed branch, and discovery.md is outside the card's Files. Left as is.
- **Owed**: `scope.sh main` says `full` (lib.sh is a full row); the full run is the lead's.
- **Attached**: [fail-before runs](attachments/6180d76f-0b7f-4a5c-98d2-e3fd8fb60899/blob.txt) (base, `-e`, `-f`), [pass-after run](attachments/344082d5-9f13-4b6f-8015-8bfd08f185f6/blob.txt).
