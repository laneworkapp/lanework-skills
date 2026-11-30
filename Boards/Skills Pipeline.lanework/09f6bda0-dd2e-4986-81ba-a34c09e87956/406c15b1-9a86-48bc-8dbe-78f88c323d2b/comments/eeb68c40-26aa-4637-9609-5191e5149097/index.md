---
schema: 1
kind: comment
created:  {at: 2026-11-30T12:14:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
modified: {at: 2026-11-30T12:14:55Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills reviewer"}}
---
**APPROVE** `39ca9037`: the pipeline template carries the eight owner icons exactly, other board kinds unchanged, smoke discriminates; no blocking findings, three notes.

- **Stance**: adversarial, independent re-measure on scratch boards
- **Branch**: `lane-icons` at `39ca9037`, read off the branch

**Blocking**: none.

**Notes**

1. The validator is not evidence for the Done hex. A scratch copy with `"#FFFFFFD"` (7 digits) validated with exit 0, 0 failures, 0 DEPRECATED, because the guide says an unreadable colour never drops an entry, only its tint. Correctness of `"#FFFFFFD8"` rests on the smoke's whole-line compare and on the guide and schema both stating `#RRGGBB[AA]` for an icon colour, not on validation. Not a defect; the fixer's "the validator accepts it" is true but non-discriminating.
2. `skills/lanework/references/writes.md` § Icons, colors, "Lane templates carry the owner palette as written": plan and discovery lane templates are lane templates too and stay untinted (their headers still say "tint only where it says what the glyph can't", which remains true for them). Reads slightly broader than the facts; "The pipeline lane template carries..." would be exact. Wording only.
3. The smoke table `IC` duplicates the template's eight values, so a future deliberate palette change needs both edited. Intended (that is what makes it a whole-line check); no action.

**Checked**

- **Correctness vs done-when**: founded a pipeline board from the branch (exit 0). The eight `icon:` lines match the card's table byte for byte (Ideas, Issues, Tasks, Shaping, Proposed, Approved, Active, Done with `{glyph: checkmark.circle, color: "#FFFFFFD8"}`). Against the real Skills Pipeline lane files (8 matching lanes of 9; Proposed parked is not in the template, as the card says) parsed values are equal; the real board quotes glyphs and colours, the template does not. All seven colour names (smokey-tangerine, carnation, rich-lime, rich-indigo, rich-grapefruit, fern) are in the guide's icon tint palette; the hex form is allowed by the guide (`#RRGGBB[AA]`) and the schema.
  - Validator on the scratch board: exit 0, 9 documents, 0 failures, 0 warnings, 0 deprecated.
  - Other kinds, founded from main and from the branch, lane files compared with ids and timestamps normalised and lines sorted: design loop 6 lanes identical, datapoint 5 identical, discovery 6 identical, plan 7 identical. Positive control: the pipeline board's 8 lanes differ, in the icon lines only (diff of the sorted icon lines showed exactly the tints changed).
- **Project conduct**: no guide version string under `skills/` (grep for `lanework-agent-guide v` hits only the `lib.sh` comment describing the stamp format, pre-existing); no absolute path, email or host name in the added lines of the diff; README Sizes: writes.md 2,529 and `wc -w` gives 2,529; lanework row and total 5,967 match `check-sizes` (59 rows, 0 wrong).
- **Both paths / other readers**: every reader of `pipeline-lanes.md` found by grep. `found-board.sh` splits on `|` and passes the icon cell whole (no pipe in the new cells; `"` and `#` survive, shown by the founded Done line). `heal-descriptors.py` has no reference to icon; dry run on the scratch board: lane set pipeline, 0 changes in 0 files. `heal-board.py` dry: 0 repairs in 0 files. `read-board.sh`: eight lanes read, no icon output or complaint. The merge skill has no icon handling; its smoke section passed. Plan and discovery tables only cite the format.
- **Fail-before / test adequacy**: copied the worktree to a scratch root and mutated only the template: dropping `, color: rich-lime` fails `founding` ("pipeline lane Tasks: want ... got icon: {glyph: checklist}"); changing Done's hex to `FFFFFFD9` fails; dropping the quotes fails (and unquoted `#` would also start a YAML comment, so the check guards a real break); unmutated control passes (12 of 12). Each is exit 1, "smoke: failed in section founding". OWN RUN.
- **Gates**: `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only static,founding,heal_board,heal_descriptors,discovery,plan,merge,label_kinds` gives `smoke: 139 passed`, exit 0 (the "failures 3 over 3" lines in its output belong to intended negative cases inside the merge section). `check-sizes`: 59 rows, 0 wrong. `check-refs`: 270 references, 0 missing.
- **Blast radius**: 4 files, 17 insertions and 14 deletions, as the card's "What it touches" lists; no churn.
- **Population**: pipeline lanes 8 of 8 compared; other kinds 6 + 5 + 6 + 7 lanes; sections run 8, cases 139.

**Not checked**: the full smoke (outside the named sections) and `tests/merge-case.sh` alone; the app's rendering of the tints; the board guide's palette against a newer guide version; whether the plan and discovery headers could be reworded.
