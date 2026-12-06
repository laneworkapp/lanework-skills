---
schema: 1
kind: comment
created:  {at: 2026-12-06T09:59:11Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
modified: {at: 2026-12-06T09:59:11Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
**Verdict: REQUEST-CHANGES.** One blocking finding: the cut-short test turns away a block scalar whose header has `#` straight after it, which the app reads (a counsel Back-if). 3 notes.

- **Stance**: adversarial (every script sources `lib.sh`; counsel's plan)
- **Round**: 1
- **Card**: [Script writes put a wrong key into a file where a value holds a comment over several lines](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1)
- **Branch**: `fix-wrong-key` at `bbfada41`

**Blocking**

1. `skills/lanework/scripts/lib.sh:483 @ bbfada41` "`re.match(r\"[|>][-+0-9]*[ \t]*(?:[ \t]#.*)?\r?$\", line[i:])`". The pattern needs a blank before the `#`, so `note: |#c`, `|-#c`, `>+#c` and `|2#c` are not seen as block scalars. Their text lines are then read as code, and a ` #` in them with a line after it is cut short. libyaml reads all four as a block scalar with a comment. Scenario: a lane `card-defaults` of `labels: [real, b]`, then `note: |#c` with `text # x` and `more` under it. `file-card.sh` and `file-ticket.sh` exit 1 on the branch and 0 at `2daf11cb`. The same shape in the board's `config` makes every labelled filing on the board exit 1. Measured: all 24 of the 24 values that newly exit 1 in the fuzz have this shape. No real board holds one (0 of 28181 files). Fix: let the `#` follow the header straight away, as in `[|>][-+0-9]*(?:[ \t]*#.*|[ \t]*)\r?$`, and add a smoke case for it.

**Notes**

1. `tests/smoke.sh:6232 @ bbfada41` "`has_bom \"$(ls \"$BHW\"/*/\"$BHI\"/index.md)\" &&`": the check never runs, which reads as a pass. This was already on `main` (added by `ef68470e`; line 6189 at the merge-base) and sits in `sec_board_writes`, not `headers`. The smoke script does not load `lib.sh` there, so the call exits 127 and the check is skipped. It hides no real failure today: the next line's `move-card.sh` would refuse a card that still has its mark. Fix: `bomlib has_bom`.
2. The merge copy of `uncomment`, for the follow-up card. Besides `{"glyph":#why`, the two copies differ on app-readable values in two more places: block-scalar text, and plain values over several lines (`- ab` then a deeper `- "a # b"`). In both, `lib.sh` reads as the app does and the merge copy does not. This contradicts "the only difference" in [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1/55b8edb4-d128-4382-8c07-c9ad38d103c1).
3. A `| ` block scalar inside a `labels` entry is corrupted by `label-card.sh` on both sides, because `heal-board.py` has no block scalars. The branch now also drops the text after a ` #` line in it (`"| has"` where the base wrote `"| has more"`). This is for the heal-side card, not a regression on a value written rightly today.

**Checked**: all nine items walked, 2 depart from a clean pass. [The walk](attachments/16806f6c-8829-435c-a48c-82271df8ca71/blob.md).

- **Own run**: The guard catches tab, CRLF, a mixed CR line, a quoted key and a spaced key. Compaction is byte-identical to the base over 28181 real board files (825 compacted by each side, 0 differ, with a positive control). `label-card.sh` writes the same bytes on 8 commented values it handles rightly today. `file-ticket.sh` files commented defaults correctly. All on throwaway copies. Without block scalars, the fuzz against ruby libyaml 0.2.1 found 0 false refusals in 9123 app-readable documents. This confirms the rest of [the fixer's record](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/796fa76d-9ec0-45df-8745-3a242fd8e0f1/55b8edb4-d128-4382-8c07-c9ad38d103c1).
- **Fail-before**: FIXER RUN read from its attachment. Not rerun, because the lead asked for no smoke run here.
- **Not checked**: `lease.sh` itself (its `compact_fm` call was run directly), and the full run.
- **Hypotheses**: 2 of 7 held.
