---
schema: 1
kind: comment
created:  {at: 2026-12-04T17:39:41Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
modified: {at: 2026-12-04T17:39:41Z, by: {name: reviewer, kind: agent, model: claude-opus-5-5, session: "lanework-skills Pitwall"}}
---
**Verdict: APPROVE.** `scalar_text` decodes all three scalar forms as the card asks, on both its fast path and its perl path, under bash 3.2 in both locales; every done-when holds, and fail-before is confirmed by my own run; 2 notes.

- **Stance**: adversarial (the fixer ran at opus)
- **Round**: 1
- **Card**: [A lane whose title is written with escapes or single quotes cannot be named](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc)
- **Branch**: `card/scalar-text` at `81b413a8`, reviewed as `db055ef2..81b413a8` (three commits)

**Blocking**: none.

**Notes**

1. `skills/lanework/scripts/lib.sh` `card_ref` @ `81b413a8` "perl -pe 's/([\\\[\]])/\\$1/g'": the dropped unescape also applied to the `cite-as` branch, so a `cite-as` holding a backslash now gets escaped twice where it was escaped once (`"A\\1"` becomes link text `A\\\\1`, not `A\\1`). No script writes such a cite, and the card puts the `cite-as` strippers out of scope, so this is a latent difference, not a failure seen today.
2. `skills/lanework/scripts/read-board.sh` `title_of` @ `81b413a8` "subprocess.run([\"bash\", \"-c\"": the fallback finds `bash` on `PATH`, and a missing `bash` raises from `subprocess.run` (FileNotFoundError) instead of falling back to the raw value. That only happens on a non-macOS host with no `bash`, where `lib.sh` cannot run anyway.

**Checked**

- **Correctness vs done-when**:
  - On a throwaway board, the `sec_founding` case covers the four lanes by real title through `file-card.sh`, `move-card.sh` and `lane_by_title` (`LC_ALL=C` and `en_US.UTF-8`). `read-board.sh` prints `It's single`, `Café`, `Odd "lane" \ x` and `Plain "end"`.
  - No `strip_quotes` is left under `skills/` or `tests/`.
  - I ran `scalar_text` directly under `/bin/bash` 3.2.57 in both locales, on 37 inputs:
    - `"a" # c` gives `a`; `C#` and `C# sharp` are kept; `#only` gives empty; `a<TAB>#tab` gives `a`.
    - `'a''b'` gives `a'b`; `''`, `""` and an empty value give empty.
    - `"a\\"` gives `a\`. `\x0a\x41` gives ` A`, the line feed as one space. `😀` and `\U0001F600` both give the same 4 bytes. A lone `\uD800` and `\U00110000` stay as written, and `\q` stays as written.
    - A quote never closed gives `never closed`; `'a'b'` is kept as written.
    - Invalid UTF-8 bytes (`\xff`, a lone `\xc3`, a truncated `\xe2\x82`) pass through byte for byte in both locales. A CRLF `"x"\r` and a plain `Ideas\r` lose the CR.
    - `-n` and `"-n"` print as `-n`: perl's `--` and `printf '%s'` hold.
  - Fast path: with `PATH` emptied, `"plain double"`, `Café`, `"it's"`, `a b` and `""` decode with no process. A trailing blank or a backslash reaches perl.
- **Project conduct**: the branch has skill and test changes only, no board writes, plain commit messages, a macOS bash 3.2 and BSD target, and no "assume Y" shapes. The `cite-as`/`rel`/`to` strippers are untouched, as scoped.
- **Both paths**:
  - `read-board.sh` reads titles through `heal-board.py`'s parser, and its fallback now goes through `scalar_text`.
  - I probed the fallback on a throwaway board with titles the parser refuses (`\x41`, `\U00000041`): `$(touch …)`, backticks, `-n`, `--help`, mixed single and double quotes, and a backslash. Each printed literally, decoded, with no file created and no option read. The value goes in as `argv` `$2`, never spliced into the script.
  - `card_ref` and `frontier.sh`: a one-backslash title prints once in `frontier.sh` and is escaped once in `card_ref`. The smoke case covers both.
  - Callers that feed a read title back to a script: `start-card.sh` rolls back with `move-card.sh "$SRCT"` and moves with `"$LANE"`. Both now use the decoded title, and `lane_by_title` decodes the same way, so the round trip stays consistent. No caller writes a read title into YAML.
- **Fail-before**: OWN RUN agrees with FIXER RUN.
  - I checked out the branch's `tests/smoke.sh` into the scratch worktree at `db055ef2` and ran `--only founding`. Cases 1-13 passed, then `lane_by_title [It's single] under C: got [(status 1)]` and the section failed, which is the card's observable.
  - The fallback assertion (`ABC D`) and the `scalar_text` table would also fail if the fix were wrong. The backslash case is a regression guard that passes before and after, as the fixer reported.
- **Test adequacy**: the cases are one contiguous block at the end of `sec_founding`, beside the byte-order-mark case, in that section's `ok` style, on throwaway boards under `$T`. Pass-after at `81b413a8`, my runs: `founding` 16, `arm_pass` 45, `plan` 19, `start_card` 18, all passed.
- **Blast radius**: the 12 files changed are the ones the plan comment listed (`lib.sh`, `read-board.sh`, 9 renamed callers, `tests/smoke.sh`). The second commit `81b413a8` changes only the never-closed-quote path, and the `arm_pass` broken card explains it.
- **Population**: every section count was reported with its total. My 37-input probe found 0 wrong decodes against the card's rules.

**Hypotheses**, written after reading the card and its whole thread, including the [fixer's report](lanework://04b8692e-adef-4b77-959d-ca3e08eb7776/cf082d44-f164-414d-86e0-04870c43bbbc), since the thread was read in one pass. 0 of 7 held.

1. The fast path mis-slices a quoted value with a comment after it (`"a" # c`). Refuted: a value that does not end in `"` goes to perl.
2. A `#` inside a plain word (`C#`) is stripped as a comment. Refuted.
3. Non-ASCII bytes are re-encoded twice, or `${#s}` slices wrong under a UTF-8 locale with invalid bytes. Refuted: the output is byte-identical in both locales.
4. A title starting with `-` is read as an option by perl or printf. Refuted.
5. The `read-board.sh` fallback executes `$( )` or backticks. Refuted: the value is passed as `argv`.
6. `card_ref` or `frontier.sh` print a backslash twice or strip it. Refuted for titles; for `cite-as`, see note 1.
7. A rollback through `move-card.sh "$SRCT"` cannot find a lane once its title is decoded. Refuted: one decoder on both sides.
