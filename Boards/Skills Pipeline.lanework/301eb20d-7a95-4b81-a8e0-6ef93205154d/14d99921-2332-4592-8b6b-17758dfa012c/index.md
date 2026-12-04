---
schema: 1
kind: card
title: "migrate turns some working questions into malformed ones"
order: 12288
labels: [{text: "migrate", kind: {type: "skill", text: "Skill"}}]
created:  {at: 2026-12-04T00:09:01Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "plugin audit"}}
modified: {at: 2026-12-04T00:55:47Z, by: {name: claude, kind: agent, model: claude-fable-5-2, session: "8a1a40af-9f60-4879-984b-68b4c8585042"}}
---
This card stops `migrate-asks.py` from turning a working old-form question into a malformed `ask` key or silently changing its options.

## What is wrong

Three cases where the conversion goes wrong, each losing the question's buttons or changing them:

1. Blank option text. The script refuses only `t == ""`; text of spaces, or one U+00A0, converts and then fails `ask-text-invalid`.
2. Label length. `label_len` counts code points minus combining marks; the old app counted grapheme clusters; the key counts scalars. `A` plus twelve decomposed e-acute (13 clusters, 25 scalars) converts and fails `ask-label-invalid`. `Fam ` plus four family-emoji sequences (8 clusters, an option to the old app) is not read as an option: the run reports 2 options for a 3-option question and leaves that line in the body, with no skip line.
3. A label whose first letter is a decomposed accented one was no option in the old app (its first character is not ASCII) and becomes one here.

Repro on a scratch board: body `@anyone Pick?` / `- A:    ` / `- B: second` prints `convert ...: ask with 2 options for anyone`, then `ask-key.py check` and the app's validator fail it with `ask-text-invalid`. The other cases reproduce the same way: U+00A0 text and the 25-scalar label fail; the family case prints `ask with 2 options`; the decomposed-first case prints `ask with 3 options` where the old app drew 2.

## Proposal

- **Check what it writes.** Before converting, `convert()` runs the options and `for` it built through `ask_problems` from `skills/work/scripts/ask-key.py` (loaded by path with `importlib`, standard library, the one copy of the rule). Any reason code makes the comment a `skip`: "the key would be malformed (<codes>): fix by hand". This covers blank text and over-long labels however they arise.
- **Skip what it cannot count.** An option-shaped line whose only failure is length, with a non-ASCII label over 24 by the script's count, may have been an option to the old app. It makes the comment a `skip` ("an option label the old app may have counted differently") instead of being dropped. ASCII labels are counted exactly and are unaffected.
- **Match the old first-letter test.** `is_option_label` refuses a label whose second code point joins the first into one grapheme (a combining mark, ZWJ or ZWNJ, an emoji modifier), as the old app's `first.isASCII` did.
- `rules.md` drops the two matching "known differences" and states the new skips.

## Files

- `skills/migrate/scripts/migrate-asks.py`: load `ask_problems`; the check and the doubtful-label skip in `convert()`; `parse_option` reports a doubtful line; `is_option_label` adds the joiner test.
- `skills/migrate/references/rules.md`: § What it reads (known differences), § Conversion (two new skip rows).
- `tests/fixtures/migrate/`: five new cases, each `before.md` plus `after.md`, and a `skip` file where it skips: `blank_text` (spaces), `nbsp_text` (U+00A0), `label_marks_long` (A plus twelve decomposed e-acute), `label_zwj` (the family label), `label_lead_mark` (converts with 2 options, the decomposed line left in the body).
- `tests/smoke.sh` § migrate: after the run, `ask-key.py check` on every comment it converted.

## Verification

- The existing `sec_migrate` loop picks up the five fixtures: four skip lines with their reasons, one exact `after.md`.
- The new smoke step: every converted comment passes `ask-key.py check`.
- `tests/smoke.sh` whole.
- Done while shaping, on a patched copy of the script: the five scratch comments gave four skips (`ask-text-invalid` twice, `ask-label-invalid`, the doubtful label) and one 2-option conversion; the validator reported 0 failures. A dry run over all 45 existing fixtures printed output identical to the unpatched script (22 converts, 7 skips).

## Done when

- Every comment the script converts passes `ask-key.py check`.
- Anything it cannot convert cleanly prints a `skip` line and is left byte for byte; no option is dropped silently.
- The five fixtures are in `tests/fixtures/migrate/` and smoke passes.

## Risks

- Loading `ask-key.py` ties migrate to work's folder. Skills are installed together and scripts already reach siblings by relative path; a missing file fails at start-up with a plain error.
- The joiner test approximates grapheme rules. It covers what the audit found; rarer clusters (a Hangul jamo sequence) can still differ, and the new check turns any such mismatch into a skip, never a malformed key.

## Recommendation

Build: small, contained in one script and its rules, and the check makes "converted means valid" true by construction. Independent of [f10fb7cd](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/f10fb7cd-f8ab-4a39-9565-564a547e7397), which touches `main()` of the same script.
