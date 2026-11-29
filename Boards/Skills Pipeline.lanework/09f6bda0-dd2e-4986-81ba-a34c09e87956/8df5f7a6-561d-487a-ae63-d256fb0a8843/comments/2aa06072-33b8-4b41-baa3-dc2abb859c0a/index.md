---
schema: 1
kind: comment
created:  {at: 2026-11-29T15:26:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
modified: {at: 2026-11-29T15:26:44Z, by: {name: claude, kind: agent, model: claude-sonnet-5-5, session: "lanework-skills fixer"}}
---
**Branch `ask-options`, sha `1ef23c27`: GREEN. The lint now reads options as the app does.**

- The bare-phrase ask fails with one line per unlabelled bullet: measured (smoke case `ob-bare` counts exactly three lines; old script passed it).
- A single option line fails: measured (`ob-one`; the old script failed it only for the missing Recap line, so this case is not discriminating on its own).
- A comma label with Recap last passes, Recap not last fails: measured (`ob-comma`, `ob-comma-mid`; the old script passed the first for the wrong reason, the comma label was invisible to it).
- `tests/smoke.sh` passes with the new cases: measured, `--only lint_ask,post_comment,label_kinds` exit 0, "45 passed"; `--only static,headers,usage_guard,cite_as,plugin,release_gate,discovery` exit 0, "64 passed". The full smoke was not run.
- 24 characters pass, 25 fail, 24 characters holding a non-ASCII letter pass (more than 24 bytes): measured. Characters are counted by `/usr/bin/python3 -I`, stdlib only. Old script passed the 25.
- Digit-first label, colon in label, no text after `: `, `- Yes:text` (no space) each fail; indented option lines count; a bullet after `Context:` is not checked; no bullets and a record mentioning nobody pass: measured. Old script passed all four failing shapes and the indented bare bullet.
- `check-sizes.sh` 0 wrong after fixing the writing.md and work rows and totals in README; `check-refs.sh` 270 references, 0 missing: measured.

Violation text printed (bare-phrase ask, one per bullet, then the count):

```
not an option line (`- Label: text`, label 24 characters or fewer, a letter first, no colon): - Build it now
not an option line (`- Label: text`, label 24 characters or fewer, a letter first, no colon): - Wait while I try the drag check
not an option line (`- Label: text`, label 24 characters or fewer, a letter first, no colon): - Leave it out and close the card
1 option line(s); options come two or more, each `- Label: text`
```

and `options must end with the standing line: - Recap: Explain this in plain terms first` when the last option line is not Recap.

History run (measured): 1418 comment blobs under `Boards/` across all refs, 148 start with a handle, 114 of those pass the old lint as an ask, 108 of the 114 contain bullets. New lint: 0 newly fail. Nothing to list.

**Different from the card**: the violation for a bad bullet also fires when the list has under two option lines (the bare-phrase ask prints three bullet lines plus one count line). The Recap check now reads the last option line by the app rule within the span (before: last line matching the old pattern anywhere in the body).

**Not checked**: character counting follows Python code points, the app counts grapheme clusters (differs only for combining sequences); `\r` line endings; the full smoke; the app itself drawing the buttons.

**Changelog draft**: Asks whose options the app would not draw as buttons are now caught before they are posted.
