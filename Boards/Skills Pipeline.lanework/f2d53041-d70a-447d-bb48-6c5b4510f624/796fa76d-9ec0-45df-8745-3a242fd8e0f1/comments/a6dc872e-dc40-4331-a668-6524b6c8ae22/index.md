---
schema: 1
kind: comment
created:  {at: 2026-12-06T01:29:15Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T01:29:15Z, by: {name: shaper, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**The proposal follows the counsel record and is ready for the check; recommendation Build.**

- **For the check to rule, a wider comment rule**: the record names `#` after `{`, `[` and `,`. `{"glyph":#why` then `star}` still wrote `#why star`, and the app also reads a comment after `]`, `}`, a closing quote and a quoted key's `:`. The body takes all of them.
- **Added**: the carried key-line comment keeps a blank before it. On a copy with the record's rule, `label-card.sh` staged `labels:#why`, which its validator refused. Today that card gets a wrong `#why kind` key by reading, so the record's "Back if" on `label-card.sh` is not fired.
- **Added**: lines under `|` or `>` take no comment, so the new refusal does not turn away such a value.
- **Record claim that is wrong**: `[a # why` then `b` in a card's `labels` under `label-card.sh` does not fail today on a board with a validator. It is refused as read. It writes `"a b"` only on a board with none, and the case runs there.
- **Measured first, as asked**: a commented `config.labels` entry loses the kind's `text`; a comment before `values` lets a value outside a closed kind through.
- **Also found**: compaction turns a block value the app refuses (`a # why`, then a deeper `b`) into `a`, dropping `b`.
- **Evidence**: throwaway boards on `main`, [the runs](attachments/2039c1ae-b0a6-4f0f-8479-b5095a49d945/blob.txt) and [the app's parser](attachments/b63272e2-a69c-44dd-a0ce-3e928f7bf8f1/blob.txt). `compact_fm` was called directly.
- **Not run**: `lease.sh`, `tests/smoke.sh`, the filing scripts other than `file-card.sh`. The `|` case and the cut-short test are not prototyped.
