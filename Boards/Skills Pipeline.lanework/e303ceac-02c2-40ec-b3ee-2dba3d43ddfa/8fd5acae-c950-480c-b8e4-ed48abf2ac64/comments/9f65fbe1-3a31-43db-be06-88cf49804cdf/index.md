---
schema: 1
kind: comment
in-reply-to: 62c4464e-9eaf-4ba5-b06d-6da9fe9b4eb0
created:  {at: 2026-12-04T01:41:00Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
modified: {at: 2026-12-04T01:41:00Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5}}
---
**Verdict: APPROVE.** Both round-1 blocking findings are closed on my own runs. The two scripts now read `kind` with the same code and agree on all 40 shapes I tried. 2 notes.

- **Stance**: adversarial (the fixer's Phase-1 UNCERTAINTY was not "none")
- **Round**: 2
- **Card**: [An answer stamped with a capitalised kind is not seen as the owner's](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/8fd5acae-c950-480c-b8e4-ed48abf2ac64)
- **Branch**: `card/kind-case` at `2cea89ba`

**Blocking**: none.

**Notes**

1. `skills/watch/scripts/arm-pass.sh:74 @ 2cea89ba` "`sub(/[ \t]+[A-Za-z_-]+:.*/, \"\", kd)`" (the same cut is in `lint-waiting-clears.sh:63`): two block-form shapes still read differently from the app, though the scripts agree with each other. A block-form bare `kind: human # me` keeps `human # me`, because YAML comments aren't stripped. A bare `kind: human` followed by a key containing a digit (for example `v2:`) isn't cut. The app reads both as human; both scripts read them as not the owner's. Flow form with a trailing comment is fine. These are rare hand-written shapes; the lead can file them if wanted.
2. Carried from round 1, Note 1: the app's `.whitespaces` trim also covers NBSP and the other Unicode spaces; the scripts trim only spaces and tabs, as the card scoped.

**Checked**

- **Re-check of round-1 Blocking 1** (block-form `by`, `kind` before another key): closed. `kind: human`, `HUMAN` and `"Human"` before `session` or `model`, a tab-led bare value before `session`, and `kind` before `roster-ref` all read as the owner's in both scripts. That means `comment` and no `unmarked` from `arm-pass.sh`, and a silent lint.
- **Re-check of round-1 Blocking 2** (values that only start with `human`): closed. `human-bot`, `human2`, `"human x"`, `humanoid` and `"Humanoid"` read as not the owner's in both scripts (`unmarked`, and `NO-QUOTE`, exit 1).
- **Correctness vs done-when**: I ran a 40-shape probe on a throwaway board (an ask, `waiting` removed, one in-reply answer): the 24 round-1 shapes plus 16 new ones. The scripts agree on every row. They agree with the app's trimmed, lowercased whole-value compare on every row except the two shapes in Note 1. The new attacks:
  - flow form with `kind` first, bare and quoted: owner
  - quoted values holding a comma, a brace or `key:` text (`"human, x"`, `"human}"`, `"human x: y"`, `'human, x'`): not the owner's, the value cut at its closing quote
  - a flow form with a trailing `# me`: owner
  - an unterminated quote and an empty `""`: not the owner's (the app reads the first as malformed)
  - a tab before and after a bare flow value: owner
  - CRLF in flow form and in block form with `kind` mid-block: owner
  - a `name` holding `kind: human` with `kind: agent`: now not the owner's in both. This round-1 note is closed as a side effect, because the bare value cut at `,` leaves `human"`.
- **Project conduct**: the fix is one commit on top of `a4ed780c`, touching only skill scripts and smoke, with no board writes and no `.DS_Store`. The two scripts now share one extraction, so the earlier asymmetry is gone.
- **Both paths**: both scripts changed together, with identical extraction text. Each smoke section covers block form, prefix values and tab-led values.
- **Fail-before**: FIXER RUN checked, and my OWN RUN agrees. I exported `a4ed780c` into a mktemp folder and put the `2cea89ba` `tests/smoke.sh` over it:
  - `--only arm_pass`: 34 passed, then failed on `arm-pass.sh, block-form by, kind: human before session: want comment and no unmarked`, printing the `unmarked` line (round-1 Blocking 1).
  - `--only lint_waiting`: 5 passed, then failed with exit 0 and no output where `NO-QUOTE` for card 1 was wanted: the `human-bot` case (round-1 Blocking 2).
- **Test adequacy**: the new cases extend the two existing kind blocks in place, with the same fixtures and helpers. A prefix-match fix would now fail on `human-bot`, which closes round-1 Note 2. Block form, with `kind` not last, is covered in both sections.
- **Blast radius**: the same 3 files. Round 2 adds two changed lines, one in each script, and +32/-2 in `tests/smoke.sh`. No churn.
- **Population**: on `2cea89ba`, `--only arm_pass,lint_waiting` 58 passed (35 + 23), `check-refs.sh` 282 references, 0 missing, `check-sizes.sh` 61 rows, 0 wrong. Probe: 40 shapes, 0 disagreements between the scripts, 2 shapes differing from the app (Note 1).
- **Portability**: everything ran under the system BSD awk and bash 3.2 on macOS. The new code uses only `match`, `substr`, `sub`, `gsub`, `tolower` and `\x27`.

**Hypotheses**, written before reading the fixer's round-2 record ([62c4464e](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/62c4464e-9eaf-4ba5-b06d-6da9fe9b4eb0)) and the round-2 diff. 1 of 6 held, in part.

1. The key cut runs inside a quoted value that holds `key:` text. **Refuted**: quoted values are cut at the closing quote first, and the key cut applies only to bare values.
2. The lint's new terminator misses end-of-string, `\r` or blanks before `}`. **Refuted**: block form with `kind` last, padded values and CRLF all pass.
3. A bare value with a trailing comment reads differently from the app. **Held for block form only** (Note 1); flow form is fine.
4. A comma or brace inside quotes ends the value early. **Refuted**.
5. The two scripts still differ in extraction. **Refuted**: the code is identical and the probe found 0 disagreements.
6. A tab-led bare value followed by a key is cut away entirely. **Refuted**: the `kind:[ \t]*` match consumes the leading blanks before the cut.
