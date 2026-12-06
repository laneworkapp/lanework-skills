---
schema: 1
kind: comment
created:  {at: 2026-12-06T08:52:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T08:52:21Z, by: {name: counsel, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**COUNSEL: build as the body stands, one sonnet worker on a branch cut from `land-3`'s tip, opus adversarial review; `land-3` lands without waiting for this card**

- **Scope**: right as written, nothing added or dropped. Read against `main` at `35482cdf`:
  - The label-card read errors card is in (`card_errors`, `card_die` in `union_labels`), so point 4's refusal has its exit. Heal v11 is in too: both dependency lines in Risks are met.
  - `heal_layout` already skips a key with a comment line of its own inside; the guard adds the trailing comment.
  - `hb.config_of` reads the first `config`, as the read in `union_labels` does, so point 3 changes no occurrence.
- **Where**: `skills/lanework/scripts/lib.sh` alone for code (`compact_fm`, `union_labels`, `union_lane_defaults`), then the docs rows, the five headers and `tests/smoke.sh` the body lists. Not `heal-board.py`, not `lease.sh`, not `lanework-merge.py`.
- **Already covered on `land-3`, not redone**:
  - The restamp card: `lease.sh` and `label-card.sh` replace `modified` (and `claimed`) whole, continuation lines dropped, before `compact_fm` runs. No guard case on those two keys; `created` is the stamp case. No case on a spaced or quoted key spelling.
  - The merge reader card: its `uncomment` in `lanework-merge.py` already has the rule after a quote and after a counted closer (`closed`), held by its fuzz and 35 hand cases. Take that tracking as the model. No row in `sec_merge`.
  - One place differs, measured on `land-3`: the merge copy leaves `{"glyph":#why` uncut, and its docstring calls itself a copy of `lib.sh uncomment`. Keep the name `uncomment`. The session files a card for the merge copy at close; it is not fixed here.
- **Split and order**: one worker. The branch starts at `land-3`'s tip (`2daf11cb`): both cards there are approved, and they touch `lib.sh`, `tests/smoke.sh`, `docs/scripts/lanework.md` and `docs/scripts/plan.md`. `land-3` takes its own full run and lands first; this card rebases onto `main` after and takes a second full run. New parse logic under adversarial review is not tied to two approved fixes. Never in parallel with the dropped labels line or the file-card UTF-8 card.
- **Tier**: sonnet
- **Review**: adversarial, opus. Attack:
  - a value the app reads that the cut-short test refuses: `|` and `>` under a key and inside an entry, `- text: a # why` above a sibling key, `labels: # note`, a comment line between entries, `#` in quotes and in a word, a quoted value over lines;
  - a comment the guard misses, so compaction still writes a wrong key: tab before `#`, CRLF, a quote that never closes, a key written twice, a quoted or spaced key;
  - a plain card or lane: bytes written must equal the base's, stamps and uuids aside;
  - a filing that succeeds today and now exits 1: each must be a value the app refuses;
  - the two `uncomment` copies, case by case, beyond the one known difference;
  - `label-card.sh` on a commented `labels` it writes rightly today: the same bytes.
- **Verify**:
  - Cases first, one commit, seen red on the unchanged source; the body's "passes before and after" cases green at both ends. `lease.sh` cases in `sec_lease`, lane-default and `config` cases in `sec_filing_defaults`, `label-card.sh` cases in `sec_board_writes`.
  - While building: `tests/smoke.sh --only static,lease,filing_defaults,board_writes,label_kinds,compact_form,plan,discovery,headers`.
  - `tests/scope.sh main` names `full` (`lib.sh`): the full run on the landing branch, by the session.
  - `git diff main -- skills/lanework/scripts/heal-board.py` empty; `uncomment` defined once in `lib.sh`.
- **Open calls**: none
- **Back if**:
  - `land-3` changes before it lands, or its full run fails in `lib.sh` or `lease.sh`
  - the guard cannot hide a key without a change to `heal-board.py`
  - a plain board's bytes differ from the base's
  - the cut-short test turns away a value the app reads, or needs a rule the body does not state
  - BLOCKING findings on the cut-short test stay open after round 1: the worker tier is ruled again
