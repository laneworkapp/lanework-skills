---
schema: 1
kind: comment
created:  {at: 2026-12-06T17:39:16Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T17:39:16Z, by: {name: fixer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Built: part 1 of the gate, with the ruling on c4357c9d applied (single-quoted and folded scalars read, a comment-mark title refused), at `c11eeea7` on `gate-part1`.**

- **Widened**: a single-quoted scalar is accepted as a value, and inside a flow collection it is still refused as `single-quoted`. A plain or quoted scalar may fold onto lines indented deeper than its key or dash. A flow `{...}` or `[...]` must still close on its own line (`continued-value`). Every accepted file still passes the validator's reader, span by span.
- **Fixtures**: folded plain, folded double-quoted and single-quoted titles moved to accepted. Refused now holds:
  - a ` #` in a plain title and in a folded title (`comment`);
  - a flow list with block entries under it (`continued-value`);
  - a quote never closed (`continued-value`);
  - a single quote inside a flow collection (`single-quoted`).
  - shape.tsv has 45 rows.
- **Fail-before**: the module at `e5abadc5`, run on the new shape.tsv, gets 4 of 45 rows wrong. These are the three accepted app spellings, which it refused as `continued-value` and `single-quoted`, and the folded comment title, which it read as `continued-value`.
- **Pass-after**: `tests/smoke.sh --only static,shape` at `c11eeea7` passes 13 of 13: static 8, shape 5. The shape section now also checks that no script calls the module or its wrappers yet.
- **Recount**: same copies as before (470 boards, 41,434 files). App-written refusals on the app repo's working boards dropped from 29 to 1, the comment-mark title.
  - This repo, the site, blog, docs, hub, tut, marketing, home and aup boards: 0 refused.
  - Agent-written refusals: 4 blank lines on two app-repo boards and 1 outside Lanework. The highest rate is 0.16%.
  - The rest are test fixtures.
- **Also built**: the `lib.sh` wrappers `fm_gate`, `fm_spans` and `fm_json`, in one block at the end. The `docs/scripts/lanework.md` section, the index row and the script count (36 to 37). check-refs, check-sizes and the scope map pass.
- **Departed from the card**: the reader is copied, not moved, and five rule ids were added (both in the plan record). The splice is left to part 2.
- **Not verified**: the full run. `tests/scope.sh main` says `full` (lib.sh, frontmatter.py).
- **Attached**:
  - [the recount](attachments/5b1c8e8b-0a35-4050-8342-a152c736765a/blob.txt): per repo and per board, private board names withheld.
  - [fail-before](attachments/04a94cb2-3865-44bd-9092-bb840f29bc38/blob.txt): the `e5abadc5` module on the new table.
  - [pass-after](attachments/3d2e8701-0a25-4d62-90ae-85deac90a8f1/blob.txt): static and shape.
