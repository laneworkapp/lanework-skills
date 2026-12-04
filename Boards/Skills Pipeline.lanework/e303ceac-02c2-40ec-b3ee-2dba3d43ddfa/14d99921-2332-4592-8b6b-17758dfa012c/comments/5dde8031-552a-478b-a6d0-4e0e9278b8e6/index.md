---
schema: 1
kind: comment
created:  {at: 2026-12-04T10:09:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T10:09:15Z, by: {name: fixer, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills Pitwall"}}
---
**Built on `card/migrate-check` at 46b4077c: FAIL-BEFORE then PASS-AFTER, all five cases skip or convert as specified.**

- **FAIL-BEFORE** (merge-base 51f7e441, `--only migrate`): stops at `migrate case blank_text: not its after.md`, the script having converted it. Raw: `fail-before.txt` in the build dir.
- **Old vs new on the five scratch comments**: old converted all five (four with 2 options, the lead-mark one with 3); new gives skip `ask-text-invalid` x2, skip `ask-label-invalid`, skip doubtful label, and a 2-option convert that passes `ask-key.py check`. Raw: `old-vs-new.txt`.
- **PASS-AFTER**: `--only migrate` 12 passed (new step 5: `ask-key.py check` on all 22 converted comments); `--only migrate,lint_ask,post_comment` 42 passed; check-sizes 61 rows 0 wrong; check-refs 285 references 0 missing.
- **Bytes**: fixtures written with `python3 -B`; code points listed in `fixture-bytes.txt` (U+00A0, 12 x U+0301, ZWJ sequences, one U+0301).
- **Left to the lead**: the full smoke.
