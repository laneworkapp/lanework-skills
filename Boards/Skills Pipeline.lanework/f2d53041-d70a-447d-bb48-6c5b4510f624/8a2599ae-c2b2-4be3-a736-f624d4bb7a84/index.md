---
schema: 1
kind: card
title: "The Python signing scripts crash on a name or session that is not UTF-8"
order: 27648
labels:
  - {text: "lanework", kind: {type: "skill", text: "Skill"}}
  - {text: "heal", kind: {type: "skill", text: "Skill"}}
  - {text: "merge", kind: {type: "skill", text: "Skill"}}
  - text: "Low"
    rank: 3
    icon: {glyph: "arrow.down"}
    kind: {type: "priority", text: "Priority", icon: {glyph: "flag"}}
created:  {at: 2026-12-06T01:37:11Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T02:12:18Z, by: {name: claude, kind: agent, model: claude-fable-5-2}}
---
Each Python script that signs a write tests its name, model and session for UTF-8 where they arrive, in place of a traceback.

## What is wrong

A Latin-1 byte or a cut-off sequence in a stamp value, on throwaway boards:

| Script | Today |
|---|---|
| `heal-board.py --apply`, a repair that posts a record | Traceback, exit 1, board unchanged, both locales (run) |
| `heal-board.py --apply`, no record to post | Exit 0, the value is never written (run) |
| `heal-descriptors.py --apply`, a change to write | Traceback, exit 1, board unchanged (run) |
| `lanework-merge.py` | The `signer` line cannot be encoded (function run). `resolve` would stop at its first merge comment, possibly part way (read, not run) |

## Proposal

As ruled in [the counsel record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8a2599ae-c2b2-4be3-a736-f624d4bb7a84/95b3033f-5a47-4ed7-999f-3f36e3d3c3f9). One test per script: encode the value.

- **Both heals**, with `--apply`: `--name`, `--model`, `--session`. Exit 64, nothing written, `<script>: the stamp <name|model|session> is not valid UTF-8; nothing written`. The value is never printed. Refused whether or not the run would post anything.
- The test sits in `main`, after the missing-model check and before the checks that print the name. A `--session` that was not given is skipped.
- **Merge**, `signer`: `--model` and `LANEWORK_MERGE_MODEL`. The model is dropped with `lanework-merge: the model is not valid UTF-8; signing without one`, as for a control character, whose check stays first.
- Not: a shared module, transcoding, `errors=` on writes, a check of a board path, `--skip` or `--expect`, a new control-character check, any change to a repair, a record's text or a dry run.

## Files

- `skills/lanework/scripts/heal-board.py`: `main`; docstring exit 64.
- `skills/heal/scripts/heal-descriptors.py`: `main`; docstring exit 64.
- `skills/merge/scripts/lanework-merge.py`: `signer` and its docstring.
- `docs/scripts/lanework.md`, `heal.md`, `merge.md`: the same.
- `tests/smoke.sh`: the cases below.

## Verification

Both locales, a Latin-1 byte and a cut-off sequence, each flag.

| Case | Before | After |
|---|---|---|
| Each heal, a board where the value would be written | Traceback | Exit 64, the line, no `Traceback`, board byte-identical |
| Each heal, a board with nothing to write | Exit 0 | Exit 64, the line |
| Each heal, dry run with the bad value | Exit 0 | Unchanged |
| `resolve` posting a merge comment, flag and environment | Not run; expected traceback | Finishes, the note, signed `{name: merge, ...}` |
| Valid accented and CJK values | Sign | Unchanged |

- A repair that posts a record, for the `heal-board.py` case: a card with `modified-by` beside `modified.by`.
- The side-by-side heal cases stay green. `heal-board.py` is a full-run row: the whole suite.

## Done when

- No stamp value makes any of the three end in a traceback, every case passes, and the docstrings and docs pages say it.
- The closing record gives the changelog sentence.

## Risks

- A board that ships its own heal at this version or later is healed by that copy, which this card does not change.
- **Order**: after [heal v11](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/18debd69-8c5b-44be-be2f-52eed130ba91) (`heal-board.py`), [restamp keys](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ae1637dc-ecc9-4201-81c1-a22fe2f3f195) and [the merge reader card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/fe2768fd-6ee4-4f83-bf36-0304b6fa00be) are on `main`. Not beside [the Python restamps](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/388cb34b-d9bf-4b0d-a650-79bda6bcd711) or the other open heal and merge reader cards. No dependency on the shell helper `utf8_arg`; the message follows [the stamp arguments card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0) if that lands first.
- One worker, sonnet, standard review; adversarial if the diff leaves `main` or `signer`.
- **Back to counsel if**: a bad value reaches a write by another path; the heal refusal cannot stay in `main`; `resolve` still stops part way with the model dropped.

## Open calls

None.

## Recommendation

Build: a few lines per script, and the merge can no longer stop part way over a model name.

## Source

[The shaping record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0/e116b4ed-bd2e-4764-a4ec-9e32d5da8f18) on [the stamp arguments card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/d0c79d2a-c97e-4abf-9794-efbc9b343ee0).
