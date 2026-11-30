---
schema: 1
kind: comment
created:  {at: 2026-11-30T12:07:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-30T12:07:26Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Done on branch `lane-icons`, head `39ca9037`: the pipeline lane template carries the owner's eight icons, smoke compares each whole. Not pushed, not merged.**

What changed:

- `skills/lanework/templates/pipeline-lanes.md`: icon column takes the eight mappings from the card (Done's hex quoted). Header now points at `references/writes.md` § Icons, colors for the tint rule and this table's palette.
- `skills/lanework/references/writes.md` § Icons, colors: keeps the rule for icons an agent picks; adds once that lane templates carry the owner palette as written.
- `tests/smoke.sh` `founding`: the old Ideas/Issues check became a loop over all eight lanes, each `icon:` line compared whole, plus the count of eight icon lines; `validate` on the board unchanged.
- `README.md` Sizes: writes.md 2,514 to 2,529, lanework row and total 5,952 to 5,967.

Measured:

- Fail-before, `founding` against the old template: `pipeline lane Ideas: want icon: {glyph: lightbulb, color: smokey-tangerine}, got icon: {glyph: lightbulb}` then `smoke: failed in section founding`.
- `env -u CLAUDE_CODE_SESSION_ID -u CLAUDE_PID bash tests/smoke.sh --only founding,static,heal_board,plan,discovery`: `smoke: 95 passed (sections: static, founding, heal_board, discovery, plan)`, `exit=0`. It includes `pipeline board validates` and the design loop and datapoint founding cases, which still assert their six and five lanes and icons unchanged.
- `bash -n tests/smoke.sh` clean. `check-sizes: 59 rows, 0 wrong`. `check-refs: 270 references, 0 missing`.
- `found-board.sh` needed no change: the cell passes through the `|` split intact (no pipe in it), and the whole-line comparison shows `"#FFFFFFD8"` written with its quotes and `#`; the validator accepts it.

Other readers of `pipeline-lanes.md`:

- `heal-descriptors.py` reads title and body only (cells 1 and 4 on); the icon column is ignored, so no change in behavior. Its lane matching is by title.
- `tests/merge-case.sh` and the other smoke cases only found a board from it; none asserts icons beyond the `founding` case.
- `plan` and `discovery` lane templates have their own tables; they only cite the format. Untouched, and their boards are founded as before (their sections passed).

Differs from the card: nothing. Plan and discovery lane-template headers still carry the old "tint only where it says what the glyph can't" wording, which stays true for them.

Not run: the full smoke and `tests/merge-case.sh` alone (outside the `--only` set).

Changelog draft: New pipeline boards now start with the same tinted lane icons as the Lanework project's own board.
