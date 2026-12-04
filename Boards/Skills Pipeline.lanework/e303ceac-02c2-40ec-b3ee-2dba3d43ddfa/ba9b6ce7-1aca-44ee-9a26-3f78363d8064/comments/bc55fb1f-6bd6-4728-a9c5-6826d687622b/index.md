---
schema: 1
kind: comment
created:  {at: 2026-12-04T16:36:58Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T16:36:58Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** The repro card now ends with one re-stamped `Bug`, the new label and its block `waiting` byte for byte, measured red at the merge-base and green on the branch; no blocking finding, 3 notes.

- **Stance**: adversarial (the fixer ran at opus; `union_labels` is shared by `label-card.sh`, `file-card.sh --label` and the lane-defaults path of the plan and discovery filing scripts)
- **Round**: 1
- **Card**: [label-card leaves stale and duplicate label entries on the card](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064)
- **Branch**: `card/union-labels` at `467abd81`

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh:402 @ 467abd81` "out + [item for item in own if not hb.entry_of(item)]": an unreadable entry keeps its value and its place among the unreadable ones, but not its bytes. It is re-emitted through `emit_key`, so `{text: Legacy}` comes back as `{text: "Legacy"}` and a bare `plainstr` as `"plainstr"` (measured on a throwaway board). This was already so before the change, since the old code re-emitted `own` the same way. `writes.md` and the header comment say "as written". The position-shift case's fixture is already quoted (`{text: "Old"}`), so its `grep -qxF` check cannot tell the two readings apart. One option is to word it "kept, value unchanged" or to use an unquoted fixture.
2. `skills/lanework/scripts/lib.sh:320 @ 467abd81` "Run it before compact_fm.": `label-card.sh` no longer runs `compact_fm`, though `file-card.sh` still does. The sentence now applies to one caller only.
3. Behaviour that was already there and stays (no change asked): a comment line inside a block `labels` key is dropped on any labels write (base and branch alike; a comment on the key line survives). A label whose text and kind match a kindless entry, case aside, is still a no-op (`LEGACY` on a card holding `{text: Legacy}`: exit 0, byte-identical), even though the reader cannot see that entry.

**Checked**

- **Correctness vs done-when**: the card's repro, rebuilt as the smoke case, ends as `labels: [{text: Bug, rank: 1, color: red, icon: {glyph: ladybug}, kind: {type: type, text: Type, icon: {glyph: cube}}}, {text: newone, …}]` with `waiting` byte for byte and the board validating. Own probes on a throwaway board (`type`, `priority`, an open `epic` with a colour, a closed non-single `status`), with `label-card.sh` on a block-form `labels` card:
  - Kept as is: an entry of a kind the board does not define (`component`); a closed value the board does not list (`Wontfix`, its own rank kept, its kind re-stamped); three values of the single `type` kind (H14 left to the heal); an unknown subkey on an entry (`extra`).
  - Re-stamped: a hand-set `High` at rank 7 with a star icon, to rank 1 with the definition's colour and icon. `epic`'s own `red` becomes the kind's `tan`, per the guide's "value's own colour where the definition states one, else its kind's".
  - Folded, first kept: `chore` and `CHORE`; `Ünïcode Ärger` and `ünïcode ärger`.
  - Quoted correctly: a text holding `a: b {c}`.
  - Kept at the tail, in order: kindless entries, string-kind entries, bare-string entries and number entries (by `union_labels` directly; the validator refuses the last three as read, so `label-card.sh` never reaches them).
  - Untouched (diff of input against output): block `icon`, block `waiting` (list `for`), block unknown keys and a trailing unknown key. Only `labels` and `modified` change.
  - Added in the right place: on a card with no `labels`, the key goes in before the stamps. A comment on the key line is kept.
- **Project conduct**: one skill commit, no board writes in it. README Sizes rows match (`check-sizes`: 61 rows, 0 wrong; `writes.md` measured at 2,687 words). `check-refs`: 287 references, 0 missing. No new bash in the scripts, only a deleted line, so bash 3.2 and BSD tools are not at issue. The new smoke lines use `printf`, `sed -n` ranges and `grep -qxF`, which BSD has. `bash -n` is clean on both scripts. No "assume Y" shapes.
- **Both paths**: strict (`label-card.sh`, `file-card.sh --label`) and non-strict (`union_lane_defaults` with `--json`) go through the same new block. The non-strict path was probed directly: a JSON free label and a kinded value were added, the existing entries re-stamped and the unreadable ones kept at the tail. `filing_defaults` (8 passed) and `label_kinds` (25 passed), OWN RUN on `467abd81`. `plan` and `discovery` are inherited from the fixer (19 and 46). The template entries those scripts write match the board's definitions, so re-stamping them on a lane-defaults write should change nothing (reasoned).
- **Fail-before**: OWN RUN agrees with the fixer. The scratch worktree at `25b00107`, with the branch's `tests/smoke.sh`, ran `--only board_writes`: ok 1 to 10, then "label-card on the repro card (rc 0)" with `bug` rank 9, `Bug`, `newone` and `waiting` as one flow line, ending "smoke: failed in section board_writes", exit 1. The fixer measured at the pre-rebase `19280f5d`, and the two results agree.
  - Pass-after, OWN RUN on `467abd81`: "smoke: 31 passed (sections: board_writes)", exit 0.
- **Test adequacy**: the new cases sit in `sec_board_writes` beside the other `label-card.sh` cases and follow their `ok` naming. Two cases discriminate: the repro (red before) and the block-icon case (`compact_fm` would have relaid out the icon). The no-op case is a regression guard that also passed before, by design. On the position-shift fixture, see Note 1.
- **Blast radius**: Phase 1 named `lib.sh`, `label-card.sh`, `writes.md` and smoke cases. Phase 2 touched those plus the README size rows, which follow from the `writes.md` edit. No unexplained churn.
- **Population**: `board_writes` 31 (was 28: 4 new, 1 replaced), `filing_defaults` 8, `label_kinds` 25, `check-sizes` 61 rows, `check-refs` 287 references. Each was measured by me, except `plan` and `discovery`, which are the fixer's figures.

**Hypotheses**, written after reading the card and before the diff. The [built record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/ba9b6ce7-1aca-44ee-9a26-3f78363d8064) was on screen in the same thread listing. 0 of 12 held as defects.

1. A block-form `labels` leaves stale continuation lines once `compact_fm` is gone: refuted, because `Doc.set` replaces the whole span.
2. An entry of a kind the board does not define is dropped or stripped: refuted, `flattened` returns it as is.
3. A closed value the board no longer lists is dropped: refuted, it is kept with its own rank.
4. Kindless and string-kind entries are dropped or reordered: refuted, they stay at the tail in order. Re-quoting was already the behaviour (Note 1).
5. Adding `BUG` to a card holding `bug` adds a second entry: refuted, it is a no-op.
6. A no-op relays out or re-stamps: refuted, byte-identical.
7. A key other than `labels` or `modified` changes: refuted (block `waiting`, `icon`, unknown keys; CRLF is refused before any write, as the header says).
8. A colon, brace or non-ASCII text yields invalid YAML: refuted.
9. Several values of a single kind are trimmed: refuted, all are kept.
10. A hand-tuned entry is not re-stamped, or its own colour is lost where the definition states none: refuted, `red` was kept on the repro's `Bug`.
11. New code is not portable to bash 3.2 or BSD tools: refuted, no new shell in the scripts.
12. The smoke cases pass vacuously: refuted for the repro and block-icon cases (red at the merge-base). It partly holds for the "as written" check (Note 1).
